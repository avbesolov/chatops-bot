.PHONY: deploy prepare-directory

prepare-directory:
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'sudo mkdir -p /opt/chatops-bot && sudo chown $(DEPLOY_USER):$(DEPLOY_USER) /opt/chatops-bot'

prepare-env-file:
	@echo "TELEGRAM_TOKEN=\"$(shell echo -n '${TELEGRAM_TOKEN}' | base64 -d)\"" >> .env
	@echo "GITLAB_URL=\"${GITLAB_URL}\"" >> .env
	@echo "GITLAB_TOKEN=\"$(shell echo -n '${GITLAB_TOKEN}' | base64 -d)\"" >> .env
	@echo "GITLAB_PROJECT_USERS_API_ID=\"${GITLAB_PROJECT_USERS_API_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DOCUMENTS_API_ID=\"${GITLAB_PROJECT_DOCUMENTS_API_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DASHBOARD_UI_ID=\"${GITLAB_PROJECT_DASHBOARD_UI_ID}\"" >> .env
	@echo "GITLAB_PROJECT_DEPLOY_APP_ID=\"${GITLAB_PROJECT_DEPLOY_APP_ID}\"" >> .env
	@echo "ALLOWED_USERS=\"${ALLOWED_USERS}\"" >> .env

copy-files: prepare-env-file prepare-directory
	@scp -i ~/.ssh/deploy-key -r .env docker-compose.yml Dockerfile $(DEPLOY_USER)@$(DEPLOY_HOST):/opt/chatops-bot/
	@scp -i ~/.ssh/deploy-key -r bot.py requirements.txt $(DEPLOY_USER)@$(DEPLOY_HOST):/opt/chatops-bot/

deploy: copy-files
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd /opt/chatops-bot && \
		docker-compose down || true && \
		docker-compose build --no-cache && \
		docker-compose up -d && \
		docker system prune -f'
