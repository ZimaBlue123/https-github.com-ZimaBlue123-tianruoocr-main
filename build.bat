@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ========================================
echo 天若OCR 一键编译打包脚本
echo ========================================
echo.

:: 查找 VsDevCmd.bat
set "VSDEVCMD="
for %%v in (2022 2019 2017) do (
    for %%e in (Community Professional Enterprise) do (
        if exist "C:\Program Files\Microsoft Visual Studio\%%v\%%e\Common7\Tools\VsDevCmd.bat" (
            set "VSDEVCMD=C:\Program Files\Microsoft Visual Studio\%%v\%%e\Common7\Tools\VsDevCmd.bat"
            goto :found
        )
    )
)
:found

if "%VSDEVCMD%"=="" (
    echo [错误] 未找到 Visual Studio，请安装 Visual Studio 2017 或更高版本
    pause
    exit /b 1
)

echo 初始化 Visual Studio 环境...
call "%VSDEVCMD%" -no_logo

echo [1/4] 清理旧文件...
if exist "bin" rd /s /q "bin"
if exist "Release" rd /s /q "Release"

echo [2/4] 还原 NuGet 包...
set "NUGET_EXE=%~dp0tools\nuget\nuget.exe"
if not exist "%NUGET_EXE%" (
    echo   - 下载 nuget.exe...
    if not exist "%~dp0tools\nuget" mkdir "%~dp0tools\nuget"
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "$u='https://dist.nuget.org/win-x86-commandline/latest/nuget.exe';" ^
      "Invoke-WebRequest -UseBasicParsing -Uri $u -OutFile '%NUGET_EXE%';"
    if errorlevel 1 (
        echo [错误] 下载 nuget.exe 失败（请检查网络/代理）
        pause
        exit /b 1
    )
)

echo   - nuget restore...
"%NUGET_EXE%" restore "TrOCR.sln" -NonInteractive -Source "https://api.nuget.org/v3/index.json"
if errorlevel 1 (
    echo [错误] NuGet 还原失败
    pause
    exit /b 1
)

echo [3/4] 编译项目...
echo   - 编译 x64 Release...
msbuild TrOCR.sln /p:Configuration=Release /p:Platform=x64 /p:UseSharedCompilation=false /t:Rebuild /v:m /nologo
if errorlevel 1 (
    echo [错误] x64 编译失败
    pause
    exit /b 1
)

echo   - 编译 x86 Release...
msbuild TrOCR.sln /p:Configuration=Release /p:Platform=x86 /p:UseSharedCompilation=false /t:Rebuild /v:m /nologo
if errorlevel 1 (
    echo [错误] x86 编译失败
    pause
    exit /b 1
)

echo [4/4] 打包绿色版...
mkdir Release 2>nul

:: 打包 x64
echo   - 打包 x64 版本...
mkdir Release\TrOCR_x64 2>nul
xcopy /E /I /Y "bin\x64\Release\*" "Release\TrOCR_x64\"
xcopy /E /I /Y "Data" "Release\TrOCR_x64\Data\"
xcopy /E /I /Y "DLL" "Release\TrOCR_x64\DLL\"
xcopy /E /I /Y "wco_data" "Release\TrOCR_x64\wco_data\"
xcopy /E /I /Y "libs\OcrLib\x64\必需的\必须放在程序运行目录的\*" "Release\TrOCR_x64\"
mkdir "Release\TrOCR_x64\win_x64" 2>nul
xcopy /E /I /Y "libs\OcrLib\x64\必需的\可放在win_x64的\*" "Release\TrOCR_x64\win_x64\"
del /q "Release\TrOCR_x64\*.pdb" 2>nul
del /q "Release\TrOCR_x64\*.xml" 2>nul

:: 打包 x86
echo   - 打包 x86 版本...
mkdir Release\TrOCR_x86 2>nul
xcopy /E /I /Y "bin\x86\Release\*" "Release\TrOCR_x86\"
xcopy /E /I /Y "Data" "Release\TrOCR_x86\Data\"
xcopy /E /I /Y "DLL" "Release\TrOCR_x86\DLL\"
xcopy /E /I /Y "wco_data" "Release\TrOCR_x86\wco_data\"
xcopy /E /I /Y "libs\OcrLib\x86\必需的\必须放在程序运行目录的\*" "Release\TrOCR_x86\"
mkdir "Release\TrOCR_x86\win_x86" 2>nul
xcopy /E /I /Y "libs\OcrLib\x86\必需的\可放在win_x86的\*" "Release\TrOCR_x86\win_x86\"
del /q "Release\TrOCR_x86\*.pdb" 2>nul
del /q "Release\TrOCR_x86\*.xml" 2>nul

:: 压缩
echo   - 压缩打包...
powershell -Command "Compress-Archive -Path 'Release\TrOCR_x64' -DestinationPath 'Release\天若OCR_x64.zip' -Force"
powershell -Command "Compress-Archive -Path 'Release\TrOCR_x86' -DestinationPath 'Release\天若OCR_x86.zip' -Force"

echo.
echo ========================================
echo 编译打包完成！
echo 输出目录: Release\
echo   - 天若OCR_x64.zip
echo   - 天若OCR_x86.zip
echo ========================================
pause
