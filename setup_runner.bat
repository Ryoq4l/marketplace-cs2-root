@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "RUNNER_VERSION=2.339.0"
set "RUNNER_DIR=%USERPROFILE%\actions-runner"
set "REPO_URL=https://github.com/Ryoq4l/marketplace-infra"
set "RUNNER_NAME=%COMPUTERNAME%-marketplace"

if not "%~2"=="" set "REPO_URL=%~2"
set "RUNNER_TOKEN=%~1"

net session >nul 2>&1
if errorlevel 1 (
    echo Запустите скрипт от имени администратора: установка службы требует прав администратора.
    pause
    exit /b 1
)

if "%RUNNER_TOKEN%"=="" (
    echo Получите токен: %REPO_URL%/settings/actions/runners/new
    set /p "RUNNER_TOKEN=Введите registration token: "
)

if "%RUNNER_TOKEN%"=="" (
    echo Токен не указан.
    pause
    exit /b 1
)

if not exist "%RUNNER_DIR%" mkdir "%RUNNER_DIR%"
cd /d "%RUNNER_DIR%"

if not exist "config.cmd" (
    echo Скачивание GitHub Actions Runner v%RUNNER_VERSION%...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -Uri 'https://github.com/actions/runner/releases/download/v%RUNNER_VERSION%/actions-runner-win-x64-%RUNNER_VERSION%.zip' -OutFile 'actions-runner.zip'"
    if errorlevel 1 (
        echo Не удалось скачать runner.
        pause
        exit /b 1
    )
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Path 'actions-runner.zip' -DestinationPath '.' -Force"
    del /q "actions-runner.zip"
)

if exist ".runner" (
    echo Runner уже настроен в %RUNNER_DIR%. Перезапуск службы...
    svc.cmd restart
    goto :done
)

echo Настройка и установка службы runner...
call config.cmd --unattended --url "%REPO_URL%" --token "%RUNNER_TOKEN%" --name "%RUNNER_NAME%" --work "_work" --runasservice
if errorlevel 1 (
    echo Ошибка настройки runner. Проверьте токен и права администратора.
    pause
    exit /b 1
)

svc.cmd start

:done
echo.
echo Готово. Runner установлен в %RUNNER_DIR% и запущен как служба.
echo Проверить статус: svc.cmd status
pause
