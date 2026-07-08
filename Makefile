SHELL := /bin/bash

.PHONY: validate up down pull ps logs sync sync-env deploy-remote

validate:
	./scripts/validate.sh

up:
	./scripts/up.sh

down:
	./scripts/down.sh

pull:
	./scripts/pull.sh

ps:
	./scripts/ps.sh

logs:
	./scripts/logs.sh

sync:
	./scripts/sync-config.sh

sync-env:
	./scripts/sync-env.sh

deploy-remote:
	./scripts/deploy-remote.sh
