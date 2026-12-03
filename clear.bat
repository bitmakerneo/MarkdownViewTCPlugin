@echo off
chcp 65001 >nul

del /F /Q /S *.EXE; *.DCU; *.DDP; *.DSK; *.~*; *.stat; *.local; *.identcache; *.bpl; *.dcp; *.rsm; *.wlx; *.wlx64; *.res;

call :CleanFolder "."
call :CleanFolder "src"

pause

@echo on
goto :eof

:: ==========================================
:: Универсальная функция очистки и удаления
:: ==========================================
:CleanFolder
set "TARGET_DIR=%~1"

:: Проверка существования папки, чтобы избежать ошибок
if not exist "%TARGET_DIR%" (
    echo Папка "%TARGET_DIR%" не найдена.
    goto :eof
)

echo Очистка папки: %TARGET_DIR%

rem @echo on
:: Удаление файлов и папок внутри __history и __recovery
del /F /Q /S %TARGET_DIR%\__history\*.* 2>nul
del /F /Q /S %TARGET_DIR%\__recovery\*.* 2>nul

:: Удаление самих пустых подпапок
rmdir /S /Q %TARGET_DIR%\__history 2>nul
rmdir /S /Q %TARGET_DIR%\__recovery 2>nul
rem @echo off

goto :eof