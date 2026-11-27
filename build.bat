@echo off
rem Compile les portages en release et prépare les archives à partager :
rem   target\Nanaca.Crash.Flash.Windows.zip (Nanaca Crash\nanaca_crash_flash.exe)
rem   target\Nanaca.Crash.Android.Windows.zip (Nanaca Crash\nanaca_crash_android.exe)
rem   target\Nanaca.Crash.All.Windows.zip (les deux exécutables dans Nanaca Crash\)
rem Les archives ne contiennent que les exécutables : chaque joueur fournit
rem son propre fichier original (voir README.md).
rem Pour Linux : build_linux.bat (WSL) ou build.sh.
rem (messages sans accents : la page de code de la console reste celle
rem de l'utilisateur, chcp 65001 change la police de certaines consoles)

setlocal
cd /d "%~dp0"

cargo build --release -p nanaca-crash-flash -p nanaca-crash-android
if errorlevel 1 goto :fail

call :zip Nanaca.Crash.Flash nanaca_crash_flash
if errorlevel 1 goto :fail
call :zip Nanaca.Crash.Android nanaca_crash_android
if errorlevel 1 goto :fail
call :zip Nanaca.Crash.All nanaca_crash_flash nanaca_crash_android
if errorlevel 1 goto :fail
exit /b 0

rem En cas d'échec, la fenêtre reste ouverte sur le message d'erreur.
:fail
pause
exit /b 1

rem :zip nom-de-l'archive exécutable [exécutable...]
rem Les exécutables dans un dossier au nom du jeu, que l'archive garde : on
rem l'extrait sans éparpiller de fichiers. Toutes les archives prennent le
rem même dossier : extraites au même endroit, elles se rejoignent.
:zip
set "ZIP=target\%~1.Windows.zip"
set "DIR=target\package\Nanaca Crash"
if exist "%ZIP%" del "%ZIP%"
if exist "target\package" rmdir /s /q "target\package"
mkdir "%DIR%"
:zip_next
shift
if "%~1"=="" goto :zip_compress
copy /y "target\release\%~1.exe" "%DIR%\" >nul
if errorlevel 1 exit /b 1
goto :zip_next
:zip_compress
powershell -NoProfile -Command "Compress-Archive -Path '%DIR%' -DestinationPath '%ZIP%'"
if errorlevel 1 exit /b 1
echo %ZIP% est disponible.
exit /b 0
