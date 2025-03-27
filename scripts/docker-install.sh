#!/bin/sh

# Проверяем наличие переменных окружения
if [ -z "$DEPLOY_HOST" ] || [ -z "$DEPLOY_USER" ]; then
    echo "Error: Required environment variables are not set"
    exit 1
fi

# Проверяем SSH подключение перед установкой Docker
if ! ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o PubkeyAuthentication=yes -o PasswordAuthentication=no $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'"; then
    echo "Error: Failed to connect to deploy host"
    exit 1
fi

# Проверяем наличие Docker на удаленном хосте
if ssh -o StrictHostKeyChecking=no -o PubkeyAuthentication=yes -o PasswordAuthentication=no $DEPLOY_USER@$DEPLOY_HOST "command -v docker >/dev/null 2>&1"; then
    echo "Docker is already installed on the remote host"
else
    echo "Installing Docker on the remote host..."

    # Устанавливаем Docker
    ssh -o StrictHostKeyChecking=no -o PubkeyAuthentication=yes -o PasswordAuthentication=no $DEPLOY_USER@$DEPLOY_HOST '
        # Удаляем старые версии Docker если они есть
        sudo apt-get remove -y docker docker-engine docker.io containerd runc || true

        # Устанавливаем необходимые пакеты
        sudo apt-get update
        sudo apt-get install -y \
            apt-transport-https \
            ca-certificates \
            curl \
            gnupg \
            lsb-release

        # Добавляем официальный GPG ключ Docker
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

        # Настраиваем репозиторий
        echo \
            "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
            $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

        # Устанавливаем Docker
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io

        # Добавляем пользователя в группу docker
        sudo usermod -aG docker $USER

        # Устанавливаем Docker Compose
        sudo curl -L "https://github.com/docker/compose/releases/download/v2.24.1/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
        sudo chmod +x /usr/local/bin/docker-compose
    '

    echo "Docker installation completed"
fi

# Проверяем работу Docker
if ! ssh -o StrictHostKeyChecking=no -o PubkeyAuthentication=yes -o PasswordAuthentication=no $DEPLOY_USER@$DEPLOY_HOST "docker --version"; then
    echo "Error: Docker installation failed"
    exit 1
fi

echo "Docker setup completed successfully"
