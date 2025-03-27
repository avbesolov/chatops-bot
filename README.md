# ChatOps Bot для GitLab

Telegram бот для управления пайплайнами GitLab через чат.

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
- `/list` - Показать список активных пайплайнов
- `/projects` - Показать список доступных проектов

## Установка

1. Клонируйте репозиторий:
```bash
git clone <repository-url>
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

В файле `.env` необходимо указать:
```env
TELEGRAM_TOKEN=your_telegram_bot_token
GITLAB_URL=your_gitlab_url
GITLAB_TOKEN=your_gitlab_token
GITLAB_PROJECT_USERS_API_ID=your_project_id
GITLAB_PROJECT_DOCUMENTS_API_ID=your_project_id
GITLAB_PROJECT_DASHBOARD_UI_ID=your_project_id
GITLAB_PROJECT_DEPLOY_APP_ID=your_project_id
ALLOWED_USERS=username1,username2
```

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

Деплой автоматически выполняется через GitLab CI/CD при пуше в ветку `main`.

В настройках CI/CD GitLab (Settings -> CI/CD -> Variables) должны быть указаны следующие переменные:
- `TELEGRAM_TOKEN`
- `GITLAB_URL`
- `GITLAB_TOKEN`
- `GITLAB_PROJECT_USERS_API_ID`
- `GITLAB_PROJECT_DOCUMENTS_API_ID`
- `GITLAB_PROJECT_DASHBOARD_UI_ID`
- `GITLAB_PROJECT_DEPLOY_APP_ID`
- `ALLOWED_USERS`
- `DEPLOY_HOST`
- `DEPLOY_USER`
- `DEPLOY_KEY`
