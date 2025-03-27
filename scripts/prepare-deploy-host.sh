#!/bin/sh

# Проверяем наличие переменных окружения
if [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_USER" ] || [ -z "$DEPLOY_KEY" ]; then
    echo "Error: Required environment variables are not set"
    exit 1
fi

# Создаем директорию для SSH ключа
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Записываем SSH ключ
echo "$DEPLOY_KEY" > ~/.ssh/id_ed25519
chmod 600 ~/.ssh/id_ed25519

# Добавляем хост в known_hosts без проверки
ssh-keyscan -H $DEPLOY_HOST >> ~/.ssh/known_hosts

# Проверяем подключение
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -i ~/.ssh/id_ed25519 $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'"; then
    echo "Error: Failed to connect to deploy host"
    exit 1
fi

echo "Deploy host preparation completed successfully"
