# Note Blog

Obsidian 笔记的发布站点，基于 [Jekyll](https://jekyllrb.com) + [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) 7.6。

在线地址：<https://bit-part-young.github.io/blog/>

## 发布流程

1. 在 `posts.list` 中列出要发布的笔记（Obsidian 库内相对路径，可写文件或目录）
2. `make postmd`：同步到 `_posts/`，目录结构与文件名与库中一致，并自动 commit；每篇笔记在库中 git 历史里的最后修改时间写入 `_data/lastmod.yml`，作为文章的更新日期
3. `git push`：GitHub Actions 构建并部署到 GitHub Pages

`make postmd-dry` 可预览将要同步的变化；库路径可用环境变量 `OBSIDIAN_VAULT` 指定。

## 本地预览

需要 Ruby 3.x：

```bash
bundle install
make serve      # http://127.0.0.1:4000/blog/
```

## 说明

- **Obsidian 语法**：笔记原样同步，由 `_plugins/obsidian-compat.rb` 在构建时转换（`$` 公式、callout、`[[wikilink]]`、`==高亮==`、`%%注释%%`、表格等），文件名无需日期前缀
- **分类**：由 `_posts/` 下的目录决定（最多两级），中文显示名见 `_data/category_names.yml`
- **界面定制**：`assets/css/custom.css`（样式）、`assets/js/ui-lang.js`（中/英界面切换）、`_includes/metadata-hook.html`（引入以上文件）
- **主题升级**：参照 [chirpy-starter](https://github.com/cotes2020/chirpy-starter) 更新 `Gemfile`、`_config.yml` 与 `.github/workflows/`
