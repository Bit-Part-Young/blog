# 从 Obsidian 同步 posts（按 posts.list，保持目录结构与文件名）
postmd:
	@./update_post_md

# 仅查看将要同步的变化
postmd-dry:
	@./update_post_md --dry-run

# 本地预览（Chirpy 7 需要 Ruby 3.x）
serve:
	@bundle exec jekyll s -l -H 127.0.0.1

.PHONY: postmd postmd-dry serve
