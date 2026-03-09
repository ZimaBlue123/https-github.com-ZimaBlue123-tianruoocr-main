# 天若OCR 一键编译打包脚本

## 使用说明

提供了两个脚本，任选其一使用：

### 1. 批处理脚本（推荐）
双击运行 [`build.bat`](build.bat:1)

### 2. PowerShell 脚本
右键 [`build.ps1`](build.ps1:1) → 使用 PowerShell 运行

## 功能

- 自动检测 Visual Studio 和 MSBuild
- 还原 NuGet 包
- 编译 x64 和 x86 两个版本
- 复制运行所需的依赖文件（Data、DLL、wco_data、OcrLib）
- 清理调试文件（.pdb、.xml）
- 打包成 zip 压缩包

## 输出

编译完成后，在 `Release` 目录下生成：
- `天若OCR_x64.zip` - 64位绿色版
- `天若OCR_x86.zip` - 32位绿色版

## 前置要求

- Visual Studio 2017/2019/2022（任一版本，包含 MSBuild）
