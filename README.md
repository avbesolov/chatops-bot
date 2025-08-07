# ChatOps Bot для GitLab

Telegram бот для управления деплоями GitLab через чат с полной интеграцией в Kubernetes.

## 🚀 Статус проекта

**✅ Полностью функционален и развернут в Kubernetes**

- 🔄 Автоматический деплой через GitLab CI/CD
- 🐳 Контейнеризация с Docker
- ☸️ Управление через Helm Charts
- 🔐 Безопасное хранение секретов в Kubernetes
- 📊 Мониторинг и логирование

## 📋 Содержание

- [Возможности](#возможности)
- [Команды бота](#команды-бота)
- [Архитектура](#архитектура)
- [Установка и настройка](#установка-и-настройка)
- [Переменные окружения](#переменные-окружения)
- [Деплой](#деплой)
  - [Локальная разработка](#локальная-разработка)
  - [Kubernetes деплой](#kubernetes-деплой)
  - [CI/CD Pipeline](#cicd-pipeline)
- [Устранение неполадок](#устранение-неполадок)

## ✨ Возможности

- 🔄 **Управление деплоями проектов** через Telegram
- 🚀 **Запуск и перезапуск пайплайнов** GitLab
- ⏹️ **Остановка пайплайнов** в реальном времени
- 📊 **Отслеживание статуса пайплайнов** с уведомлениями
- 🔔 **Автоматические уведомления** об изменениях статуса
- 📋 **Просмотр списка активных пайплайнов**
- 🛡️ **Безопасность** - только авторизованные пользователи
- ☸️ **Kubernetes интеграция** с GitLab Agent

## 🤖 Команды бота

| Команда | Описание |
|---------|----------|
| `/start` | Начать работу с ботом |
| `/deploy` | Запустить деплой проекта |
| `/redeploy` | Перезапустить деплой проекта |
| `/stop_pipeline` | Остановить пайплайн |
| `/active_pipelines` | Показать список активных пайплайнов |
| `/projects` | Показать список доступных проектов |

## 🏗️ Архитектура

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Telegram      │    │   ChatOps Bot    │    │   GitLab API    │
│     Bot         │◄──►│   (Kubernetes)   │◄──►│   (Projects)    │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                              │
                              ▼
                       ┌──────────────────┐
                       │   GitLab CI/CD   │
                       │   (Pipelines)    │
                       └──────────────────┘
```

### Компоненты:
- **Telegram Bot** - пользовательский интерфейс
- **ChatOps Bot** - основная логика (Python + python-telegram-bot)
- **Kubernetes** - оркестрация контейнеров
- **Helm Charts** - управление конфигурацией
- **GitLab API** - интеграция с проектами
- **GitLab CI/CD** - автоматизация деплоя

## 🛠️ Установка и настройка

### Предварительные требования

1. **Kubernetes кластер** с GitLab Agent
2. **GitLab Container Registry** доступ
3. **Telegram Bot Token** (от @BotFather)
4. **GitLab Personal Access Token** с правами API

### Локальная разработка

1. **Клонируйте репозиторий:**
```bash
git clone git@otusteam.gitlab.yandexcloud.net:devops/devops-2025-01/avbesolov/chatops-bot.git
cd chatops-bot
```

2. **Создайте виртуальное окружение:**
```bash
python -m venv .venv
source .venv/bin/activate  # Linux/Mac
# или
.venv\Scripts\activate     # Windows
```

3. **Установите зависимости:**
```bash
pip install -r requirements.txt
```

4. **Настройте переменные окружения:**
```bash
cp env.example .env
# Отредактируйте .env файл
```

5. **Запустите бота локально:**
```bash
python bot.py
```

## 🔧 Переменные окружения

### Для локальной разработки (.env файл)

```bash
# Telegram Bot
TELEGRAM_TOKEN=your_telegram_bot_token

# GitLab Configuration
GITLAB_URL=https://gitlab.com
GITLAB_TOKEN=your_gitlab_personal_access_token

# Project IDs
GITLAB_PROJECT_USERS_API_ID=650
GITLAB_PROJECT_DOCUMENTS_API_ID=649
GITLAB_PROJECT_DASHBOARD_UI_ID=648
GITLAB_PROJECT_DEPLOY_APP_ID=727

# Security
ALLOWED_USERS=69306131,491682638,411949804

# Logging
LOG_LEVEL=INFO
```

### Для GitLab CI/CD (Variables)

| Переменная | Описание | Тип | Обязательная |
|------------|----------|-----|--------------|
| `TELEGRAM_TOKEN` | Токен Telegram бота | base64 | ✅ |
| `GITLAB_TOKEN` | GitLab Personal Access Token | base64 | ✅ |
| `ALLOWED_USERS` | Список разрешенных пользователей | string | ✅ |
| `GITLAB_PROJECT_USERS_API_ID` | ID проекта Users API | string | ✅ |
| `GITLAB_PROJECT_DOCUMENTS_API_ID` | ID проекта Documents API | string | ✅ |
| `GITLAB_PROJECT_DASHBOARD_UI_ID` | ID проекта Dashboard UI | string | ✅ |
| `GITLAB_PROJECT_DEPLOY_APP_ID` | ID проекта Deploy App | string | ✅ |
| `GITLAB_REGISTRY_TOKEN` | Токен для Container Registry | string | ✅ |
| `KUBERNETES_NAMESPACE` | Kubernetes namespace | string | ✅ |
| `KUBE_CONTEXT` | Kubernetes context | string | ✅ |
| `K8S_DEPLOY` | Флаг для запуска деплоя | boolean | ❌ |

## 🚀 Деплой

### Локальная разработка

```bash
# Сборка Docker образа
docker build -t chatops-bot .

# Запуск с Docker Compose
docker-compose up -d

# Или напрямую
docker run -d --name chatops-bot \
  --env-file .env \
  chatops-bot
```

### Kubernetes деплой

#### Автоматический деплой (рекомендуется)

1. **Настройте GitLab CI/CD переменные** (см. выше)
2. **Сделайте коммит в main ветку:**
```bash
git add .
git commit -m "Update bot configuration"
git push origin main
```

3. **Pipeline запустится автоматически** и развернет бота в Kubernetes

#### Ручной деплой

1. **Установите переменную для запуска:**
```bash
# В GitLab CI/CD Variables добавьте:
K8S_DEPLOY = true
```

2. **Запустите pipeline вручную** через GitLab UI

#### Helm деплой (локально)

```bash
# Создайте namespace
kubectl create namespace chatops

# Установите секреты
kubectl create secret generic chatops-bot-secret \
  --from-literal=TELEGRAM_TOKEN=your_token \
  --from-literal=GITLAB_TOKEN=your_token \
  --namespace=chatops

# Деплой через Helm
helm upgrade --install chatops-bot helm-chart/ \
  --namespace chatops \
  --set secrets.telegramToken=your_token \
  --set secrets.gitlabToken=your_token
```

### CI/CD Pipeline

Pipeline состоит из двух стадий:

1. **Build** - сборка Docker образа с Kaniko
2. **Deploy** - деплой в Kubernetes через Helm

#### Особенности pipeline:

- ✅ **Kaniko** для безопасной сборки образов
- ✅ **Helm Charts** для управления конфигурацией
- ✅ **Автоматическое декодирование** base64 токенов
- ✅ **Создание секретов** для GitLab Registry
- ✅ **Health checks** и мониторинг

## 🔍 Устранение неполадок

### Частые проблемы

#### 1. ImagePullBackOff
```bash
# Проверьте секрет для registry
kubectl get secret -n chatops gitlab-registry-secret

# Проверьте права токена
kubectl describe pod -n chatops <pod-name>
```

#### 2. CrashLoopBackOff
```bash
# Проверьте логи
kubectl logs -n chatops <pod-name>

# Проверьте секреты
kubectl get secret -n chatops chatops-bot-secret -o yaml
```

#### 3. Invalid Token
```bash
# Проверьте декодирование токенов
echo $TELEGRAM_TOKEN | base64 -d
echo $GITLAB_TOKEN | base64 -d
```

### Полезные команды

```bash
# Статус подов
kubectl get pods -n chatops

# Логи бота
kubectl logs -n chatops -l app.kubernetes.io/name=chatops-bot

# Описание пода
kubectl describe pod -n chatops <pod-name>

# Проверка секретов
kubectl get secret -n chatops

# Helm статус
helm status chatops-bot -n chatops
```

## 📊 Мониторинг

### Логирование

Логи сохраняются в:
- **Kubernetes:** `kubectl logs -n chatops <pod-name>`
- **Файловая система:** `/app/logs/` (внутри контейнера)

### Health Checks

Бот имеет настроенные health checks:
- **Startup Probe:** проверка готовности к запуску
- **Liveness Probe:** проверка работоспособности
- **Readiness Probe:** проверка готовности к работе

## 🤝 Вклад в проект

1. Форкните репозиторий
2. Создайте feature ветку
3. Внесите изменения
4. Создайте Merge Request

## 📄 Лицензия

Проект разработан в рамках обучения DevOps.

---

**🎉 ChatOps Bot готов к работе! Управляйте деплоями прямо из Telegram!**
