#!/bin/sh

# Подготовка SSH
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo "$DEPLOY_KEY" > ~/.ssh/deploy-key
chmod 600 ~/.ssh/deploy-key
ssh-keyscan -H $DEPLOY_HOST >> ~/.ssh/known_hosts
eval $(ssh-agent -s)
ssh-add ~/.ssh/deploy-key
echo -e "Host *\n\tStrictHostKeyChecking no\n" > ~/.ssh/config

# Проверка SSH подключения
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'"; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

# Создание директории деплоя на сервере
ssh -i ~/.ssh/deploy-key $DEPLOY_USER@$DEPLOY_HOST "sudo mkdir -p /opt/chatops-bot && sudo chown $DEPLOY_USER:$DEPLOY_USER /opt/chatops-bot"

echo "Deploy host preparation completed successfully!"
