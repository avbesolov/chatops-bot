#!/bin/sh

# Проверяем наличие необходимых переменных окружения
if [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_KEY" ]; then
    echo "Error: Required environment variables are not set"
    echo "Please set: DEPLOY_HOST, DEPLOY_KEY"
    exit 1
fi

# Определяем пользователя
if [ -n "$DEPLOY_USER" ]; then
    SSH_USER="$DEPLOY_USER"
else
    SSH_USER=$(whoami)
fi

# Проверяем, не запущен ли скрипт от root
if [ "$SSH_USER" = "root" ]; then
    echo "Error: Script cannot be run as root"
    echo "Please run as user: abesolov"
    exit 1
fi

SSH_DIR="/home/$SSH_USER/.ssh"

# Создаем директорию .ssh с правильными правами
sudo mkdir -p $SSH_DIR
sudo chown $SSH_USER:$SSH_USER $SSH_DIR
sudo chmod 700 $SSH_DIR

# Отладочная информация
echo "Debug: Using SSH user: $SSH_USER"
echo "Debug: SSH directory: $SSH_DIR"
echo "Debug: Checking DEPLOY_KEY length: ${#DEPLOY_KEY}"
echo "Debug: First 50 chars of DEPLOY_KEY: ${DEPLOY_KEY:0:50}"

# Декодируем и сохраняем ключ
echo "$DEPLOY_KEY" | base64 -d | sudo tee $SSH_DIR/deploy-key > /dev/null
if [ $? -ne 0 ]; then
    echo "Error: Failed to decode SSH key"
    echo "Debug: base64 decode failed"
    exit 1
fi

# Устанавливаем правильные права и владельца
sudo chown $SSH_USER:$SSH_USER $SSH_DIR/deploy-key
sudo chmod 600 $SSH_DIR/deploy-key

# Проверяем содержимое декодированного ключа
echo "Debug: First line of decoded key:"
head -n 1 $SSH_DIR/deploy-key

# Проверяем формат ключа с выводом ошибок
echo "Debug: Running ssh-keygen -l check..."
ssh-keygen -l -f $SSH_DIR/deploy-key 2>&1 || {
    echo "Error: Invalid SSH key format"
    echo "Debug: Key format check failed"
    echo "Debug: Key file permissions:"
    ls -l $SSH_DIR/deploy-key
    echo "Debug: Key file content (first 3 lines):"
    head -n 3 $SSH_DIR/deploy-key
    exit 1
}

# Добавляем ключ хоста
ssh-keyscan -H $DEPLOY_HOST | sudo tee -a $SSH_DIR/known_hosts > /dev/null
sudo chown $SSH_USER:$SSH_USER $SSH_DIR/known_hosts

# Пробуем подключиться
if ! ssh -o StrictHostKeyChecking=no -i $SSH_DIR/deploy-key -v $SSH_USER@$DEPLOY_HOST "echo 'SSH connection successful'" 2>&1; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
