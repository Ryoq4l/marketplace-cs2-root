@echo off
setlocal
set "ROOT=%~dp0"
call :sync "marketplace-auth" "https://github.com/Ryoq4l/marketplace-auth.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-catalog" "https://github.com/Ryoq4l/marketplace-catalog.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-common" "https://github.com/Ryoq4l/marketplace-common.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-eureka" "https://github.com/Ryoq4l/marketplace-eureka.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-gateway" "https://github.com/Ryoq4l/marketplace-gateway.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-infra" "https://github.com/Ryoq4l/marketplace-infra.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-order" "https://github.com/Ryoq4l/marketplace-order.git"
if errorlevel 1 exit /b 1
call :sync "marketplace-wallet" "https://github.com/Ryoq4l/marketplace-wallet.git"
if errorlevel 1 exit /b 1
call :sync "frontend\marketplace-web" "https://github.com/Ryoq4l/skin-market-frontend.git"
if errorlevel 1 exit /b 1
exit /b 0

:sync
set "REL=%~1"
set "URL=%~2"
set "TARGET=%ROOT%%REL%"
if exist "%TARGET%\.git" (
  echo Updating %REL%
  git -C "%TARGET%" pull --ff-only
  if errorlevel 1 exit /b 1
  exit /b 0
)
if exist "%TARGET%" (
  echo Skipping %REL%: directory exists and is not a git repository
  exit /b 0
)
for %%I in ("%TARGET%") do set "PARENT=%%~dpI"
if not exist "%PARENT%" mkdir "%PARENT%"
echo Cloning %REL%
git clone "%URL%" "%TARGET%"
if errorlevel 1 exit /b 1
exit /b 0
