# plexOverlord

Docker-based config repo for managing a remote Plex/media stack.

## What This Repo Contains

- `docker/docker-compose.yml`: main compose stack
- `.env.example`: template for runtime env vars
- `.env.local`: local non-committed env values (create this)
- `envs/.env.remote.example`: remote host profile template
- `scripts/`: utility scripts for compose and sync workflows
- `config/`: place for override snippets and config notes
- `backups/`: local snapshots before risky changes

## Quick Start

1. Create your local env file:

	```bash
	cp .env.example .env.local
	```

2. Edit `.env.local` with your paths and remote host details.

3. Validate compose config:

	```bash
	make validate
	```

4. Start services:

	```bash
	make up
	```

## Common Commands

Use `make` targets (or scripts directly):

- `make validate` -> validate docker compose config
- `make up` -> start stack in detached mode
- `make down` -> stop stack
- `make pull` -> pull latest images
- `make ps` -> list running service status
- `make logs` -> tail service logs
- `make sync` -> rsync repo to remote host
- `make sync-env` -> rsync `.env.local` to remote host
- `make deploy-remote` -> pull and recreate the stack on the current host

Examples:

```bash
./scripts/logs.sh radarr
./scripts/up.sh sonarr
```

> Note: Plex itself is **not** a compose service here — it runs natively on the
> host (Tautulli reads its logs read-only). The compose stack manages the
> supporting apps only.

## Remote Sync Workflow

`scripts/sync-config.sh` uses `rsync` and values from `.env.local`:

- `REMOTE_USER`
- `REMOTE_HOST`
- `REMOTE_PORT` (optional, defaults to `22`)
- `REMOTE_PATH`
- `SSH_KEY_PATH` (optional, defaults to `~/.ssh/id_ed25519`)

Then run:

```bash
make sync
```

To push the server env file from your local machine:

```bash
make sync-env
```

To deploy after syncing:

```bash
make deploy-remote
```

## CI and Deployment

This repo includes two GitHub Actions workflows:

- `.github/workflows/validate.yml`
  - runs on pull requests and pushes to `main`
  - validates `docker/docker-compose.yml` against `.env.example`
  - runs `bash -n` on every script in `scripts/`
  - runs `shellcheck` on every script in `scripts/`
- `.github/workflows/deploy-main.yml`
  - runs on pushes to `main`
  - re-validates the repo
  - syncs the repo to the server with `rsync --delete`
  - runs `./scripts/deploy-remote.sh` on the server

Required GitHub repository secrets for deploys:

- `DEPLOY_SSH_KEY`
- `REMOTE_USER`
- `REMOTE_HOST`
- `REMOTE_PORT` (optional if using `22`)
- `REMOTE_PATH`

The deploy workflow intentionally treats this repo as the source of truth on the server. Files removed from the repo will also be removed from the remote target path during sync.
The deploy workflow does not sync `.env.local`; use `make sync-env` locally when you need to update the server's env file.

## Notes

- Keep secrets only in `.env.local`.
- `.env.local` is gitignored by default.
- Secret policy for Copilot, Claude, and Codex is defined in `.ai-policy.json` and mirrored in `CLAUDE.md`, `CODEX.md`, and `.github/copilot-instructions.md`.
- If your docker compose file moves, set `COMPOSE_FILE` when running scripts.
- If your env file changes location, set `ENV_FILE` when running scripts.

Example custom paths:

```bash
COMPOSE_FILE=$PWD/docker/docker-compose.yml ENV_FILE=$PWD/.env.local ./scripts/validate.sh
```
