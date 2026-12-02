@echo off
chcp 65001 >nul
echo ========================================================
echo Установка окружения для CS2 Marketplace (Windows)
echo ========================================================
echo.

echo [1/5] Установка Git...
winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements

echo.
echo [2/5] Установка JDK 21 (Microsoft OpenJDK)...
winget install --id Microsoft.OpenJDK.21 -e --accept-package-agreements --accept-source-agreements

echo.
echo [3/5] Установка Maven...
winget install --id Apache.Maven -e --accept-package-agreements --accept-source-agreements

echo.
echo [4/5] Установка Docker Desktop...
winget install --id Docker.DockerDesktop -e --accept-package-agreements --accept-source-agreements

echo.
echo [5/5] Подготовка Self-hosted Runner...
echo ВАЖНО: Для регистрации Runner вам понадобится токен с GitHub.
echo Перейдите в настройки репозитория: Settings -> Actions -> Runners -> New self-hosted runner
echo Скопируйте токен и вставьте его при запросе.
echo.

:: Создаем папку для runner
set RUNNER_DIR=%USERPROFILE%\actions-runner
if not exist "%RUNNER_DIR%" mkdir "%RUNNER_DIR%"
cd /d "%RUNNER_DIR%"

:: Скачиваем последнюю версию runner (v2.329.0)
echo Скачивание runner...
powershell -Command "Invoke-WebRequest -Uri https://github.com/actions/runner/releases/download/v2.329.0/actions-runner-win-x64-2.329.0.zip -OutFile actions-runner.zip"
powershell -Command "Expand-Archive -Path actions-runner.zip -DestinationPath . -Force"
del actions-runner.zip

echo.
echo ========================================================
echo Установка завершена!
echo.
echo ВАЖНО:
echo 1. Перезагрузи компьютер (или выйди и зайди в систему), чтобы
echo    переменные среды (JAVA_HOME, PATH) применились.
echo 2. Запусти Docker Desktop и дождись его полной загрузки.
echo 3. Настройте Runner вручную, выполнив в папке %RUNNER_DIR%:
echo    .\config.cmd --url https://github.com/Ryoq4l/marketplace-infra --token ВАШ_ТОКЕН
echo    (При настройке выберите Y для установки как службы)
echo 4. После настройки Runner деплой будет происходить строго через GitHub Actions.
echo ========================================================
pause
