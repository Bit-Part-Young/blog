---
title: Julia 常用 packages
top: false
pin: false
cover:
toc: true
mathjax: true
math: true
summary: Julia 常用 packages
description: Julia 常用 packages
tags:
  - Julia
categories:
  - 编程
date: 2023-12-28 10:00:00
abbrlink: 
password:
---

# Julia 常用 packages

### 其他外部库

Datafames

```julia
# 读取 csv 文件
using CSV
using DataFrames

df = CSV.read(filename, DataFrame)

# 拷贝
df2 = copy(df)

select(df, :ColName)
df.ColName
# 选取多列
df[:, [:Col1, :Col2]]



替换数据
replace!(df, pair)

重命名列
rename!(df, :ColName => :NewColName)
```



DFTK
>[GitHub - JuliaMolSim/DFTK.jl: Density-functional toolkit](https://github.com/JuliaMolSim/DFTK.jl)

DataFrames
>[Introduction · DataFrames.jl](https://dataframes.juliadata.org/stable/)

>[GitHub - bkamins/Julia-DataFrames-Tutorial: A tutorial on Julia DataFrames package](https://github.com/bkamins/Julia-DataFrames-Tutorial)

Plots
>[Home · Plots](https://docs.juliaplots.org/stable/)


OhMyREPL
>[GitHub - KristofferC/OhMyREPL.jl: Syntax highlighting and other enhancements for the Julia REPL](https://github.com/KristofferC/OhMyREPL.jl)


IJulia


PyPlot
>[GitHub - JuliaPy/PyPlot.jl: Plotting for Julia based on matplotlib.pyplot](https://github.com/JuliaPy/PyPlot.jl)


Makie
>[GitHub - MakieOrg/Makie.jl: Interactive data visualizations and plotting in Julia](https://github.com/MakieOrg/Makie.jl)


JuliaFormatter
>[GitHub - domluna/JuliaFormatter.jl: An opinionated code formatter for Julia. Plot twist - the opinion is your own.](https://github.com/domluna/JuliaFormatter.jl)
