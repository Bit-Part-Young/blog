# 从 Obsidian 同步 posts（按 posts.list，保持目录结构与文件名）
postmd:
	@./update_post_md

# 仅查看将要同步的变化
postmd-dry:
	@./update_post_md --dry-run

readme:
	@./update_readme

# 本地预览（Chirpy 7 需要 Ruby 3.x）
serve:
	@bash tools/run.sh

.PHONY: postmd postmd-dry readme serve
