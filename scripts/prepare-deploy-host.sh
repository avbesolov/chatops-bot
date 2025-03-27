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
echo "$DEPLOY_KEY" > ~/.ssh/deploy-key
chmod 600 ~/.ssh/deploy-key

# Добавляем хост в known_hosts без проверки
ssh-keyscan -H $DEPLOY_HOST >> ~/.ssh/known_hosts

# Запускаем ssh-agent и добавляем ключ
eval $(ssh-agent -s)
ssh-add ~/.ssh/deploy-key

# Создаем конфигурацию SSH
echo -e "Host *\n\tStrictHostKeyChecking no\n" > ~/.ssh/config

# Проверяем подключение
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'"; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
