# Kubernetes манифесты для ChatOps Bot

## ⚠️ Устаревший способ деплоя

**ВНИМАНИЕ:** Данные манифесты используются только для ручного деплоя. 

**Рекомендуемый способ:** Используйте [Helm Charts](../helm-chart/) и [GitLab CI/CD](../.gitlab-ci.yml).

## Описание
Данные манифесты предназначены для развертывания ChatOps бота в кластере Kubernetes в namespace `chatops`.

## Содержимое
- `namespace.yaml` - создание namespace `chatops`
- `configmap.yaml` - конфигурационные данные (GitLab URL, доступные проекты)
- `secret.yaml` - секретные данные (токены Telegram/GitLab, ID проектов)
- `registry-secret.yaml` - секрет для доступа к GitLab Container Registry
- `deployment.yaml` - развертывание приложения с health checks
- `kustomization.yaml` - конфигурация Kustomize для автоматического деплоя

## 🚀 Рекомендуемый способ деплоя

**Используйте Helm Charts и GitLab CI/CD:**

1. **Автоматический деплой** (рекомендуется):
   ```bash
   # Просто сделайте коммит в main ветку
   git add .
   git commit -m "Update configuration"
   git push origin main
   ```

2. **Ручной деплой через Helm:**
   ```bash
   helm upgrade --install chatops-bot helm-chart/ \
     --namespace chatops \
     --set secrets.telegramToken=your_token \
     --set secrets.gitlabToken=your_token
   ```

## 📋 Ручная подготовка (устаревший способ)

> ⚠️ Этот способ устарел. Используйте Helm Charts.

Перед установкой необходимо выполнить следующие шаги:

1. Отредактировать `secret.yaml`, заполнив реальные значения:
   - `TELEGRAM_TOKEN` - токен Telegram бота
   - `GITLAB_TOKEN` - токен GitLab API
   - `ALLOWED_USERS` - список ID пользователей через запятую
   - ID проектов GitLab

2. Отредактировать `configmap.yaml`, указав:
   - `GITLAB_URL` - URL вашего GitLab сервера
   - `AVAILABLE_PROJECTS` - список доступных проектов

3. В `deployment.yaml` заменить `${REGISTRY_URL}` на реальный URL вашего Docker-реестра.

4. Отредактировать `registry-secret.yaml` для доступа к GitLab Container Registry.

## Установка (устаревший способ)

```bash
# Установка с помощью kubectl apply
kubectl apply -k .

# Или с помощью kustomize
kustomize build . | kubectl apply -f -
```

## Проверка статуса
```bash
# Проверка статуса пода
kubectl get pods -n chatops -l app=chatops-bot

# Просмотр логов
kubectl logs -n chatops -l app=chatops-bot

# Проверка deployment
kubectl get deployment -n chatops chatops-bot

# Проверка секретов
kubectl get secret -n chatops
```

## Удаление
```bash
kubectl delete -k .
```

## Особенности

- **Namespace**: `chatops` (изменено с `otus-app`)
- **Health checks**: Проверка доступности директории логов
- **Логи**: Хранятся в `emptyDir` volume
- **Ресурсы**: CPU 100m-300m, Memory 128Mi-256Mi
- **Image Pull Secrets**: Автоматическое создание секрета для GitLab Registry

## 🔄 Миграция на Helm

Для перехода на Helm Charts:

1. **Удалите старые ресурсы:**
   ```bash
   kubectl delete -k .
   ```

2. **Используйте Helm деплой:**
   ```bash
   helm upgrade --install chatops-bot helm-chart/ --namespace chatops
   ```

3. **Или запустите GitLab CI/CD pipeline**

## 📚 Ссылки

- [Основная документация](../README.md)
- [Быстрый старт](../QUICKSTART.md)
- [Helm Charts](../helm-chart/)
- [GitLab CI/CD](../.gitlab-ci.yml)
