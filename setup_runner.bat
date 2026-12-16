@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "RUNNER_VERSION=2.339.0"
set "RUNNER_DIR=%USERPROFILE%\actions-runner"
set "REPO_URL=https://github.com/Ryoq4l/marketplace-infra"
set "RUNNER_NAME=%COMPUTERNAME%-marketplace"
set "INPUT_TOKEN=%~1"

if not "%~2"=="" set "REPO_URL=%~2"
if not defined INPUT_TOKEN set "INPUT_TOKEN=%GITHUB_PAT%"
if not defined INPUT_TOKEN set "INPUT_TOKEN=%GITHUB_TOKEN%"

net session >nul 2>&1
if errorlevel 1 (
  echo Перезапуск с правами администратора...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "if ('%*' -ne '') { Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs } else { Start-Process -FilePath '%~f0' -Verb RunAs }"
  exit /b
)

if not defined INPUT_TOKEN (
  echo Получите PAT: https://github.com/settings/personal-access-tokens/new
  echo Доступ: только репозиторий Ryoq4l/marketplace-infra, право Administration: Read and write.
  echo Либо вставьте registration token из Settings - Actions - Runners - New self-hosted runner.
  set /p "INPUT_TOKEN=Введите PAT или registration token: "
)

if not defined INPUT_TOKEN (
  echo Токен не указан.
  pause
  exit /b 1
)

echo.
echo [1/5] Проверка зависимостей...
where winget >nul 2>&1
if errorlevel 1 echo winget не найден: установите Git, JDK 21, Maven и Docker Desktop вручную.

where git >nul 2>&1
if errorlevel 1 winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements

where java >nul 2>&1
if errorlevel 1 winget install --id Microsoft.OpenJDK.21 -e --source winget --accept-package-agreements --accept-source-agreements

where mvn >nul 2>&1
if errorlevel 1 winget install --id Apache.Maven -e --source winget --accept-package-agreements --accept-source-agreements

where docker >nul 2>&1
if errorlevel 1 winget install --id Docker.DockerDesktop -e --source winget --accept-package-agreements --accept-source-agreements

echo.
echo [2/5] Подготовка runner...
if not exist "%RUNNER_DIR%" mkdir "%RUNNER_DIR%"
cd /d "%RUNNER_DIR%"

if not exist "config.cmd" (
  echo Скачивание GitHub Actions Runner v%RUNNER_VERSION%...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest -Uri 'https://github.com/actions/runner/releases/download/v%RUNNER_VERSION%/actions-runner-win-x64-%RUNNER_VERSION%.zip' -OutFile 'actions-runner.zip'"
  if errorlevel 1 (
    echo Не удалось скачать runner.
    pause
    exit /b 1
  )
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Path 'actions-runner.zip' -DestinationPath '.' -Force"
  if errorlevel 1 (
    echo Не удалось распаковать runner.
    pause
    exit /b 1
  )
  del /q "actions-runner.zip"
)

set "REG_TOKEN=%INPUT_TOKEN%"
set "TOKEN_FILE=%TEMP%\runner-token-%RANDOM%%RANDOM%.txt"
if /i "%INPUT_TOKEN:~0,2%"=="gh" goto :exchange
if /i "%INPUT_TOKEN:~0,11%"=="github_pat_" goto :exchange
goto :configure

:exchange
echo.
echo [3/5] Получение registration token через GitHub API...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$repo = $env:REPO_URL -replace '^https://github.com/', ''; $headers = @{ Authorization = 'Bearer ' + $env:INPUT_TOKEN; Accept = 'application/vnd.github+json'; 'X-GitHub-Api-Version' = '2022-11-28' }; try { $r = Invoke-RestMethod -Method Post -Uri ('https://api.github.com/repos/' + $repo + '/actions/runners/registration-token') -Headers $headers; [System.IO.File]::WriteAllText($env:TOKEN_FILE, $r.token) } catch { Write-Host ('Ошибка GitHub API: ' + $_.Exception.Message); exit 1 }"
if errorlevel 1 (
  echo Не удалось получить registration token. Проверьте PAT и право Administration: Read and write.
  if exist "%TOKEN_FILE%" del /q "%TOKEN_FILE%"
  pause
  exit /b 1
)
for /f "usebackq delims=" %%T in ("%TOKEN_FILE%") do set "REG_TOKEN=%%T"
del /q "%TOKEN_FILE%" >nul 2>&1

:configure
if exist ".runner" (
  echo.
  echo Runner уже настроен в %RUNNER_DIR%. Перезапуск службы...
  svc.cmd restart
  if errorlevel 1 (
    echo Не удалось перезапустить службу runner.
    pause
    exit /b 1
  )
  goto :done
)

echo.
echo [4/5] Настройка и установка службы runner...
call config.cmd --unattended --replace --url "%REPO_URL%" --token "%REG_TOKEN%" --name "%RUNNER_NAME%" --work "_work" --runasservice
if errorlevel 1 (
  echo Ошибка настройки runner. Проверьте токен и права администратора.
  pause
  exit /b 1
)

echo.
echo [5/5] Запуск службы runner...
svc.cmd start
if errorlevel 1 (
  echo Не удалось запустить службу runner.
  pause
  exit /b 1
)

:done
echo.
echo Готово. Runner установлен в %RUNNER_DIR% и запущен как служба.
echo Проверить статус: "%RUNNER_DIR%\svc.cmd" status
echo Если зависимости устанавливались впервые, перезагрузите ПК перед деплоем.
pause
