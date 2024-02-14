---
title: Linux 命令行工具
top: false
cover: false
toc: true
mathjax: true
summary: Linux 命令行工具
tags:
  - CLI
categories:
  - Linux
date: 2023-09-18 09:00:00
abbrlink: 16854
password:
---

# Linux 命令行工具

## 介绍

命令行工具安装方式：
- Linux 端：ubuntu（apt、snap 等）、archlinux（pacman、yay 等）；
- Windows 端：scoop、winget 等；
- Mac 端：brew；
- 程序端：Python（pip conda）、Rust（cargo）、Nodejs（npm）；
- web.sh 网站（后三者可以在无 root 权限情况下安装）；
- 源码下载、安装、编译
- …

---

### 参考资料

>[GitHub - ibraheemdev/modern-unix: A collection of modern/faster/saner alternatives to common unix commands.](https://github.com/ibraheemdev/modern-unix)

>[webinstall.dev](https://webinstall.dev/)


---

## 常用终端工具

### zsh、ohmyzsh

zsh 系列插件
>[GitHub - unixorn/awesome-zsh-plugins: A collection of ZSH frameworks, plugins, themes and tutorials.](https://github.com/unixorn/awesome-zsh-plugins)

>[GitHub - ohmyzsh/ohmyzsh](https://github.com/ohmyzsh/ohmyzsh)

oh-my-bash（没 ohmyzsh 好用）
>[GitHub - ohmybash/oh-my-bash](https://github.com/ohmybash/oh-my-bash)

windows terminal 以及 vscode 本地设置默认终端为 git bash
>[Windows Terminal添加Git Bash支持 - TruthHell - 博客园](https://www.cnblogs.com/cong-wang/p/15026535.html)

>[在 Windows 中使用 Bash shell | 北辞](https://northword.cn/code/bash-for-windows/)

>[Windows高效开发环境配置（一） | 北鱼扶摇](https://ifuyao.com/blog/install-zsh-and-oh-my-zsh-in-windows-git-bash/)


---

#### Linux 端安装配置 zsh

>[oh\_my\_zsh\_install: oh my zsh 国内Gitee源极速安装](https://gitee.com/Devkings/oh_my_zsh_install)

```bash
############ 安装 zsh ############
# Ubuntu
sudo apt install zsh
# Arch Linux
sudo pacman -S zsh


############ 安装 ohmyzsh ############

# gitee 源
# via curl
sh -c "$(curl -fsSL https://gitee.com/Devkings/oh_my_zsh_install/raw/master/install.sh)"
# via wget
sh -c "$(wget https://gitee.com/Devkings/oh_my_zsh_install/raw/master/install.sh -O -)"

# github 源
# via curl
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
# via wget
sh -c "$(wget -O- https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"


############ 插件下载 ############
# 自动补全、高亮、建议：zsh-completions、zsh-syntax-highlighting、zsh-autosuggestions；
# 主题下载：powerlevel10k
# github 源
git clone https://github.com/zsh-users/zsh-completions ${ZSH_CUSTOM}/plugins/zsh-completions && \
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM}/plugins/zsh-autosuggestions && \
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting && \
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM}/themes/powerlevel10k

# gitee 源
git clone https://gitee.com/yuhldr/zsh-syntax-highlighting.git ${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting && \
git clone https://gitee.com/yuhldr/zsh-autosuggestions ${ZSH_CUSTOM}/plugins/zsh-autosuggestions && \
git clone https://gitee.com/yuhldr/zsh-completions ${ZSH_CUSTOM}/plugins/zsh-completions && \
git clone --depth=1 https://gitee.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM}/themes/powerlevel10k


############ 备份 ~/.zshrc（如果有）############
cp ~/.zshrc ~/.zshrc.bak

############ 更新 oh-my-zsh ############
omz update

############ 配置 powerlevel10k ############
p10k configure
```

>下载安装好 ohmyzsh 和 powerlevel10k 后，重新登录，会进入配置 powerlevel10k 的交互，按照指示自定义设置即可。


默认 shell 修改
```bash
# 查看 shell
cat /etc/shells

# 将 zsh 设为默认 shell
chsh -s /bin/zsh

# 重新恢复到 bash
chsh -s /bin/bash
```


ohmyzsh 有用的内置与外置插件
>[Plugins · ohmyzsh/ohmyzsh Wiki · GitHub](https://github.com/ohmyzsh/ohmyzsh/wiki/Plugins)

```bash
################ 内置插件 ################
# 目录自动跳转，模糊匹配最近进入过的目录
z
# 丰富的 git alias
git

################ 外置 ################
zsh-syntax-highlighting
zsh-autosuggestions
zsh-completions
```


---

#### Windows 端安装配置 zsh

两种方式：WSL+zsh，git bash+zsh
>[Windows高效开发环境配置（一） | 北鱼扶摇](https://ifuyao.com/blog/install-zsh-and-oh-my-zsh-in-windows-git-bash/)


- 下载 zsh 包

```bash
wget https://mirror.msys2.org/msys/x86_64/zsh-5.9-2-x86_64.pkg.tar.zst

tar --zstd -xvf zsh-5.9-2-x86_64.pkg.tar.zst

# 目录结构
├── .BUILDINFO
├── .INSTALL
├── .MTREE
├── .PKGINFO
├── etc
├── usr
```

- 复制 `etc`、`usr` 两个文件夹到 Git 安装目录中
- 打开 Git Bash，执行命令 `zsh`
- 配置 zsh 为 Git Bash 的默认 shell，在在 `.bashrc` 添加

```bash
 # Enable zsh
 if [ -t 1 ]; then
    exec zsh
 fi
```

- 安装、配置 oh-my-zsh
- 修改 windows terminal 的 settings.json 内容

```json
{
    // ...
    // 添加项 
    // 默认启动为 Git Bash
    "defaultProfile": "{5D1F95DF-36E8-56AD-C203-EA75CE06422C}",
    // "defaultProfile": "{61c54bbd-c2c6-5271-96e7-009a87ff44bf}",
    // ...
        "list": 
        [			
            // 添加项
	        {
                "guid" : "{5D1F95DF-36E8-56AD-C203-EA75CE06422C}",
                "name" : "Git Bash",
                "commandline" : "D:\\Scoop\\apps\\git\\current\\bin\\bash.exe --login -i",
                "icon" : "D:\\Scoop\\apps\\git\\current\\usr\\share\\git\\git-for-windows.ico",
                "startingDirectory": "C:\\Users\\SLY\\Desktop"
            },
		    // ...
        ],
    },
}
```


---

#### 源码编译

服务器及超算平台需源码编译 zsh
>[https://jdhao.github.io/2018/10/13/centos_zsh_install_use/](https://jdhao.github.io/2018/10/13/centos_zsh_install_use/)

- 编译 ncurses

```bash
wget https://ftp.gnu.org/pub/gnu/ncurses/ncurses-6.4.tar.gz --no-check-certificate

./configure --prefix=${HOME}/local CXXFLAGS="-fPIC" CFLAGS="-fPIC"

make -j && make install
```

---

- 编译 zsh

```bash
wget https://sourceforge.net/projects/zsh/files/zsh/5.9/zsh-5.9.tar.xz/download -O zsh-5.9.tar.xz --no-check-certificate

./configure --prefix="${HOME}/local" \ CPPFLAGS="-I${HOME}/local/include" \ LDFLAGS="-L${HOME}/local/lib"

make -j && make install
```


- 设置 zsh 为默认 shell

	- 有 root 权限：`chsh -s /bin/zsh`
	- 无 root 权限：在 `~/.bashrc_profile` 添加以下内容（不建议）

```bash
export PATH=$HOME/bin:$PATH
export SHELL=`which zsh`
[ -f "$SHELL" ] && exec "$SHELL" -l
```


---

#### 一些问题

- zsh 中的 `[nyae]` 的含义

>[What does [nyae] mean in Zsh? - Stack Overflow](https://stackoverflow.com/questions/800182/what-does-nyae-mean-in-zsh)

---

- zsh 安装后，可能会出现 `Home / End` 失灵问题，虽然可以通过配置解决（并不能完全解决），建议还使用对应的快捷键：`Home = Ctrl + A`，`End = Ctrl + E`。



---

### rich

>[GitHub - Textualize/rich: Rich is a Python library for rich text and beautiful formatting in the terminal.](https://github.com/Textualize/rich)


```bash
pip install rich
```


---

### ripgrep

>[GitHub - BurntSushi/ripgrep: ripgrep recursively searches directories for a regex pattern while respecting your gitignore](https://github.com/BurntSushi/ripgrep)

>可执行命令为 `rg`

```bash
sudo pacman -S ripgrep

sudo apt install ripgrep
```


---

### fzf

>[GitHub - junegunn/fzf: :cherry\_blossom: A command-line fuzzy finder](https://github.com/junegunn/fzf)


```bash
sudo pacman -S fzf

sudo apt install fzf
```


---

### exa

>[GitHub - ogham/exa: A modern replacement for 'ls'.](https://github.com/ogham/exa)

替代 ls


---

### lsd

>[GitHub - lsd-rs/lsd: The next gen ls command](https://github.com/lsd-rs/lsd)

替代 ls

二进制文件下载
```bash
wget https://github.com/lsd-rs/lsd/releases/download/v1.0.0/lsd-v1.0.0-x86_64-unknown-linux-gnu.tar.gz
```


---

### lazygit

>[GitHub - jesseduffield/lazygit: simple terminal UI for git commands](https://github.com/jesseduffield/lazygit)


---

### lazyvim

>[GitHub - LazyVim/LazyVim: Neovim config for the lazy](https://github.com/LazyVim/LazyVim)

>siyuan 无法使用

安装

```bash
# required
mv ~/.config/nvim{,.bak}

# optional but recommended
mv ~/.local/share/nvim{,.bak}
mv ~/.local/state/nvim{,.bak}
mv ~/.cache/nvim{,.bak}

git clone https://ghproxy.com/https://github.com/LazyVim/starter ~/.config/nvim
```


---

### tldr

>[GitHub - tldr-pages/tldr: 📚 Collaborative cheatsheets for console commands](https://github.com/tldr-pages/tldr)

```bash
pip install tldr
```

>获取命令帮助有时会失败

---

### ncdu

磁盘分析工具


---

### bat

WIP…

---

### neofetch

>[GitHub - dylanaraps/neofetch: 🖼️ A command-line system information tool written in bash 3.2+](https://github.com/dylanaraps/neofetch)

显示设备信息


---

### frogmouth

>[GitHub - Textualize/frogmouth: A Markdown browser for your terminal](https://github.com/Textualize/frogmouth)

在终端渲染 markdown 文档


---

### glow

>[GitHub - charmbracelet/glow: Render markdown on the CLI, with pizzazz! 💅🏻](https://github.com/charmbracelet/glow)

在终端渲染 markdown 文档


---

### thefuck

>[GitHub - nvbn/thefuck: Magnificent app which corrects your previous console command.](https://github.com/nvbn/thefuck)

```bash
sudo pacman -S thefuck

pip install thefuck

# in ~/.zshrc ~/.bashrc
eval $(thefuck --alias)
```


---

### difftastic

文件对比

>[GitHub - Wilfred/difftastic: a structural diff that understands syntax 🟥🟩](https://github.com/Wilfred/difftastic)


```bash
sudo pacman -S difftastic
```


---

### procs

WIP…


---

### 美化工具

>[40个超有趣的Linux命令行彩蛋和游戏.md](https://github.com/TommyZihao/Zihao-Blog/blob/master/40%E4%B8%AA%E8%B6%85%E6%9C%89%E8%B6%A3%E7%9A%84Linux%E5%91%BD%E4%BB%A4%E8%A1%8C%E5%BD%A9%E8%9B%8B%E5%92%8C%E6%B8%B8%E6%88%8F.md)


- cowsay、sl、fortune（幸运饼干；格言）
- lolcat、figlet、boxes、cmatrix、asciiquarium

```bash
sudo pacman -S which zsh git wget sudo 
sudo pacman -S neofetch glow bat fd 

# 终端美化用 
sudo pacman -S fortune cowsay lolcat figlet boxes cmatrix asciiquarium sl
```


- silicon：将源代码生成美观图片
>[GitHub - Aloxaf/silicon: Create beautiful image of your source code.](https://github.com/Aloxaf/silicon)

- carbon：同上
>[GitHub - carbon-app/carbon: :black\_heart: Create and share beautiful images of your source code](https://github.com/carbon-app/carbon)
