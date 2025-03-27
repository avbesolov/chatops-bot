#!/bin/sh

mkdir -p ~/.ssh
echo "${SSH_PRIVATE_KEY}" > ~/.ssh/deploy-key
chmod 600 ~/.ssh/deploy-key
ssh-keyscan -H ${DEPLOY_HOST} >> ~/.ssh/known_hosts
eval $(ssh-agent -s)
ssh-add ~/.ssh/deploy-key
echo -e "Host *\n\tStrictHostKeyChecking no\n" > ~/.ssh/config
