.PHONY: deploy

# Проверяем наличие переменных окружения
check-env:
	@if [ -z "$(DEPLOY_HOST)" ] || [ -z "$(DEPLOY_USER)" ]; then \
		echo "Error: DEPLOY_HOST and DEPLOY_USER must be set"; \
		exit 1; \
	fi

prepare-env:
	@echo "TELEGRAM_TOKEN=\"${TELEGRAM_TOKEN}\"" >> .env
	@echo "GITLAB_URL=\"${GITLAB_URL}\"" >> .env
	@echo "GITLAB_TOKEN=\"${GITLAB_TOKEN}\"" >> .env
	@echo "GITLAB_PROJECT_USERS_API_ID=\"${GITLAB_PROJECT_USERS_API_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DOCUMENTS_API_ID=\"${GITLAB_PROJECT_DOCUMENTS_API_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DASHBOARD_UI_ID=\"${GITLAB_PROJECT_DASHBOARD_UI_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DEPLOY_APP_ID=\"${GITLAB_PROJECT_DEPLOY_APP_ID}\"" >> .env
	@echo "ALLOWED_USERS=\"${ALLOWED_USERS}\"" >> .env

# Копируем файлы на сервер
copy-files: check-env prepare-env
	scp -i ~/.ssh/deploy-key -r .env docker-compose.yml Dockerfile $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/
	scp -i ~/.ssh/deploy-key -r bot.py requirements.txt $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/

# Запускаем деплой на сервере
deploy: copy-files
	ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd ~/chatops-bot && \
		docker-compose down || true && \
		docker-compose build --no-cache && \
		docker-compose up -d && \
		docker system prune -f'
