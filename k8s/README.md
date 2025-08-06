# Kubernetes манифесты для ChatOps Bot

## Описание
Данные манифесты предназначены для развертывания ChatOps бота в кластере Kubernetes в namespace `otus-app`.

## Содержимое
- `configmap.yaml` - конфигурационные данные (GitLab URL, доступные проекты)
- `secret.yaml` - секретные данные (токены Telegram/GitLab, ID проектов)
- `deployment.yaml` - развертывание приложения с health checks
- `kustomization.yaml` - конфигурация Kustomize для автоматического деплоя

## Автоматический деплой через CI/CD

**Рекомендуемый способ деплоя** - через GitLab CI/CD pipeline:

1. Установите переменные в GitLab CI/CD Settings → Variables:
   - `K8S_DEPLOY=true` - для деплоя в Kubernetes
   - `TELEGRAM_TOKEN` - токен Telegram бота
   - `GITLAB_TOKEN` - токен GitLab API
   - `ALLOWED_USERS` - список разрешенных пользователей
   - ID проектов GitLab

2. Убедитесь, что GitLab Agent настроен и работает в кластере Kubernetes

2. При коммите в ветку `main` автоматически:
   - Собирается Docker образ
   - Применяются манифесты через Kustomize
   - Проверяется готовность deployment

## Ручная подготовка (если не используете CI/CD)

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

## Установка

### Автоматический деплой (рекомендуется)
```bash
# Просто запустите pipeline в GitLab
# Или вручную:
kubectl apply -k .
```

### Ручная установка
```bash
# Установка с помощью kubectl apply
kubectl apply -k .

# Или с помощью kustomize
kustomize build . | kubectl apply -f -
```

## Проверка статуса
```bash
# Проверка статуса пода
kubectl get pods -n otus-app -l app=chatops-bot

# Просмотр логов
kubectl logs -n otus-app -l app=chatops-bot

# Проверка deployment
kubectl get deployment -n otus-app chatops-bot
```

## Удаление
```bash
kubectl delete -k .
```

## Особенности

- **Namespace**: `otus-app`
- **Health checks**: Проверка доступности директории логов
- **Логи**: Хранятся в `emptyDir` volume
- **Ресурсы**: CPU 100m-300m, Memory 128Mi-256Mi
