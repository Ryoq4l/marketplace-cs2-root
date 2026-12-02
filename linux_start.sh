#!/bin/bash
set -e

echo "========================================================"
echo "Установка окружения для CS2 Marketplace (Linux)"
echo "========================================================"

# Проверка на root
if [ "$EUID" -ne 0 ]; then
  echo "Пожалуйста, запустите скрипт с sudo: sudo ./install-and-clone.sh"
  exit 1
fi

# --- ЭТАП 1: УСТАНОВКА ---
echo "[ЭТАП 1/2] Установка Git, Java 21, Maven и Docker..."
apt-get update -y
apt-get install -y git openjdk-21-jdk maven curl

# Установка Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
rm get-docker.sh

# --- ЭТАП 2: ПОДГОТОВКА RUNNER ---
echo "[ЭТАП 2/2] Подготовка Self-hosted Runner..."

REAL_USER=${SUDO_USER:-$USER}
REAL_HOME=$(eval echo "~$REAL_USER")
RUNNER_DIR="$REAL_HOME/actions-runner"

mkdir -p "$RUNNER_DIR"
cd "$RUNNER_DIR"

echo "Скачивание Runner (v2.329.0)..."
curl -o actions-runner-linux-x64-2.329.0.tar.gz -L https://github.com/actions/runner/releases/download/v2.329.0/actions-runner-linux-x64-2.329.0.tar.gz
tar xzf ./actions-runner-linux-x64-2.329.0.tar.gz
rm actions-runner-linux-x64-2.329.0.tar.gz

# Даем права пользователю
chown -R "$REAL_USER:$REAL_USER" "$RUNNER_DIR"

# Добавляем в группу docker
usermod -aG docker "$REAL_USER"

echo ""
echo "========================================================"
echo "ГОТОВО!"
echo ""
echo "1. Runner скачан в: $RUNNER_DIR"
echo "2. Перезайдите в систему (или выполните 'newgrp docker'),"
echo "   чтобы применились права на Docker."
echo "3. Настройте Runner, выполнив:"
echo "   cd $RUNNER_DIR"
echo "   ./config.sh --url https://github.com/Ryoq4l/marketplace-infra --token ВАШ_ТОКЕН"
echo "4. Установите его как сервис: sudo ./svc.sh install && sudo ./svc.sh start"
echo "5. Деплой теперь происходит строго через GitHub Actions."
echo "========================================================"
