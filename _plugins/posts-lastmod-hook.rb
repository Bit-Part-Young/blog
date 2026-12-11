# frozen_string_literal: true

# Update date of each post = the note's last change in the Obsidian vault, recorded by
# `update_post_md` in `_data/lastmod.yml` (this repo's own git history only says when notes were
# synced). Used by "Recently updated" and the "Updated" date in the post header.

require "time"

Jekyll::Hooks.register :site, :post_read do |site|
  dates = site.data["lastmod"] || {}
  site.posts.docs.each do |post|
    value = dates[post.relative_path.delete_prefix("_posts/")]
    next unless value

    time = value.is_a?(Time) ? value : Time.parse(value.to_s)
    post.data["last_modified_at"] = time if time > post.date
  end
end
