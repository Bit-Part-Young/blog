---
title: LAMMPS 安装
top: false
cover:
toc: true
mathjax: true
summary: LAMMPS 安装
description: LAMMPS 安装
tags:
  - LAMMPS
  - 分子动力学
categories:
  - 科研工具
date: 2023-11-13 22:30:00
abbrlink: 581193
password:
---

# LAMMPS 安装

## 介绍

---

LAMMPS Workshop 直播回放 YouTube 频道：[Axel Kohlmeyer - YouTube](https://www.youtube.com/@templelammps/streams)

2025 年 8 月 12-14 日的 LAMMPS Workshop：[LAMMPS Workshop and Symposium - August 12-14, 2025](https://www.lammps.org/workshops/Aug25/)

讲座《LAMMPS GPU 支持的提升》：[Improvements to GPU support in LAMMPS - LAMMPS Workshop and Symposium - August 12-14, 2025](https://www.lammps.org/workshops/Aug25/talk/trung-nguyen/)

KOKKOS package 一直在积极开发中，而 GPU package 目前主要处于维护模式，偶尔会进行更新

可对 pair、fix、compute styles 进行加速

KOKKOS 支持 72 pair styles、46 fix styles、13 compute styles、3 min styles、pppm 等
CUDA、HIP、SYCL 后端
GPU 支持 69 pair styles、6 fix styles、pppm
CUDA、HIP、OpenCL 后端
最新版本的 LAMMPS（非稳定版）min style 已有 cg、fire、linesearch 的 kk 实现

GPU 支持混合精度、单精度、双精度（混合精度：原子位置）
KOKKOS 只支持双精度？

对于 RTX 3090 和 RTX 4090，GPU 更有优势


---

- LAMMPS 较新的 stable 版本（每年 1 个）：22July2025、29Aug2024（编译 KOKKOS package 时，优先使用该版本）

- 编译条件
    - 兼容 C++11 标准的编译器（22July2025 之后的版本为 C++17 标准）
    - FFT 傅里叶变换库（FFTW）；若无 FFTW，LAMMPS 将会使用自带的 KISS
    - 并行计算库（MPICH / OpenMPI / Intel MPI 等）
    - 若无 MPI 环境，可使用 `make mpi-stubs` 或安装 `stubs` package，编译过程中，将提供一个虚拟的 MPI 库，“欺骗” 需要 MPI 环境的包，使其正常编译

- 编译选项：[3.4. Basic build options — LAMMPS documentation](https://docs.lammps.org/Build_basics.html)

- **LAMMPS 可在已编译好的基础上添加其他 package 或 pair_style 源码进行增量编译**

```bash
# cmake
cmake -D PKG_XXX=on ../cmake
# 添加 ccache，可加速编译
cmake -D CMAKE_C_COMPILER_LAUNCHER=ccache -D CMAKE_CXX_COMPILER_LAUNCHER=ccache ../cmake

# make
make yes-XXX
```

- 所有可用的 packages 及其描述：[6.1. Available Packages — LAMMPS documentation](https://docs.lammps.org/Packages_list.html)

- packages 细节：[6.2. Package details — LAMMPS documentation](https://docs.lammps.org/Packages_details.html)

- Accelerator pcakages：[7.4. Accelerator packages — LAMMPS documentation](https://docs.lammps.org/Speed_packages.html)
    - package 及其后缀：INTEL (intel)、GPU (gpu)、KOKKOS (kk)、OPENMP (intel)、OPT (opt)
    - OPT、OPENMP、INTEL 易安装

除了 Intel package，使用 Intel compiler 相比 gcc 或 clang 并没有太大优势，甚至可能根本没有优势（LAMMPS 开发作者 akohlmey）

- 安装 GPU package（需确定 GPU 硬件类型及其架构、精度）
    - Build GPU package：[3.7. Packages with extra build options — LAMMPS documentation](https://docs.lammps.org/Build_extras.html#gpu)
    - 无 MMLP 支持 MLIP

```bash
# cmake；GPU 硬件类型选择 CUDA；sm_86 或 sm_89
-C ../cmake/presets/gpu-cuda.cmake -D GPU_ARCH=sm_89


# sm_30 for Kepler (supported since CUDA 5 and until CUDA 10.x)
# sm_35 or sm_37 for Kepler (supported since CUDA 5 and until CUDA 11.x)
# sm_50 or sm_52 for Maxwell (supported since CUDA 6)
# sm_60 or sm_61 for Pascal (supported since CUDA 8)
# sm_70 for Volta (supported since CUDA 9)
# sm_75 for Turing (supported since CUDA 10)
# sm_80 or sm_86 for Ampere (supported since CUDA 11, sm_86 since CUDA 11.1)
# sm_89 for Lovelace (supported since CUDA 11.8)
# sm_90 for Hopper (supported since CUDA 12.0)
```

- 安装 KOKKOS package：[3.7. Packages with extra build options — LAMMPS documentation](https://docs.lammps.org/Build_extras.html#kokkos)
    - 支持 KOKKOS 的 MLIP：SNAP、PACE、tabGAP、MTP
    - 暂不支持 KOKKOS 的 MLIP：NEP、GAP

```bash
# 使用 CUDA (NVIDIA GPU)
# 方式 1；根据 kokkos 预设 cmake 文件设置
# CUDA + OpenMP
-C ../cmake/presets/kokkos-cuda-nowrapper.cmake
# CPU + OpenMP
-C ../cmake/presets/kokkos-openmp.cmake

# 方式 2；手动设置
-D PKG_KOKKOS=ON
-D Kokkos_ENABLE_CUDA=ON
-D Kokkos_ARCH_XXX=ON             # XXX；需根据自己的 GPU 类型进行修改
-D Kokkos_ENABLE_OPENMP=ON
```

- 安装 LAMMPS Python 模块：[2.2. Installation — LAMMPS documentation](https://docs.lammps.org/Python_install.html)

```bash
# 需以 shared mode 编译 LAMMPS
-D BUILD_SHARED_LIBS=yes      # cmake
make mode=shared              # make

make install-python           # 安装 LAMMPS Python 模块

# 验证
from lammps import lammps

lmp = lammps()
```

- 个人常用 packages

```bash
manybody                     # 多体势（金属体系常用）
mc                           # 蒙特卡洛
```

- 参考资料：
    - [安装LAMMPS - lammps-tutorial](https://lammpscn2.vercel.app/Tutorial/install/#step2b-%E4%BD%BF%E7%94%A8%E4%BC%A0%E7%BB%9F%E7%9A%84make%E5%AE%89%E8%A3%85)
    - [Lammps installation - Jia-Xin Zhu](https://chiahsinchu.github.io/blog/2022/lmp-install/)
    - [Linux系统源码编译安装LAMMPS - 我是谁](https://yuhldr.github.io/posts/320.html)
    - [用 Intel® 加速 LAMMPS - Jinzhe Zeng's Blog](https://njzjz.win/2018/09/22/intellammps/)
    - [Linux 软件安装⑥|LAMMPS - Jinzhe Zeng's Blog](https://njzjz.win/2018/06/16/installlammps/)
    - LAMMPS 所有版本：[LAMMPS Source Download Repository](https://download.lammps.org/tars/index.html)
    - [GitHub - njzjz/lammps-wheel: LAMMPS unofficial Python wheels on PyPi, \`pip install lammps\`](https://github.com/njzjz/lammps-wheel)
    - OpenMPI 编译：[4.1. Quick start: Installing Open MPI — Open MPI 5.0.x documentation](https://docs.open-mpi.org/en/v5.0.x/installing-open-mpi/quickstart.html)



---

## CMake 编译

- [10.6.1. Using CMake with LAMMPS — LAMMPS documentation](https://docs.lammps.org/Howto_cmake.html)

- **优先使用**（保持 src 目录干净）

- 编译步骤精简
    - 注：思源中的 `intel-oneapi-mpi/2021.4.0` 无法识别 Intel MPI，而 `intel-oneapi-mpi/2021.12.1` 可成功识别 Intel MPI（其他版本的也可以）

```bash
# 导入 Intel oneAPI 套件；Master 可不用
module purge

module load intel-oneapi-compilers/2021.4.0
module load intel-oneapi-mkl/2021.4.0
module load intel-oneapi-mpi/2021.12.1
module load intel-oneapi-tbb/2021.4.0
module load gcc/12.3.0
# Pi 上建议再 load 以下模块
module load gcc/11.2.0
module load cmake/3.26.3-gcc-11.2.0


# 创建 build 目录
mkdir build && cd $_
```

-  `nolib.cmake` 文件中的 packages 设置

```bash
set(PACKAGES_WITH_LIB
  # COMPRESS
  # 个人不需要的 packages
  AMOEBA
  ASPHERE
  CG-DNA
  COLVARS
  MBX
  MESONT
  RHEO
  SPH
)
```

- CPU: LLVM based (oneapi.cmake) / classic (intel.cmake) Intel 编译器

```bash
# 安装所有 packages，去掉需外部依赖的 packages
# 可将 oneapi 替换成 intel
# 22Jul2025 以上的版本使用 intel.cmake 会报错（需 C++17；进行了相关设置，仍报错）
# 对于 29Aug2024 版本，oneapi.cmake，需 -D PKG_INTEL=no，否则会报错

cmake -C ../cmake/presets/all_on.cmake -C ../cmake/presets/nolib.cmake \
      -D CMAKE_C_COMPILER_LAUNCHER=ccache -D CMAKE_CXX_COMPILER_LAUNCHER=ccache \
      -D FFT=MKL \
      -D BUILD_SHARED_LIBS=yes \
      -C ../cmake/presets/oneapi.cmake ../cmake

make -j N
```

- KOKKOS: GNU 编译器 + OpenMPI + CUDA

```bash
# MPI 环境需为 OpenMPI（不能是 Intel MPI），安装 kokkos package
# 对于 29Aug2024 版本，无 kokkos-cuda-nowrapper.cmake 文件，只有 kokkos-cuda.cmake，需将其中的 nvcc_wrapper 相关命令注释掉，否则无法使用多块 GPU

module purge
module load OpenMPI/5.0.10

cmake -C ../cmake/presets/all_on.cmake -C ../cmake/presets/nolib.cmake \
      -D PKG_INTEL=no \
      -C ../cmake/presets/kokkos-cuda-nowrapper.cmake ../cmake

make -j N
```

- GPU: GNU 编译器 + Intel MPI + CUDA

```bash
module purge
module load mpi/2021.6.0

cmake -C ../cmake/presets/all_on.cmake -C ../cmake/presets/nolib.cmake \
      -D CMAKE_C_COMPILER_LAUNCHER=ccache -D CMAKE_CXX_COMPILER_LAUNCHER=ccache \
      -D PKG_INTEL=no \
      -D GPU_ARCH=sm_89 \
      -C ../cmake/presets/gpu-cuda.cmake ../cmake

make -j N
```

- 编译 ML-PACE package

```bash
# 自动克隆下载的 lammps-user-pace 不是最新版的（2023，非 2025）
# 可从 cmake/Modules/Packages/ML-PACE.cmake 查看
git clone https://github.com/ICAMS/lammps-user-pace

cmake -D PKG_ML-PACE=on -D LOCAL_ML-PACE="${HOME}/opt/lammps-user-pace" ../cmake
```

- 编译 ML-QUIP package（GAP MLIP；只支持 GNU 和 Intel Fortran 编译器）

```bash
# 若未编译得到 libquip.a（make 会自动克隆下载 QUIP 源码并编译）
# quip.config 编译配置文件
# libquip.a 路径: quip_build-prefix/src/quip_build/build/lammps/libquip.a
cmake -D PKG_ML-QUIP=yes ../cmake

# 若已编译得到 libquip.a
cmake -D PKG_ML-QUIP=yes -D DOWNLOAD_QUIP=no -D QUIP_LIBRARY=XXX/libquip.a ../cmake
```

- 编译 NEP、tabGAP、MTP 的 LAMMPS 接口

- 相关报错：``
    - [Gmake error during cmake build with intel compiler - LAMMPS / LAMMPS Installation - Materials Science Community Discourse](https://matsci.org/t/gmake-error-during-cmake-build-with-intel-compiler/54030)
    - [\[BUG\] OpenMP: omp.h not found by CMake when using oneapi preset · Issue #4033 · lammps/lammps](https://github.com/lammps/lammps/issues/4033)

```bash
# cmake 版本偏旧，应更新
clang++: error: unknown argument: '-qopenmp;-qopenmp-simd'
```

---

- cmake 相关命令及内容

```bash
ll cmake/presets             # 列出预设 cmake 文件（package、编译选项）

# 预设的安装 packages 集合，对应数目
basic.cmake                  # 4 (KSPACE MANYBODY MOLECULE RIGID)
most.cmake                   # 66
all_on.cmake                 # 93

# 预设的编译选项
oneapi.cmake
intel.cmake
gcc.cmake
clang.cmake


# 手动安装 packages
cmake -D PKG_KSPACE=yes  ../cmake


# cmake 参数；D 可以与后面的编译选项空一格空格
-D BUILD_MPI                  # 构建 MPI 版本
-D CMAKE_C_COMPILER           # 指定 C 编译器
-D CMAKE_CXX_COMPILER         # 指定 CXX 编译器
-D CMAKE_Fortran_COMPILER     # 指定 Fortran 编译器
-D CMAKE_INSTALL_PREFIX       # 安装路径
-D CMAKE_BUILD_TYPE           # 构建类型；Debug / Release
-D BUILD_SHARED_LIBS          # 指定是否安装成共享库；若安装 LAMMPS 的 Python 模块，需指定
-D Python_EXECUTABLE          # 指定 Python 解释器路径
-D PKG_XXX=yes                # 安装 XXX package
-D PKG_GPU=on                 # 导入/安装 GPU package
-D GPU_API                    # opencl 或 cuda
-D FFT                        # 指定 FFTW 库，默认 FFTW3；可选值 FFTW3、MKL、NVPL、KISS；找不到时会使用 KISS
-D WITH_JPEG=off              # 不使用 JPEG；会自动检查
-D LAMMPS_GZIP=               # 使用


make                          # 编译
make install                  # 安装；默认安装至 ~/.local
make install-python           # 安装 LAMMPS Python 模块；作用是生成 whl 文件

# 删除编译的目标、库和可执行文件
make clean
cmake --build . --target clean


lmp -h                        # 显示已编译的 LAMMPS 版本的所有信息

# 调用 CPU 计算；8 CPU 核
mpirun -np 8 lmp_cpu -sf opt -nocite -in in.lmp

# 调用 GPU 加速计算；1 块 GPU，8 CPU 核
mpirun -np 8 lmp_gpu -pk gpu 1 -sf gpu -nocite -in in.lmp

# 调用 KOKKOS 加速计算；1 块 GPU，1 CPU 核
mpirun -np 1 lmp_kokkos -k on g 1 -sf kk -nocite -in in.lmp

# 使用KOKKOS，需
# 命令行添加参数
-pk kokkos neigh half newton on
# in 文件添加命令
package          kokkos neigh half
newton           on
```

- 配置好后，查看输出到屏幕的以下内容置进行编译配检验，示例：

```bash
-- <<< Build configuration >>>

-- Enabled packages: ...

-- <<< Compilers and Flags: >>>
-- C++ Compiler: ...
-- C compiler: ... 

-- <<< MPI flags >>>

-- <<< FFT settings >>>
```



---

## make 编译

- **随着 LAMMPS 版本的不断更新，很多 packages 不再支持 make 编译，因此不推荐通过 make 编译**

- 编译步骤精简

```bash
# 导入 Intel oneAPI 套件；Master 可不用
module purge

module load intel-oneapi-compilers/2021.4.0
module load intel-oneapi-mkl/2021.4.0
module load intel-oneapi-mpi/2021.12.1
module load intel-oneapi-tbb/2021.4.0
# Pi 上建议再 load 以下模块
module load gcc/11.2.0
module load cmake/3.26.3-gcc-11.2.0


cd src
make yes-all; make no-lib; make oneapi
```

- make 相关命令及内容

```bash
make                         # 查看编译选项

# 清除；不会删除编译好的可执行程序
make clean-all               # 删除 object 文件
make clean-machine           # 删除 machine 的 object 文件

# package 相关；yes 安装、no 卸载
make yes-<package>           # 添加要编译的 packages
make package                 # 列出可用 packages
make yes-basic               # basic
make yes-all                 # all
make yes-most                # most
make yes-lib                 # 需要额外 lib
make ps                      # 查看 packages 状态
make pi                      # 列出已安装的 packages
make package-update          # 更新 package


# Build LAMMPS
# 根据 OPTIONS 编译；优先考虑使用
serial                       # GNU g++ compiler, no MPI
mpi                          # MPI with its default compiler
intel_cpu_intelmpi           # INTEL package, Intel MPI, MKL FFT
oneapi                       # Intel oneAPI

# 根据 MACHINE 编译
mac                          # Apple PowerBook G4 laptop, c++, no MPI
mac_mpi                      # Apple laptop, MacPorts Open MPI 1.4.3, gcc 4.8, jpeg
ubuntu                       # Ubuntu Linux box, g++, openmpi, FFTW3
ubuntu_simple                # Ubuntu Linux box, g++, openmpi, KISS FFT

# 查看 预设 Makefile 文件
ll MAKE                      # 列出所有预设 Makefile 文件
Makefile.example             # 示例文件
Makefile.serial              # make serial
Makefile.mpi                 # make mpi
```



---

## MC2 LAMMPS 版本编译

- 未编译成功，不再考虑

- LAMMPS 版本：22Aug2018

- `gibbs_multireplica.ccp` 和 `gibbs_multireplica.h` 需要用到 LAPACK，使用 `make intel_cpu` 命令；Master、超算无 libjpeg 库，需修改/注释 `Makefile.intel_cpu`（文件路径 ` MAKE/OPTION`） 中的 jpeg 相关选项（共 4 处）

```bash
wget https://download.lammps.org/tars/lammps-22Aug2018.tar.gz

# 修改/注释 jpeg 相关选项
LMP_INC =   -DLAMMPS_GZIP
# LMP_INC = -DLAMMPS_GZIP -DLAMMPS_JPEG

# JPG_INC =
# JPG_PATH =
# JPG_LIB = -ljpeg
```

```bash
# 检查是否已安装 libjpeg
dpkg -l | grep -i 'libjpeg'  # Ubuntu

# 安装 libjpeg
sudo apt install libjpeg-dev


cd src/

# 第一次编译
make clean-all
make yes-misc
make yes-user-misc
make yes-user-meamc
make yes-mc
make yes-replica
make yes-manybody
make package-update
make intel_cpu

# 复制 gibbs_multireplica.ccp 及头文件到 USER-MISC 目录

# 第二次编译
make package-update
make intel_cpu
```

- 相关报错

```bash
# make mpi 编译报错：对 dgelsd_（LAPACK）未定义的引用；改用 make intel_cpu
/usr/bin/ld: gibbs_multireplica.o: in function `LAMMPS_NS::GibbsMultiReplica::inverse(double*, double*, double*, double)`:
/home/yangsl/src/lammps-22Aug18-MC2/src/Obj_mpi/../gibbs_multireplica.cpp:2871: undefined reference to `dgelsd_`
/usr/bin/ld: /home/yangsl/src/lammps-22Aug18-MC2/src/Obj_mpi/../gibbs_multireplica.cpp:2876: undefined reference to `dgelsd_`
collect2: error: ld returned 1 exit status


#  缺失 libjpeg 库
../image.cpp(32): catastrophic error: cannot open source file "jpeglib.h"
  #include "jpeglib.h"
                      ^
compilation aborted for ../image.cpp (code 4)

ld: cannot find -ljpeg: No such file or directory
```
