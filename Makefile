.PHONY: deploy copy-files

copy-files:
	@base64 .env > .env.base64
	@scp -i ~/.ssh/deploy-key -r \
		.env.base64 \
		docker-compose.yml \
		Dockerfile \
		bot.py \
		requirements.txt \
		$(DEPLOY_USER)@$(DEPLOY_HOST):/opt/chatops-bot/
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd /opt/chatops-bot && base64 -d .env.base64 > .env && rm .env.base64'
	@rm .env.base64

deploy: copy-files
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd /opt/chatops-bot && \
		docker compose down || true && \
		docker compose build --no-cache && \
		docker compose up -d && \
		docker system prune -f'
