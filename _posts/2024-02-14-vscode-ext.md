---
title: VSCode 常用插件
top: false
cover: false
toc: true
mathjax: true
summary: VSCode 常用插件
tags:
  - VSCode
  - 编程
categories:
  - Win 软件
date: 2022-08-26 18:52:37
abbrlink: 18925
password:
---

# VSCode 常用插件

## 介绍

**优点：**
- vscode 远程连接服务器，点击打开的文件，会立马跳转到相应的目录中，定位文件相比 MobaXterm 更便捷，便于下载文件到本地


命令行启动：vscode-insiders - `code-insiders`；vscode - `code`


vscode 同步
>[VSCode官方的配置同步方案\_vscode同步\_蝉沐风的码场的博客-CSDN博客](https://blog.csdn.net/chanmufeng/article/details/123028133)


**VScode 中代码提示左边的图标各的含义**
>[在VScode中，代码提示左边的图标各自代表什么含义？ - 知乎](https://www.zhihu.com/question/370258254/answer/1003317979)


vscode 中类、函数、方法、属性等的图标
>[IntelliSense in Visual Studio Code](https://code.visualstudio.com/docs/editor/intellisense#_types-of-completions)


vscode 终端字体设置
>[Change terminal font family to nerd font · Issue #81497 · microsoft/vscode · GitHub](https://github.com/microsoft/vscode/issues/81497)



配置文件 `settings.json`：**分用户和远程设置**；配置文件中有设置但没安装的插件其命令不会有高亮

```json
{
	// 终端字体
	"terminal.integrated.fontFamily": "MesloLGM Nerd Font"
	// 终端字体大小
    "terminal.integrated.fontSize": 14,
	// 编辑器字体大小
    "editor.fontSize": 14,
	// 窗口缩放大小
    "window.zoomLevel": 0.5,
}
```


---

### 快捷键

| 命令 | 功能说明 |
|:-----------:|:------------:|
| `Crtl + J` | 工作区和终端间的切换 |
| `alt + shift + ↓` | 复制上一行代码到下一行 |
| `Ctrl + /` | 单行注释 |
| `Alt + Shift + A` | 多行注释 |
| `Ctrl + C` | 复制当前整行内容 |
| `Ctrl + X` | 剪切当前整行内容 |
| `Ctrl + Shift + K` | 删除一行 |
| `Ctrl + F4` | 关闭文件 |
| `Crtl + P` 或 `Crtl + Tab` | 文件跳转 |
| `Crtl` + 点击图片 | 缩小图片 |

---

## 插件

VSCode 中的 shellcheck 和 shell-format 插件不是很好用（个人体验）

---

### Vim

>[GitHub - VSCodeVim/Vim: :star: Vim for Visual Studio Code](https://github.com/VSCodeVim/Vim)


实现在 VSCode 中使用 Vim 的快捷键；习惯使用 Vim 的话，是非常好用的。


内置的一些 vim 插件（常用）：
- airline
- easymotion
- surround


在**用户**设置中复制以下命令
```json
    // vim configuration
    "vim.leader": "<space>",
    "vim.surround": true,
    "vim.easymotion": true,
    "vim.handleKeys": {
        "<C-a>": false,
        "<C-f>": false
    },
    "vim.insertModeKeyBindings": [
        {
            "before": ["j", "j"],
            "after": ["<Esc>"]
        }
    ],
    "vim.normalModeKeyBindings": [
        {
            "before": ["j"],
            "after": ["g", "j"]
        },
        {
            "before": ["k"],
            "after": ["g", "k"]
        },
        {
            "before": ["K"],
            "after": ["5", "k"]
        },
        {
            "before": ["J"],
            "after": ["5", "j"]
        },
        {
            "before": ["L"],
            "after": ["$"]
        },
        {
            "before": ["H"],
            "after": ["^"]
        },
    ],
```


easymotion 用法：

|  Motion 命令   |  描述   |
| :---: | :---: |
| `<leader><leader> s <char>`    |  查找字符   |

surround 用法：
- `"test"` with cursor inside quotes type `cs"'` to end up with `'test'`
- `"test"` with cursor inside quotes type `ds"` to end up with `test`


---

### Python

- 集成插件；可识别 conda 创建的 Python 虚拟环境；
- 其中的 Pylance 插件是 python 的语言服务器（LSP），可实现自动补全，跳转到定义，自动解析类、函数等功能，非常好用；
- isort 插件可对 import 的相关模块进行排序。


>转到某个类或函数的定义所在脚本时，代码编辑区上方会显示该类或函数的绝对路径，可点击该类或函数的名字，查看该类中所有的方法和属性（该函数平级的其他函数），点击跳转想要查看的方法/函数、属性即可，也可查看其他的类，会很简便。


isort 插件（+black formatter 插件） json 设置：文件保存自动格式化
```json
    "[python]": {
    "editor.defaultFormatter": "ms-python.black-formatter",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
        "source.organizeImports": true
        },
    },
    "isort.args":["--profile", "black"],
```


---

#### 一些问题

- 当 root 中已有 conda 时，当前用户下的 conda 虚拟环境名称无法被 vscode 的相关插件识别，可在设置中找到 `conda path` 选项，写入将当前用户下的 conda 路径


---

### Black Formatter

python 代码风格格式化（其他：yapf、autopep8 和 ruff）。


---

### autoDocstring

自动为 python 的函数和类写 docstring snippets。


---

### Jupyter

在 vscode 中运行 Jupyter notebook。


---

### TabOut

跳出括号（函数、列表、字典和字符串等）。


---

### Remote Development

集成插件；可连接 WSL（自动识别）和远程服务器（如果设置过其别名，可自动识别）。


---

### Lammps Syntax Highlighting

Lammps 语法命令高亮、自动补全。


---

### PicGo

图片上传插件，支持 github，smms 等图床。

相关快捷键：

| 命令 | 功能说明 |
|:------------:|:------------:|
| `Ctrl + Alt + U` | 从剪贴板上传图像 |
| `Ctrl + Alt + E` | 从资源管理器上传图像 |
| `Ctrl + Alt + O` | 从输入框上传图像 |

---

### vscode-pdf

在 VSCode 中打开 pdf 文件。


---

### Github Copilot (Chat)

一种 AI 模型，可在代码和侧边栏中开启对话，辅助编写代码。目前主要用它进行代码自动补全。

>Github Copilot Chat 目前只有 vscode-insider 版本才有


---

### Git History

查看 git 提交历史记录。


---

### Github Actions

查看 repo 的 Github Actions。


---

### Material Icon Theme

文件、目录图标，美化用。


---

### Markdown All in One

>暂无很好的 " 中英文混排添加空格 " 格式化的插件；会使用 Obsidian 中的 Linter 插件，可将 md 内容赋值到 Obsidian 中进行格式化。

markdown 语法高亮，自动补全，**可生成目录，添加/更新章节序号**。

>[VSCode插件生成编号、目录、文件目录树](https://github.com/lc-1203/k8s-practice/blob/main/06-Tools%26Tips/Markdown/VSCode%E6%8F%92%E4%BB%B6%E7%94%9F%E6%88%90%E7%BC%96%E5%8F%B7%E3%80%81%E7%9B%AE%E5%BD%95%E3%80%81%E6%96%87%E4%BB%B6%E7%9B%AE%E5%BD%95%E6%A0%91.md)


---

### Typst preview

预览 typst 文件


---

### Markdownlint

markdown 语法风格格式化。

md 文件保存时自动启用 markdownlint 的 fix 设置：

```json
    "[markdown]": {
        "editor.codeActionsOnSave": {
        "source.fixAll.markdownlint": "always"
        }
    }
```


---

### Markdown PDF

将 markdown 文档导出成 pdf 文件，**需要本地或终端支持中文字符，不支持公式**。


---

### Excel Viewer

在 vscode 中查看 excel 表格。



---

## 相关问题

### WSL1 无法安装插件

[Installing extensions to WSL VS Code Server gives \`EACCES: Permission Denied\` · Issue #90164 · microsoft/vscode · GitHub](https://github.com/microsoft/vscode/issues/90164)


---

### GitHub Copilot 无法连接服务器

```bash
GitHub Copilot could not connect to server. Extension activation failed: "Timed out waiting for authentication provider to register"
```

>[GitHub Copilot could not connect to server. Extension activation failed: "Timed out waiting for authentication provider to register" · community · Discussion #11324 · GitHub](https://github.com/orgs/community/discussions/11324)


---

### 扩展远程主机在过去 5 分钟内意外终止了 3 次

>[vscode 扩展主机意外终止怎么办，重装好几次了\_博问\_博客园](https://q.cnblogs.com/q/94411/)


---

### Pylance 语言服务器 crashed

```bash
The Pylance server crashed 5 times in the last 3 minutes. The server will not be restarted. See the output for more information.
```

>[The Python Tools server crashed 5 times in the last 3 minutes. The server will not be restarted. · Issue #13679 · microsoft/vscode-python · GitHub](https://github.com/microsoft/vscode-python/issues/13679)


---

### Remote-ssh 远程连接服务器，使用 plt.show() 打不开画图窗口

>[python - Is there any way to show figures in VScode remote ssh (windows) - Stack Overflow](https://stackoverflow.com/questions/59063892/is-there-any-way-to-show-figures-in-vscode-remote-ssh-windows)


解决方法：保存图片再打开查看；或者在互动窗口中运行代码


---

### vscode 加载图片错误

```bash
加载 Web 视图时出错: Error: Could not register service workers: InvalidStateError: Failed to register a ServiceWorker: The document is in an invalid state.
```

>[visual studio code - Error loading webview: Error: Could not register service workers: TypeError: Failed to register a ServiceWorker for scope - Stack Overflow](https://stackoverflow.com/questions/67698176/error-loading-webview-error-could-not-register-service-workers-typeerror-fai)


解决方法：清楚相关文件的缓存
>Go to the file explorer and to the path `C:\Users\<user_name>\AppData\Roaming\Code` and clear the contents of the folders `Cache, CachedData, CachedExtensions, CachedExtensionVSIXs (if this folder exists) and Code Cache`.


---

### vscode 终端字体设置

>[Change terminal font family to nerd font · Issue #81497 · microsoft/vscode · GitHub](https://github.com/microsoft/vscode/issues/81497)


```bash
"terminal.integrated.fontFamily": "MesloLGM Nerd Font"
```
