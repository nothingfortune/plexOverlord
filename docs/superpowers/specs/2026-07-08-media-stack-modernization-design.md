# Media Stack Modernization — Design

Date: 2026-07-08
Repo: plexOverlord
Status: Draft for review

## 1. Goal

Modernize the media stack: retire unmaintained apps, add automation, improve
media quality via direct-play tuning, and get subtitle/language support working
reliably. Plex runs natively on the host (not in compose) and is out of scope.

Driving goals (from the user):
1. Replace dead/aging apps with actively-maintained equivalents.
2. Add automation that reduces manual work.
3. Improve media quality — on **CPU-only** hardware, by optimizing for Plex
   **Direct Play** rather than runtime transcoding.
4. Make **subtitles and multi-language support** work (Bazarr never worked before).
5. Add a few "shiny" extras for fun.

## 2. Current state (relevant)

- Downloader: **nzbget** (usenet only — staying, per user).
- PVR/indexers: prowlarr, radarr, sonarr, bazarr (bazarr present but unconfigured).
- Requests: **ombi** (unmaintained — replacing).
- Dashboard: **heimdall** (static, barely maintained — replacing).
- Monitoring: tautulli. Ingress: cloudflared (Cloudflare Tunnel). DNS: pihole.
  Container mgmt/logs: portainer, dozzle.
- Media paths were just consolidated to a single `/data` root:
  - Radarr/Sonarr mount `$DATADIR:/data`; root folders = `/data/libraries/movies`
    and `/data/libraries/series`.
  - Bazarr mounts `/media/libraries:/data/libraries` — **same paths** the arrs
    report, which is the prerequisite for Bazarr to work.
- Hardware: **CPU only**, no transcode acceleration. User is willing to buy a
  small card later but has had repeated NVIDIA driver failures on Linux.

## 3. Scope

### In scope
- Remove: **ombi**, **heimdall**.
- Add (core): **jellyseerr**, **homepage**, **recyclarr**, **maintainerr**.
- Add (subtitles): **whisper ASR** container + fully configure existing **bazarr**.
- Add (shiny): **kometa**, **ersatztv**, **suggestarr**.
- Off-hours scheduling for all heavy batch jobs.
- Cloudflare Tunnel: repoint the request app hostname from ombi → jellyseerr.
- New env vars in `.env.example` / `.env.local`.

### Out of scope (deferred)
- **Tdarr / bulk transcoding** — pointless/harmful on CPU-only.
- **Transcoding hardware.** Host CPU is an **Intel i7-4790 (Haswell, HD Graphics
  4600)**; `/dev/dri/renderD128` is already exposed and the `plex` user is already
  in `render` (GID 109) + `video`. So **free QuickSync H.264 hardware transcoding
  is available now** — enable Plex Pass + hardware acceleration in Plex. Limits:
  Haswell is **H.264-only** — no HEVC/H.265, 4K, VP9, or AV1 hardware transcode
  (those fall back to CPU software).
  - **Intel Arc A310 ruled out on this board:** Arc requires Resizable BAR, which
    Haswell-era (8/9-series) chipsets lack. Do not pair an Arc card with this host.
  - **HEVC/4K hardware path = platform refresh** (a modern Intel iGPU such as
    12th/13th-gen UHD 770 does HEVC + AV1), not a GPU on the 2014 board. Deferred.
  - ErsatzTV (and any transcoding container) should map `/dev/dri` and
    `group_add: ["109"]` to use the iGPU.
- Changes to Plex itself (native, not containerized).

## 4. New services

All new services join the existing `npm_proxy` bridge and reach other apps by
container name (e.g. `http://radarr:7878`). All use `TZ`, `no-new-privileges`,
and `restart: unless-stopped` via the existing anchors unless noted. Image tags
stay `:latest` per the established convention. **Image names below are best-known
values and must be confirmed during implementation** (some projects have moved to
`ghcr.io`).

| Service | Image | Host port | Config volume | Notes |
|---|---|---|---|---|
| jellyseerr | `fallenbagel/jellyseerr:latest` | 5055 | `$DOCKERDIR/appdata/jellyseerr:/app/config` | Replaces Ombi. TZ only (not a PUID image). |
| homepage | `ghcr.io/gethomepage/homepage:latest` | 3000 | `$DOCKERDIR/appdata/homepage:/app/config` | Replaces Heimdall. Requires `HOMEPAGE_ALLOWED_HOSTS`. Docker socket mount optional/commented. |
| recyclarr | `ghcr.io/recyclarr/recyclarr:latest` | none | `$DOCKERDIR/appdata/recyclarr:/config` | Scheduled cron sync. Reuses `RADARR_API_KEY`/`SONARR_API_KEY`. |
| maintainerr | `ghcr.io/jorenn92/maintainerr:latest` | 6246 | `$DOCKERDIR/appdata/maintainerr:/opt/data` | Runs as `${PUID}:${PGID}`. Plex/Tautulli/Jellyseerr linked in UI. |
| whisper | `onerahmet/openai-whisper-asr-webservice:latest` | 9000 | `$DOCKERDIR/appdata/whisper:/root/.cache` | Bazarr provider. `ASR_MODEL=${WHISPER_MODEL:-base}`, `ASR_ENGINE=openai_whisper`. Idle ≈ 0% CPU. Port 9000 is free (Portainer 9000 was removed). |
| kometa | `kometateam/kometa:latest` | none | `$DOCKERDIR/appdata/kometa:/config` | Scheduled. Needs Plex URL+token, free TMDb key. |
| ersatztv | `jasongdove/ersatztv:latest` | 8409 | `$DOCKERDIR/appdata/ersatztv:/root/.local/share/ersatztv` | Live-TV channels. **May transcode on CPU** — smoothness gated on future transcode card. |
| suggestarr | `ghcr.io/giuseppe99barchetta/suggestarr:latest` | 5000 | `$DOCKERDIR/appdata/suggestarr/config:/app/config` | Auto-requests into Jellyseerr. Free TMDb mode (no LLM/API fee). |

### Port map after changes
Freed: 83 (heimdall), 3579 (ombi). New: 3000, 5000, 5055, 6246, 8409, 9000.
No conflicts with existing (9443, 6789, 9696, 7878, 8989, 8181, 6767, 8081,
53/67/80).

## 5. Removals

- Delete the `ombi` and `heimdall` service blocks from compose.
- **Keep their `appdata/` directories on disk** for rollback; git history retains
  the service blocks, so re-adding is trivial.
- `deploy-remote.sh` already runs `up -d --remove-orphans`, which stops/removes
  the retired containers on next deploy.

## 6. Subtitles & language support

Bazarr already exists; this is configuration plus the Whisper fallback.

1. **Connections**: link Bazarr → Sonarr (`http://sonarr:8989`) and Radarr
   (`http://radarr:7878`) using their API keys. Paths already align
   (`/data/libraries/...`), so no path mapping is needed.
2. **Language profiles**: create profiles for **English** (full + forced) and
   **Spanish**. Assign as default to Movies and Series.
3. **Providers**: enable free providers (OpenSubtitles.com free tier, Podnapisi,
   Gestdown). OpenSubtitles VIP is optional and not required.
4. **Whisper fallback**: add the Whisper provider in Bazarr pointing at
   `http://whisper:9000`. When no subtitle is found, Bazarr calls Whisper to
   **generate subtitles from audio** and can **translate** them. Fully local, no
   fee.
5. **Audio language (acquisition)**: Recyclarr custom formats prefer multi-audio
   / "MULTi" releases where available, so more content ships with multiple audio
   tracks.

## 7. Off-hours batch scheduling

Define an off-hours window (default **02:00–06:00** local, `America/Chicago`) and
run all heavy jobs inside it so daytime playback stays clean:

- **Recyclarr**: cron sync once nightly.
- **Kometa**: nightly collection/overlay run.
- **Bazarr**: disable "search on import"; schedule the "search for missing
  subtitles" task to the off-hours window. This is what gates **Whisper** — it
  only does heavy transcription overnight.
- **Suggestarr**: nightly check interval.

## 8. Media quality (Direct Play)

Recyclarr syncs TRaSH-Guides quality profiles + custom formats into Radarr/Sonarr
so acquisitions favor codecs/containers/audio that Plex clients **direct-play**,
minimizing transcoding on the CPU-only host. A starter `recyclarr.yml` will be
provided (radarr + sonarr instances, direct-play-friendly custom formats,
multi-audio preference). This is the primary "media quality" mechanism given the
hardware.

## 9. Ingress (Cloudflare Tunnel)

Ombi was the externally-reachable request app. Jellyseerr takes that role:
- In **Cloudflare Zero Trust → Networks → Tunnels → (tunnel) → Public Hostname**,
  change the service target from `http://ombi:3579` to `http://jellyseerr:5055`.
- This is a dashboard change, not compose. Homepage, Maintainerr, ErsatzTV, and
  Suggestarr stay LAN-only (no public hostname).

## 10. Environment variables (new)

Add to `.env.example` (documented) and `.env.local` (real values):

```
# Homepage (required by recent versions or it refuses connections)
HOMEPAGE_ALLOWED_HOSTS=localhost:3000,<server-lan-ip>:3000

# Whisper subtitle model (tiny|base|small); base is a safe off-hours default
WHISPER_MODEL=base

# Shared by Kometa / Suggestarr (free key from themoviedb.org)
TMDB_API_KEY=replace-with-tmdb-api-key

# Plex (native host) for Kometa / Maintainerr / ErsatzTV / Suggestarr
PLEX_URL=http://<server-lan-ip>:32400
PLEX_TOKEN=replace-with-plex-token
```

Recyclarr reuses the existing `RADARR_API_KEY` / `SONARR_API_KEY`.

## 11. First-run / config checklist (per app, post-deploy)

- **Jellyseerr**: setup wizard → sign in with Plex → link Radarr/Sonarr → set
  auto-approval rules. (No automatic import of Ombi history — fresh start.)
- **Homepage**: scaffold `settings.yaml` / `services.yaml` / `widgets.yaml` with
  the stack pre-listed; fill service API keys.
- **Recyclarr**: drop in starter `recyclarr.yml`; run `recyclarr sync` once to
  verify, then rely on cron.
- **Maintainerr**: link Plex + Tautulli + Jellyseerr; author cleanup rules.
- **Bazarr**: per section 6.
- **Kometa**: `config.yml` with Plex + TMDb; pick a starter set of collections +
  overlays.
- **ErsatzTV**: create channels from libraries; note transcoding caveat.
- **Suggestarr**: connect Jellyseerr + TMDb; set discovery interval.

## 12. Design decisions (defaults; flag at review if you disagree)

- **Homepage docker socket**: left **commented/optional**. Service widgets use
  each app's API key and don't need the socket; the socket is only for
  container-stat widgets. Keeps the security surface smaller.
- **Removed service blocks**: **deleted** from compose (not commented out) —
  confirmed by reviewer. The compose file is committed **with ombi/heimdall still
  present** *before* their removal, so git history retains a restorable copy;
  commented-out dead config rots.
- **ErsatzTV**: included despite the CPU transcoding caveat, because it's
  low-risk to run and improves once the transcode card lands.

## 13. Safety / rollback

- New services are **additive**; nothing modifies radarr/sonarr/nzbget/bazarr/
  prowlarr/cloudflared/pihole/tautulli.
- Retired apps' `appdata/` retained on disk.
- Validate with `docker compose config` against **both** `.env.example` (CI path)
  and `.env.local` before deploy, matching CI.
- Roll out additively: deploy, confirm each new container is healthy in Portainer/
  Dozzle, then configure one app at a time.

## 14. Reviewer decisions (resolved 2026-07-08)

1. Off-hours window **02:00–06:00 `America/Chicago`** — confirmed.
2. Second subtitle/audio language — **Spanish** (alongside English).
3. **ErsatzTV kept in scope** now (reviewer had no strong preference). It remains
   the one app with the CPU-transcode caveat and is trivial to drop later if
   playback is rough before the transcode card lands.
4. Retired service blocks — **delete** (not comment out).
