# ChatOps Bot для GitLab

Telegram бот для управления деплоями GitLab через чат.

## Содержание

- [Возможности](#возможности)
- [Команды бота](#команды-бота)
- [Установка](#установка)
- [Переменные окружения](#переменные-окружения)
- [Деплой](#деплой)
  - [Локальный деплой](#локальный-деплой)
  - [CI/CD Деплой](#cicd-деплой)

## Возможности

- 🔄 Управление деплоями проектов
- 🚀 Запуск и перезапуск пайплайнов
- ⏹️ Остановка пайплайнов
- 📊 Отслеживание статуса пайплайнов
- 🔔 Уведомления об изменениях статуса
- 📋 Просмотр списка активных пайплайнов

## Команды бота

- `/start` - Начать работу с ботом
- `/deploy` - Запустить деплой проекта
- `/redeploy` - Перезапустить деплой проекта
- `/stop_pipeline` - Остановить пайплайн
- `/active_pipelines` - Показать список активных пайплайнов
- `/projects` - Показать список доступных проектов

## Установка

1. Клонируйте репозиторий:
```bash
git clone git@otusteam.gitlab.yandexcloud.net:devops/devops-2025-01/avbesolov/chatops-bot.git
cd chatops-bot
```

2. Создайте виртуальное окружение и установите зависимости:
```bash
uv venv
source .venv/bin/activate
uv pip install -r requirements.txt
```

3. Создайте файл `.env` на основе `.env.example` и заполните переменные:
```bash
cp .env.example .env
```

## Переменные окружения

Скопировать файл `.env.example` и актуализировать:
```bash
cp .env.example .env
```

Необходимые переменные окружения:
- `TELEGRAM_TOKEN` - токен Telegram бота
- `GITLAB_URL` - URL вашего GitLab сервера
- `GITLAB_TOKEN` - токен доступа к GitLab API
- `GITLAB_PROJECT_USERS_API_ID` - ID проекта Users API
- `GITLAB_PROJECT_DASHBOARD_UI_ID` - ID проекта Dashboard UI
- `GITLAB_PROJECT_DEPLOY_APP_ID` - ID проекта Deploy App
- `ALLOWED_USERS` - список разрешенных пользователей (через запятую)

## Деплой

### Локальный деплой

1. Подготовьте SSH ключ для деплоя:
```bash
ssh-keygen -t ed25519 -C "your_email@example.com" -f ~/.ssh/deploy-key
```

2. Добавьте публичный ключ на сервер деплоя:
```bash
ssh-copy-id -i ~/.ssh/deploy-key.pub user@deploy-host
```

3. Запустите деплой:
```bash
make deploy
```

### CI/CD Деплой

Деплой выполняется автоматически через GitLab CI/CD при пуше в ветку `main`.

В настройках CI/CD GitLab (Settings -> CI/CD -> Variables) должны быть указаны следующие переменные:
- `TELEGRAM_TOKEN` - должна быть зашифрована в `base64`
- `GITLAB_URL`
- `GITLAB_TOKEN` - должна быть зашифрована в `base64`
- `GITLAB_PROJECT_USERS_API_ID`
- `GITLAB_PROJECT_DOCUMENTS_API_ID`
- `GITLAB_PROJECT_DASHBOARD_UI_ID`
- `GITLAB_PROJECT_DEPLOY_APP_ID`
- `ALLOWED_USERS`
- `DEPLOY_HOST`
- `DEPLOY_USER`
- `DEPLOY_KEY`
