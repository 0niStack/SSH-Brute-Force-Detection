SHELL := /bin/bash
.PHONY: env elk-up elk-down filebeat rule attack verify clean

env:
	@test -f .env || (cp .env.example .env && echo ".env created - edit it")

elk-up: env
	cd 01-elk && docker compose --env-file ../.env up -d

elk-down:
	cd 01-elk && docker compose --env-file ../.env down

filebeat: env
	bash 02-filebeat/01-install-filebeat.sh
	bash 02-filebeat/02-configure-filebeat.sh

rule:
	bash 03-rule/create-rule.sh

attack:
	bash 04-simulate/attack.sh

verify:
	bash 04-simulate/verify.sh

clean:
	cd 01-elk && docker compose --env-file ../.env down -v
