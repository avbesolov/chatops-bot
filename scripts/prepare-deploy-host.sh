#!/bin/sh

# Проверяем наличие необходимых переменных окружения
if [ -z "$DEPLOY_USER" ] || [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_KEY" ]; then
    echo "Error: Required environment variables are not set"
    echo "Please set: DEPLOY_USER, DEPLOY_HOST, DEPLOY_KEY"
    exit 1
fi

# Создаем директорию .ssh
mkdir -p /home/$DEPLOY_USER/.ssh
chmod 700 /home/$DEPLOY_USER/.ssh
chown $DEPLOY_USER:$DEPLOY_USER /home/$DEPLOY_USER/.ssh

# Отладочная информация
echo "Debug: Checking DEPLOY_KEY length: ${#DEPLOY_KEY}"
echo "Debug: First 50 chars of DEPLOY_KEY: ${DEPLOY_KEY:0:50}"

# Декодируем и сохраняем ключ
echo "$DEPLOY_KEY" | base64 -d > /home/$DEPLOY_USER/.ssh/deploy-key
if [ $? -ne 0 ]; then
    echo "Error: Failed to decode SSH key"
    echo "Debug: base64 decode failed"
    exit 1
fi

# Устанавливаем правильные права и владельца
chmod 600 /home/$DEPLOY_USER/.ssh/deploy-key
chown $DEPLOY_USER:$DEPLOY_USER /home/$DEPLOY_USER/.ssh/deploy-key

# Проверяем содержимое декодированного ключа
echo "Debug: First line of decoded key:"
head -n 1 /home/$DEPLOY_USER/.ssh/deploy-key

# Проверяем формат ключа с выводом ошибок
echo "Debug: Running ssh-keygen -l check..."
ssh-keygen -l -f /home/$DEPLOY_USER/.ssh/deploy-key 2>&1 || {
    echo "Error: Invalid SSH key format"
    echo "Debug: Key format check failed"
    echo "Debug: Key file permissions:"
    ls -l /home/$DEPLOY_USER/.ssh/deploy-key
    echo "Debug: Key file content (first 3 lines):"
    head -n 3 /home/$DEPLOY_USER/.ssh/deploy-key
    exit 1
}

# Добавляем ключ хоста
ssh-keyscan -H $DEPLOY_HOST >> /home/$DEPLOY_USER/.ssh/known_hosts 2>/dev/null
chown $DEPLOY_USER:$DEPLOY_USER /home/$DEPLOY_USER/.ssh/known_hosts

# Пробуем подключиться
if ! ssh -o StrictHostKeyChecking=no -i /home/$DEPLOY_USER/.ssh/deploy-key -v $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'" 2>&1; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
