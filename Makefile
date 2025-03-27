.PHONY: deploy

# Проверяем наличие переменных окружения
check-env:
	@if [ -z "$(DEPLOY_HOST)" ] || [ -z "$(DEPLOY_USER)" ]; then \
		echo "Error: DEPLOY_HOST and DEPLOY_USER must be set"; \
		exit 1; \
	fi

# Копируем файлы на сервер
copy-files: check-env
	scp -r .env docker-compose.yml Dockerfile $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/
	scp -r bot.py requirements.txt $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/

# Запускаем деплой на сервере
deploy: copy-files
	ssh $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd ~/chatops-bot && \
		docker-compose down || true && \
		docker-compose build --no-cache && \
		docker-compose up -d && \
		docker system prune -f'
