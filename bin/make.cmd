@echo off
cd /d "%~dp0"

for %%F in ("x86\MarkdownView.wlx" "x86\pluginst.inf" "x64\MarkdownView.wlx64" "x64\pluginst.inf") do (
    if not exist %%F (
        echo [ERROR] %%~F not found!
        pause
        exit /b 1
    )
)

powershell -NoProfile -Command "Compress-Archive -Path '..\LICENSE', '..\README.md', '..\README.ru.md', 'x86\pluginst.inf', 'x86\MarkdownView.wlx' -DestinationPath 'MarkdownView_TC_Plugin.zip' -Force" || exit /b 1
powershell -NoProfile -Command "Compress-Archive -Path '..\LICENSE', '..\README.md', '..\README.ru.md', 'x64\pluginst.inf', 'x64\MarkdownView.wlx64' -DestinationPath 'MarkdownView64_TC_Plugin.zip' -Force" || exit /b 1

echo Done! Created "bin\MarkdownView_TC_Plugin.zip" and "bin\MarkdownView64_TC_Plugin.zip"