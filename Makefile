.PHONY: deploy

prepare-env-file:
	@echo "TELEGRAM_TOKEN=\"$(shell echo -n '${TELEGRAM_TOKEN}' | base64 -d)\"" >> .env
	@echo "GITLAB_URL=\"$(shell echo -n '${GITLAB_URL}' | base64 -d)\"" >> .env
	@echo "GITLAB_TOKEN=\"$(shell echo -n '${GITLAB_TOKEN}' | base64 -d)\"" >> .env
	@echo "GITLAB_PROJECT_USERS_API_ID=\"$(shell echo -n '${GITLAB_PROJECT_USERS_API_ID}' | base64 -d)\"" >> .env
	@echo "GITLAB_PROJECT_DOCUMENTS_API_ID=\"$(shell echo -n '${GITLAB_PROJECT_DOCUMENTS_API_ID}' | base64 -d)\"" >> .env
	@echo "GITLAB_PROJECT_DASHBOARD_UI_ID=\"$(shell echo -n '${GITLAB_PROJECT_DASHBOARD_UI_ID}' | base64 -d)\"" >> .env
	@echo "GITLAB_PROJECT_DEPLOY_APP_ID=\"$(shell echo -n '${GITLAB_PROJECT_DEPLOY_APP_ID}' | base64 -d)\"" >> .env
	@echo "ALLOWED_USERS=\"$(shell echo -n '${ALLOWED_USERS}' | base64 -d)\"" >> .env

copy-files: prepare-env-file
	@scp -i ~/.ssh/deploy-key -r .env docker-compose.yml Dockerfile $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/
	@scp -i ~/.ssh/deploy-key -r bot.py requirements.txt $(DEPLOY_USER)@$(DEPLOY_HOST):~/chatops-bot/

deploy: copy-files
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd ~/chatops-bot && \
		docker-compose down || true && \
		docker-compose build --no-cache && \
		docker-compose up -d && \
		docker system prune -f'
