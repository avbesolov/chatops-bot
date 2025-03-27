#!/bin/sh

# Проверяем наличие переменных окружения
if [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_USER" ] || [ -z "$DEPLOY_KEY" ]; then
    echo "Error: Required environment variables are not set"
    exit 1
fi

# Создаем директорию для SSH ключа
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Проверяем формат ключа (должен быть публичный ключ)
if echo "$DEPLOY_KEY" | grep -q "ssh-ed25519"; then
    echo "Key format is correct (public key)"
else
    echo "Error: Invalid key format. Key should be a public key (ssh-ed25519)"
    exit 1
fi

# Записываем публичный ключ
echo "$DEPLOY_KEY" > ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

# Проверяем права на файл ключа
if [ ! -f ~/.ssh/authorized_keys ]; then
    echo "Error: Failed to create authorized_keys file"
    exit 1
fi

if [ "$(stat -c %a ~/.ssh/authorized_keys)" != "600" ]; then
    echo "Error: authorized_keys file has incorrect permissions"
    exit 1
fi

# Добавляем хост в known_hosts без проверки
ssh-keyscan -H $DEPLOY_HOST >> ~/.ssh/known_hosts

# Проверяем подключение
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o PubkeyAuthentication=yes -o PasswordAuthentication=no $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'"; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The public key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct (should be ssh-ed25519)"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
