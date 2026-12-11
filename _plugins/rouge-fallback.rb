# frozen_string_literal: true

# A fenced code block whose language Rouge doesn't know (```plain, ```txt, ```poscar ...) is left
# unhighlighted by kramdown: a bare <pre> without the theme's code-block frame, which reads like
# indented text. Obsidian still draws those as code blocks, so highlight them as plain text. The
# block keeps its `language-<name>` class, so its label shows the name written in the note.

require "kramdown"
require "kramdown/converter/syntax_highlighter/rouge"

module RougeUnknownLanguageFallback
  def call(converter, text, lang, type, call_opts)
    lang = "plaintext" if lang && ::Rouge::Lexer.find_fancy(lang, text).nil?
    super
  end
end

Kramdown::Converter::SyntaxHighlighter::Rouge.singleton_class.prepend(RougeUnknownLanguageFallback)
