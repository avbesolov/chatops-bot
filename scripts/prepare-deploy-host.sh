#!/bin/sh

mkdir -p /home/$DEPLOY_USER/.ssh
chmod 700 /home/$DEPLOY_USER/.ssh

echo "$DEPLOY_KEY" | base64 -d > /home/$DEPLOY_USER/.ssh/deploy-key
chmod 600 /home/$DEPLOY_USER/.ssh/deploy-key

ssh-keyscan -H $DEPLOY_HOST >> /home/$DEPLOY_USER/.ssh/known_hosts 2>/dev/null

if ! ssh -o StrictHostKeyChecking=no -i /home/$DEPLOY_USER/.ssh/deploy-key -v $DEPLOY_USER@$DEPLOY_HOST "echo 'SSH connection successful'" 2>&1; then
    echo "Error: Failed to connect to deploy host"
    echo "Please check:"
    echo "1. The key is correctly added to authorized_keys on the server"
    echo "2. The key format is correct"
    echo "3. The user has correct permissions on the server"
    exit 1
fi

echo "Deploy host preparation completed successfully"
