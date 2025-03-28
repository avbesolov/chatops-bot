.PHONY: deploy copy-files

copy-files:
	@scp -i ~/.ssh/deploy-key -r \
		.env \
		docker-compose.yml \
		Dockerfile \
		bot.py \
		requirements.txt \
		$(DEPLOY_USER)@$(DEPLOY_HOST):/opt/chatops-bot/

deploy: copy-files
	@ssh -i ~/.ssh/deploy-key $(DEPLOY_USER)@$(DEPLOY_HOST) 'cd /opt/chatops-bot && \
		docker compose down || true && \
		docker compose build --no-cache && \
		docker compose up -d && \
		docker system prune -f'
