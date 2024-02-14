---
title: github 图床搭建
top: false
cover: false
toc: true
mathjax: true
summary: github 图床搭建
tags:
  - github
  - PicGo
  - obsidian
  - VSCode
  - Typora
categories:
  - 图床
date: 2022-08-29 00:08:57
abbrlink: 7877
password:
---

# github 图床搭建

## 介绍

WIP…



---

## 搭建方式

### Github + PicGo

在 github 上创建存储上传图片的 repo（**该 repo 状态需是公开状态**），并生成 token，用于 PicGo 访问 github；下载 PicGo 软件，配置 github 图床。


>配置 github 图床时，自定义分支填 master，自定义域名填写 CDN 加速形式的 url


>建议使用 PicGo 软件而非 PicGo-Core，相关设置更简单一些


>[使用Github+picGo搭建图床，保姆级教程来了 - 知乎](https://zhuanlan.zhihu.com/p/489236769)


```text
https://cdn.jsdelivr.net/gh/username/repo/images/2022-08-29-d0f250-MjlUB.png
```


---

### Obsidian + PicGo

WIP…


---

### Typora + PicGo

主要流程：
- 配置 Typora 图片上传服务设定（上传服务选择 PicGo(app)，也可以选择 PicGo-Core）


---

### VSCode + PicGo 插件

下载 PicGo 插件；填写 github 图床设置（需要填写的内容和第一步相同）。


快捷键：
- `Ctrl + Alt + U` - 从剪贴板上传图像
- `Ctrl + Alt + E` - 从资源管理器上传图像
- `Ctrl + Alt + O` - 从输入框上传图像



---

## 可能会遇到的问题

### 问题 1

```bash
StatusCodeError: 401
```

- 原因：github 的 token 过期
- 解决方法：更新 token

>[http://b.aksy.space/study-notes/514.html](http://b.aksy.space/study-notes/514.html)


---

### smms 网址失效

sm.ms 是另一个常用的图床，个人一般用其上传影视截图，github 图床用来云同步博客及 markdown 文档图片。

smms 网址：
>[Image Upload - SM.MS - Simple Free Image Hosting](https://sm.ms/)


若该网址打不开，大概率被国内被墙了，其备用网址：
>[Image Upload - SM.MS - Simple Free Image Hosting](https://smms.app)
>[Bug SM.MS域名被墙，Picgo无法上传 · Issue #963 · Molunerfinn/PicGo · GitHub](https://github.com/Molunerfinn/PicGo/issues/963)


smms 和 github 一样，也可以和 PicGo/PicGo-Core 一起在 Typora 或 VSCode 中实现图片的自动上传。不过其配置简单很多，只需注册 smms，获取 token。
