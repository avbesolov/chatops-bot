# 🚀 Быстрый старт ChatOps Bot

## ⚡ За 5 минут к работающему боту

### 1. Предварительные требования

- ✅ Kubernetes кластер с GitLab Agent
- ✅ Telegram Bot Token (от @BotFather)
- ✅ GitLab Personal Access Token с правами API

### 2. Настройка GitLab CI/CD переменных

В настройках проекта (Settings → CI/CD → Variables) добавьте:

| Переменная | Значение | Тип |
|------------|----------|-----|
| `TELEGRAM_TOKEN` | `base64_encoded_token` | base64 |
| `GITLAB_TOKEN` | `base64_encoded_token` | base64 |
| `ALLOWED_USERS` | `69306131 491682638 411949804` | string |
| `GITLAB_PROJECT_USERS_API_ID` | `650` | string |
| `GITLAB_PROJECT_DOCUMENTS_API_ID` | `649` | string |
| `GITLAB_PROJECT_DASHBOARD_UI_ID` | `648` | string |
| `GITLAB_PROJECT_DEPLOY_APP_ID` | `727` | string |
| `GITLAB_REGISTRY_TOKEN` | `glpat-...` | string |
| `KUBERNETES_NAMESPACE` | `chatops` | string |
| `KUBE_CONTEXT` | `devops/devops-2025-01/avbesolov/otus-project:k8s-agent` | string |

### 3. Запуск деплоя

```bash
# Клонируйте репозиторий
git clone git@otusteam.gitlab.yandexcloud.net:devops/devops-2025-01/avbesolov/chatops-bot.git
cd chatops-bot

# Сделайте коммит для автоматического деплоя
git add .
git commit -m "Initial deployment"
git push origin main
```

### 4. Проверка работы

```bash
# Проверьте статус подов
kubectl get pods -n chatops

# Проверьте логи
kubectl logs -n chatops -l app.kubernetes.io/name=chatops-bot

# Проверьте секреты
kubectl get secret -n chatops
```

### 5. Тестирование в Telegram

1. Найдите вашего бота в Telegram
2. Отправьте `/start`
3. Проверьте команды:
   - `/projects` - список проектов
   - `/deploy` - запуск деплоя
   - `/active_pipelines` - активные пайплайны

## 🎯 Готово!

**ChatOps Bot развернут и готов к работе!**

---

## 🔧 Локальная разработка

```bash
# Установка зависимостей
pip install -r requirements.txt

# Настройка переменных
cp env.example .env
# Отредактируйте .env

# Запуск
python bot.py
```

## 📚 Дополнительная документация

- [Полная документация](README.md)
- [Устранение неполадок](README.md#устранение-неполадок)
- [Архитектура проекта](README.md#архитектура)
