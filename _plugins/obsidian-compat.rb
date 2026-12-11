# frozen_string_literal: true

# Obsidian compatibility for Chirpy.
#
# Notes are copied verbatim from the Obsidian vault into `_posts/`, keeping the
# vault's folder tree and file names (no `YYYY-MM-DD-` prefix). This plugin:
#
#   1. reads dateless Markdown files under `_posts/` as posts (Jekyll ignores them);
#   2. normalizes front matter: categories from the folder path, `top` -> `pin`,
#      `mathjax` -> `math`, missing title -> file name, missing date -> git/mtime;
#   3. converts Obsidian-flavoured Markdown to what kramdown/Chirpy understand:
#        - `$...$` / `$$...$$` math (protected from Markdown, display blocks isolated)
#        - `> [!type] title` callouts -> Chirpy prompts
#        - `[[wikilinks]]`, `[[note#heading|alias]]`, `![[embeds]]`, links to `note.md`
#        - `==highlight==`, `%%comments%%`
#        - blank lines before tables, and `|` escaped outside tables
#      Fenced code blocks and inline code are never touched.
#
# Options (`_config.yml`):
#
#   obsidian:
#     categories_from_path: true   # categories = first two folder levels under _posts/
#     strip_title_h1: true         # drop the leading `# H1` when it repeats the title
#     attachments_dir: /assets/img/obsidian   # where `![[image.png]]` files live
#
# Category display names come from `_data/category_names.yml` (folder name -> name).

require "open3"
require "set"
require "time"

module ObsidianCompat
  DATE_PREFIX = Jekyll::Document::DATE_FILENAME_MATCHER
  MARKDOWN_EXT = /\.(md|markdown)\z/i.freeze
  IMAGE_EXT = /\.(png|jpe?g|gif|svg|webp|bmp|avif)\z/i.freeze

  CALLOUT_PROMPTS = {
    "tip" => %w(tip hint success check done question help faq example),
    "info" => %w(note info abstract summary tldr todo quote cite),
    "warning" => %w(warning caution attention important),
    "danger" => %w(danger error bug failure fail missing)
  }.flat_map { |prompt, types| types.map { |t| [t, prompt] } }.to_h.freeze

  module_function

  def config(site)
    {
      "categories_from_path" => true,
      "strip_title_h1" => true,
      "attachments_dir" => "/assets/img/obsidian"
    }.merge(site.config["obsidian"] || {})
  end

  # ---------------------------------------------------------------- reading

  def read_dateless_posts(site)
    root = site.in_source_dir("_posts")
    return unless File.directory?(root)

    filter = Jekyll::EntryFilter.new(site)
    known = site.posts.docs.map(&:path).to_set

    Dir.glob("**/*", base: root).sort.each do |rel|
      next unless rel =~ MARKDOWN_EXT
      next if rel.split("/").any? { |part| filter.special?(part) || filter.backup?(part) }
      next if filter.excluded?(File.join("_posts", rel))
      next if File.basename(rel) =~ DATE_PREFIX

      path = File.join(root, rel)
      next if known.include?(path)

      doc = Jekyll::Document.new(path, site: site, collection: site.posts)
      doc.read
      ensure_date(doc, path)
      site.posts.docs << doc if site.publisher.publish?(doc)
    end

    site.posts.docs.sort!
  end

  def ensure_date(doc, path)
    return unless blank?(front_matter_value(path, "date"))

    out, status = Open3.capture2("git", "log", "--diff-filter=A", "--follow", "--format=%aI", "--", path)
    first = out.lines.last.to_s.strip if status.success?
    doc.data["date"] = first && !first.empty? ? Time.parse(first) : File.mtime(path)
  rescue StandardError
    doc.data["date"] = File.mtime(path)
  end

  def front_matter_value(path, key)
    head = File.read(path, 64 * 1024, encoding: "BOM|UTF-8")
    fm = head[/\A---\s*\n(.*?)\n(?:---|\.\.\.)\s*$/m, 1]
    return nil unless fm

    fm[/^#{Regexp.escape(key)}:[ \t]*(.*)$/, 1]
  end

  # ------------------------------------------------------------ front matter

  def normalize(doc, cfg, names)
    data = doc.data
    rel = doc.relative_path.sub(%r!\A_posts/!, "")
    stem = File.basename(rel, File.extname(rel)).sub(DATE_PREFIX, "")

    # Jekyll titleizes the slug when there is no title; Obsidian shows the file name.
    data["title"] = stem if blank?(front_matter_value(doc.path, "title"))

    data["pin"] = true if data["pin"].nil? && truthy?(data["top"])
    data["description"] ||= data["summary"] if data["summary"].is_a?(String) && !data["summary"].strip.empty?

    if truthy?(cfg["categories_from_path"])
      dirs = File.dirname(rel).split("/").reject { |d| d == "." || d.empty? }.first(2)
      data["categories"] = dirs.map { |d| names.fetch(d, d).to_s } unless dirs.empty?
    end
    data["categories"] = Array(data["categories"]).compact.map(&:to_s).reject(&:empty?)
    # Obsidian also accepts `tags: a, b` (a string); a YAML list is kept as-is
    tags = data["tags"].is_a?(String) ? data["tags"].split(",") : Array(data["tags"])
    data["tags"] = tags.compact.map { |t| t.to_s.strip.delete_prefix("#") }.reject(&:empty?).uniq
  end

  def blank?(val)
    val.nil? || val.to_s.strip.empty? || val.to_s.strip =~ /\A["']{2}\z/
  end

  def truthy?(val)
    val == true || val.to_s.strip.downcase == "true"
  end

  # ------------------------------------------------------------- conversion

  class Converter
    PH_OPEN = "\u{E000}"
    PH_CLOSE = "\u{E001}"
    FENCE = /\A(\s*(?:>\s*)*)(`{3,}|~{3,})/.freeze
    BLOCK_START = /\A(?:[-*+]\s|\d+[.)]\s|>|#+\s|`{3}|~{3})/.freeze
    TABLE_DELIM = /\A\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*\z/.freeze

    def initialize(links, attachments_dir)
      @links = links
      @attachments_dir = attachments_dir.to_s.chomp("/")
    end

    attr_reader :has_math

    def convert(content)
      @store = []
      @has_math = false
      out = +""
      chunk = +""
      fence = nil

      content.each_line do |line|
        if fence
          out << line
          fence = nil if line.strip.start_with?(fence) && line.strip.delete(fence[0]).empty? && line.strip.length >= fence.length
        elsif (m = FENCE.match(line))
          out << convert_text(chunk) << line
          chunk = +""
          fence = m[2]
        else
          chunk << line
        end
      end
      out << convert_text(chunk)
      restore(out)
    end

    private

    def protect(str)
      @store << str
      "#{PH_OPEN}#{@store.size - 1}#{PH_CLOSE}"
    end

    def restore(str)
      str = str.gsub(/#{PH_OPEN}(\d+)#{PH_CLOSE}/o) { @store[Regexp.last_match(1).to_i] } while str.include?(PH_OPEN)
      str
    end

    def convert_text(text)
      return text if text.empty?

      # inline code (may wrap lines, never crosses a blank line)
      text = text.gsub(/(?<!`)(`+)(?!`)((?:(?!\n[ \t]*\n).)+?)(?<!`)\1(?!`)/m) { protect(Regexp.last_match(0)) }
      text = text.gsub(/%%.*?%%/m, "")
      text = display_math(text)
      text = text.gsub(/(?<![\\$])\$\$([^\n]+?)\$\$/) { @has_math = true; protect(Regexp.last_match(0)) }
      # Obsidian inline math -> kramdown inline math (keeps `_`, `*`, `\\` away from Markdown)
      text = text.gsub(/(?<![\\$])\$(?=[^\s$])((?:\\.|[^$\\\n])+?)(?<=[^\s\\])\$(?![\d$])/) do
        @has_math = true
        protect("$$#{Regexp.last_match(1)}$$")
      end
      text = callouts(text)
      text = links(text)
      text = text.gsub(/(?<![=\\])==(?=\S)([^=\n]+?)(?<=\S)==(?!=)/) { "<mark>#{Regexp.last_match(1)}</mark>" }
      tables_and_pipes(text)
    end

    # `$$` blocks: kramdown only treats them as display math when they stand
    # alone, so give them blank lines on both sides.
    def display_math(text)
      lines = text.lines
      out = []
      i = 0
      while i < lines.size
        line = lines[i]
        if line =~ /\A(\s*)\$\$/
          indent = Regexp.last_match(1)
          j = i
          rest = line.strip[2..]
          unless rest.include?("$$")
            j += 1
            j += 1 while j < lines.size && !lines[j].include?("$$")
          end
          if j < lines.size
            block = lines[i..j].join.chomp
            @has_math = true
            out << "\n" unless out.empty? || out.last.strip.empty?
            out << "#{indent}#{protect(block.sub(/\A\s*/, ''))}\n" << "\n"
            i = j + 1
            next
          end
        end
        out << line
        i += 1
      end
      out.join
    end

    def callouts(text)
      lines = text.lines
      out = []
      i = 0
      while i < lines.size
        m = /\A(\s*)>\s*\[!(\w+)\][+-]?[ \t]*(.*)\n?\z/.match(lines[i])
        unless m
          out << lines[i]
          i += 1
          next
        end

        indent, type, title = m[1], m[2].downcase, m[3].strip
        prompt = CALLOUT_PROMPTS.fetch(type, "info")
        body = []
        i += 1
        while i < lines.size && lines[i] =~ /\A#{Regexp.escape(indent)}>/ && lines[i] !~ /\A\s*>\s*\[!\w+\]/
          body << lines[i].chomp
          i += 1
        end
        out << "\n" unless out.empty? || out.last.strip.empty?
        out << "#{indent}> **#{title}**\n" unless title.empty?
        out << "#{indent}>\n" if !title.empty? && !body.empty?
        body.each { |b| out << "#{b}\n" }
        out << "#{indent}> \n" if title.empty? && body.empty?
        out << "#{indent}{: .prompt-#{prompt} }\n" << "\n"
      end
      out.join
    end

    def links(text)
      # ![[embed]]
      text = text.gsub(/!\[\[([^\[\]\n]+?)\]\]/) do
        target, alias_ = Regexp.last_match(1).split("|", 2).map(&:strip)
        if target =~ IMAGE_EXT
          attrs = alias_ =~ /\A(\d+)(?:x(\d+))?\z/ ? "{: width=\"#{Regexp.last_match(1)}\" }" : ""
          src = "#{@attachments_dir}/#{File.basename(target)}".gsub(" ", "%20")
          protect("![#{alias_ && attrs.empty? ? alias_ : File.basename(target)}](#{src})#{attrs}")
        else
          wikilink(target, alias_)
        end
      end
      # [[wikilink]]
      text = text.gsub(/\[\[([^\[\]\n]+?)\]\]/) do
        target, alias_ = Regexp.last_match(1).split("|", 2).map(&:strip)
        wikilink(target, alias_)
      end
      # [text](note.md#heading) -> post URL
      text.gsub(/(?<!!)\[([^\]\n]*)\]\(<?([^)\s>]+?\.md)(#[^)\s>]*)?>?\)/) do
        whole = Regexp.last_match(0) # save it: later regex calls overwrite Regexp.last_match
        label, href, anchor = Regexp.last_match.captures
        next whole if href.match?(%r!\A[a-z][a-z0-9+.-]*://!i) # external link

        url = @links[File.basename(unescape(href), ".md")]
        next whole unless url

        protect("[#{label}](#{url}#{anchor ? heading_anchor(unescape(anchor[1..])) : ''})")
      end
    end

    def unescape(str)
      str.gsub(/%\h\h/) { |m| m[1..].hex.chr }.force_encoding("UTF-8")
    end

    def wikilink(target, alias_)
      note, heading = target.split("#", 2).map { |s| s&.strip }
      heading = heading.sub(/\A\^/, "") if heading # block refs: best effort
      label = alias_ || [note, heading].reject { |s| s.nil? || s.empty? }.join(" > ")
      anchor = heading && !heading.empty? ? heading_anchor(heading) : ""

      if note.nil? || note.empty?
        return protect("[#{label}](#{anchor})")
      end

      url = @links[File.basename(note, ".md")]
      url ? protect("[#{label}](#{url}#{anchor})") : label
    end

    # Same rule kramdown's GFM parser uses for header ids.
    def heading_anchor(heading)
      "#" + heading.downcase.gsub(/[^\p{Word}\- ]/u, "").tr(" ", "-")
    end

    def tables_and_pipes(text)
      lines = text.lines
      in_table = false
      out = []
      lines.each_with_index do |line, idx|
        stripped = line.strip
        # GFM: a table ends at a blank line or at the start of another block
        if in_table && (stripped.empty? || !line.include?("|") || stripped =~ BLOCK_START)
          in_table = false
          out << "\n" unless stripped.empty?
        end

        if !in_table && line.include?("|") && lines[idx + 1].to_s.include?("|") && lines[idx + 1].strip =~ TABLE_DELIM && lines[idx + 1].strip.include?("-")
          in_table = true
          out << "\n" unless out.empty? || out.last.strip.empty? || out.last.strip.start_with?("{:")
        end

        line = line.gsub(/(?<!\\)\|/, "\\|") unless in_table
        out << line
      end
      out.join
    end
  end

  # ------------------------------------------------------------------ hooks

  def process(site)
    cfg = config(site)
    names = site.data["category_names"] || {}
    read_dateless_posts(site)

    links = {}
    site.posts.docs.each do |doc|
      key = File.basename(doc.relative_path, File.extname(doc.relative_path)).sub(DATE_PREFIX, "")
      Jekyll.logger.warn "Obsidian:", "duplicate note name '#{key}' (#{doc.relative_path})" if links.key?(key)
      links[key] ||= "#{site.baseurl.to_s.chomp("/")}#{doc.url}"
    end

    site.posts.docs.each do |doc|
      next unless doc.extname =~ MARKDOWN_EXT

      normalize(doc, cfg, names)
      conv = Converter.new(links, "#{site.baseurl.to_s.chomp("/")}#{cfg["attachments_dir"]}")
      content = conv.convert(doc.content.to_s)

      if truthy?(cfg["strip_title_h1"])
        content = content.sub(/\A\s*#[ \t]+(.+?)[ \t]*#*[ \t]*\n/) do
          Regexp.last_match(1).strip == doc.data["title"].to_s.strip ? "" : Regexp.last_match(0)
        end
      end

      doc.content = content
      doc.data["math"] = true if doc.data["math"].nil? && (conv.has_math || truthy?(doc.data["mathjax"]))
      doc.data["excerpt"] = Jekyll::Excerpt.new(doc) if doc.generate_excerpt?
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  ObsidianCompat.process(site)
end
