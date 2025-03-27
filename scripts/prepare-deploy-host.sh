#!/bin/sh

# Проверяем наличие переменных окружения
if [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_USER" ] || [ -z "$DEPLOY_KEY" ]; then
    echo "Error: Required environment variables are not set"
    exit 1
fi

# Создаем директорию для SSH ключа
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Проверяем формат ключа
if echo "$DEPLOY_KEY" | grep -q "BEGIN OPENSSH PRIVATE KEY"; then
    echo "Key format is correct (OpenSSH)"
else
    echo "Error: Invalid key format. Key should be in OpenSSH format"
    exit 1
fi

# Записываем SSH ключ
echo "$DEPLOY_KEY" > ~/.ssh/id_ed25519
chmod 600 ~/.ssh/id_ed25519

# Проверяем права на файл ключа
if [ ! -f ~/.ssh/id_ed25519 ]; then
    echo "Error: Failed to create SSH key file"
    exit 1
fi

if [ "$(stat -c %a ~/.ssh/id_ed25519)" != "600" ]; then
    echo "Error: SSH key file has incorrect permissions"
    exit 1
fi

# Добавляем хост в known_hosts без проверки
ssh-keyscan -H $DEPLOY_HOST >> ~/.ssh/known_hosts

# Проверяем подключение с выводом ошибки
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -i ~/.ssh/id_ed25519 -v $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'" 2>&1 | grep -v "debug1:"; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct (should be OpenSSH format)"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
