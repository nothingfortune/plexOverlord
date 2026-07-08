# Ubuntu Media Server Build Guide

This is the cleaned-up build path for recreating this Plex/media server from a fresh Ubuntu Server install. It is based on `docs/sourceInstructions.md`, updated for the current repo layout and current Docker/Plex installation practices as of July 2026.

The stack this repo manages is Docker-based and includes Portainer, Heimdall, NZBGet, Prowlarr, Radarr, Sonarr, Tautulli, Ombi, Bazarr, Cloudflared, Dozzle, and Pi-hole. Plex itself is called out separately because the current working server runs Plex natively on Ubuntu; Docker Plex remains the preferred future direction, but it was not reliable enough to make it the default rebuild path yet.

## 1. Install Ubuntu Server

Use the normal Ubuntu Server image, not the minimal image.

During install:

1. Create the primary admin user.
2. Enable OpenSSH server.
3. Use LVM for the OS disk if you want future resize flexibility.
4. Do not install Docker from Snap during setup.
5. If the installer sees the media drives, leave them unformatted unless you are intentionally rebuilding the media volume.

After first boot:

```bash
sudo apt update
sudo apt full-upgrade -y
sudo reboot
```

Install baseline tools:

```bash
sudo apt install -y \
  acl \
  ca-certificates \
  curl \
  git \
  gnupg \
  lsb-release \
  mc \
  rsync
```

`systemd` is already part of normal Ubuntu Server installs. You should not need the old `sudo apt-get install systemd` step.

## 2. Prepare Storage

The original server expects media under `/media`, with final libraries under `/media/libraries` and active downloads under `/media/downloads`.

Expected layout:

```text
/media
|-- downloads
|   |-- movies
|   |-- tv
|   `-- special
`-- libraries
    |-- movies
    |-- tv
    `-- series
```

Create the directories:

```bash
sudo mkdir -p \
  /media/downloads/movies \
  /media/downloads/tv \
  /media/downloads/special \
  /media/libraries/movies \
  /media/libraries/series
```

Create a shared media group and grant the Docker-running user access:

```bash
sudo groupadd --system media || true
sudo usermod -aG media "$USER"
sudo chown -R "$USER":media /media/downloads /media/libraries
sudo chmod -R 775 /media/downloads /media/libraries
sudo setfacl -R -m g:media:rwx /media/downloads /media/libraries
sudo setfacl -R -d -m g:media:rwx /media/downloads /media/libraries
```

Do not use recursive `chmod 777` on `/media`. It works around permission problems by removing most meaningful permission boundaries.

If you are creating or expanding an LVM-backed media volume, see [Adding Drives to LVM](#adding-drives-to-lvm).

## 3. Install Docker Engine and Compose

Use Docker's apt repository. This installs Docker Engine plus the current Compose plugin, which is invoked as `docker compose`.

Remove conflicting distro packages if present:

```bash
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
  sudo apt remove -y "$pkg" || true
done
```

Add Docker's official repository:

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

Install Docker:

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Allow your admin user to run Docker commands:

```bash
sudo usermod -aG docker "$USER"
newgrp docker
```

Verify:

```bash
docker run --rm hello-world
docker compose version
```

Docker starts on boot by default on Debian/Ubuntu, but this is harmless if you want to be explicit:

```bash
sudo systemctl enable docker.service containerd.service
```

## 4. Clone and Configure This Repo

Choose a stable location on the server:

```bash
sudo mkdir -p /opt/plexOverlord
sudo chown "$USER":"$USER" /opt/plexOverlord
git clone <repo-url> /opt/plexOverlord
cd /opt/plexOverlord
```

Create the local environment file:

```bash
cp .env.example .env.local
```

Edit `.env.local` for this host. Important values:

```dotenv
DOCKERDIR=/home/alex/docker
DATADIR=/media
USER=alex
PUID=1000
PGID=1000
TZ=America/Chicago
SERVER_LOCAL_IP=10.0.0.231
LIBRARY_ROOT=/media/libraries
MOVIES_LIBRARY_PATH=/media/libraries/movies
TV_LIBRARY_PATH=/media/libraries/series
```

Set `PUID` and `PGID` to the user that owns the appdata and media paths:

```bash
id "$USER"
```

Create appdata directories:

```bash
mkdir -p \
  "$HOME/docker/appdata/portainer/data" \
  "$HOME/docker/appdata/heimdall" \
  "$HOME/docker/appdata/nzbget" \
  "$HOME/docker/appdata/prowlarr" \
  "$HOME/docker/appdata/radarr" \
  "$HOME/docker/appdata/sonarr" \
  "$HOME/docker/appdata/tautulli/config" \
  "$HOME/docker/appdata/ombi" \
  "$HOME/docker/appdata/bazarr" \
  "$HOME/docker/appdata/pihole"
```

Create a Cloudflare Tunnel in Cloudflare Zero Trust, copy the Docker token, and add it to `.env.local`:

```dotenv
CLOUDFLARED_TOKEN=eyJ...
PIHOLE_PASSWORD=replace-with-a-strong-password
```

Validate the Compose file:

```bash
make validate
```

Start the stack:

```bash
make pull
make up
make ps
```

Service URLs on the LAN:

| Service | URL |
| --- | --- |
| Portainer | `https://SERVER_LOCAL_IP:9443` |
| Heimdall | `http://SERVER_LOCAL_IP:83` |
| NZBGet | `http://SERVER_LOCAL_IP:6789` |
| Prowlarr | `http://SERVER_LOCAL_IP:9696` |
| Radarr | `http://SERVER_LOCAL_IP:7878` |
| Sonarr | `http://SERVER_LOCAL_IP:8989` |
| Tautulli | `http://SERVER_LOCAL_IP:8181` |
| Ombi | `http://SERVER_LOCAL_IP:3579` |
| Bazarr | `http://SERVER_LOCAL_IP:6767` |
| Cloudflared | No local web UI |
| Dozzle | `http://SERVER_LOCAL_IP:8081` |
| Pi-hole | `http://SERVER_LOCAL_IP/admin` |

## 5. Install Plex

The preferred long-term state is Docker Plex, but the known-good current setup is native Plex on Ubuntu. Use native Plex for a faithful rebuild, then retry Docker Plex later when there is time to isolate the claim, host networking, hardware transcoding, and library path issues.

### Current Path: Install Plex Directly on Ubuntu

Plex changed its Debian repository setup for Plex Media Server `v1.43.0` and newer. For a fresh install:

```bash
sudo apt update
sudo apt install -y curl gnupg2
curl -L https://downloads.plex.tv/plex-keys/PlexSign.v2.key | \
  sudo gpg --yes --dearmor -o /etc/apt/keyrings/plexmediaserver.v2.gpg
echo "deb [signed-by=/etc/apt/keyrings/plexmediaserver.v2.gpg] https://repo.plex.tv/deb/ public main" | \
  sudo tee /etc/apt/sources.list.d/plex.list
sudo apt update
sudo apt install -y plexmediaserver
```

Native Plex stores logs under:

```text
/var/lib/plexmediaserver/Library/Application Support/Plex Media Server/Logs
```

The Compose stack mounts that path into Tautulli as `/logs`.

### Future Retry: Add Plex to Docker Compose

This is the cleanest match for the rest of the repo. LinuxServer's current Plex container example uses host networking, `PUID`, `PGID`, `TZ`, `VERSION=docker`, and an optional `PLEX_CLAIM`.

Add a Plex service to `docker/docker-compose.yml` before bringing the stack up, or keep it in a local override file if you do not want it committed yet:

```yaml
  plex:
    image: lscr.io/linuxserver/plex:latest
    container_name: plex
    network_mode: host
    environment:
      PUID: $PUID
      PGID: $PGID
      TZ: $TZ
      VERSION: docker
      PLEX_CLAIM: ${PLEX_CLAIM:-}
    volumes:
      - $DOCKERDIR/appdata/plexms:/config
      - /media/libraries/series:/series
      - /media/libraries/movies:/movies
      - /dev/shm:/transcode
    restart: unless-stopped
```

For first-time claiming, get a temporary claim token from `https://plex.tv/claim`, add it to `.env.local`, and start Plex:

```dotenv
PLEX_CLAIM=claim-xxxxxxxxxxxxxxxxxxxx
```

```bash
docker compose --env-file .env.local -f docker/docker-compose.yml up -d plex
```

Then open:

```text
http://SERVER_LOCAL_IP:32400/web
```

After the server is claimed, remove `PLEX_CLAIM` from `.env.local`.

## 6. Configure Applications

Configure services from the inside out: downloader, indexers, media managers, Plex, then request/monitoring apps.

### NZBGet

Open `http://SERVER_LOCAL_IP:6789`.

Paths:

| Setting | Value |
| --- | --- |
| `MainDir` | `/data/downloads` |
| Movie category destination | `/data/downloads/movies` |
| TV category destination | `/data/downloads/tv` |
| Special category destination | `/data/downloads/special` |

News servers from the old notes:

| Provider | Host | Port | Connections |
| --- | --- | ---: | ---: |
| UsenetServer | `news.usenetserver.com` | `443` | `20` |
| Frugal Usenet | `news.frugalusenet.com` | `563` | `20` |
| Frugal Bonus | `bonus.frugalusenet.com` | `443` | `20` |

Security/settings:

| Setting | Value |
| --- | --- |
| `ControlIP` | `0.0.0.0` |
| `SecurePort` | `6791` if using NZBGet SSL |
| `AuthorizedIP` | Prefer LAN CIDR or app container network over open access |
| `UMask` | `002` |

The old notes used `UMask=000`; prefer `002` so group write works without making every file world-writable.

### Prowlarr

Open `http://SERVER_LOCAL_IP:9696`.

1. Add indexers such as NZBPlanet and NZBGeek.
2. Add Sonarr and Radarr under apps.
3. Use container hostnames when services share the Docker network:
   - `http://sonarr:8989`
   - `http://radarr:7878`
4. Sync indexers from Prowlarr into Sonarr/Radarr.

### Radarr

Open `http://SERVER_LOCAL_IP:7878`.

Set:

| Area | Value |
| --- | --- |
| Root folder | `/data/movies` |
| Download client | NZBGet at `nzbget:6789` |
| Category | `Movies` or `movies`, matching NZBGet |
| Rename movies | Enabled |
| Media management | Set naming/profile preferences |

The current Compose file mounts `/media/libraries/movies` as `/data/movies`, so use `/data/movies` as the Radarr root folder.

### Sonarr

Open `http://SERVER_LOCAL_IP:8989`.

Set:

| Area | Value |
| --- | --- |
| Root folder | `/data/series` |
| Download client | NZBGet at `nzbget:6789` |
| Category | `TV` or `tv`, matching NZBGet |
| Rename episodes | Enabled |
| Media management | Set naming/profile preferences |

The current Compose file mounts `/media/libraries/series` as `/data/series`, so use `/data/series` as the Sonarr root folder.

### Remote Path Mappings

Avoid remote path mappings if every app sees the same container path for downloads. In this repo, NZBGet writes to `/data/downloads`, and Radarr/Sonarr see `$DATADIR` as `/data`, so they can also see `/data/downloads`.

Use remote path mappings only when the downloader reports a path that Radarr/Sonarr cannot access. If needed:

| Download client path | Radarr/Sonarr local path |
| --- | --- |
| `/data/downloads/movies` | `/data/downloads/movies` |
| `/data/downloads/tv` | `/data/downloads/tv` |

If those are identical, no mapping should be required.

### Plex

Open `http://SERVER_LOCAL_IP:32400/web`.

Add libraries:

| Library | Folder |
| --- | --- |
| Movies | `/media/libraries/movies` |
| TV Shows | `/media/libraries/series` |

In Plex Remote Access, use the externally forwarded port if you keep direct Plex access. The old setup used external TCP `29482` forwarded to internal TCP `32400`.

### Tautulli

Open `http://SERVER_LOCAL_IP:8181`.

Connect it to Plex and verify log access. With native Plex, Tautulli's `/logs` mount points at:

```text
/var/lib/plexmediaserver/Library/Application Support/Plex Media Server/Logs
```

### Ombi

Open `http://SERVER_LOCAL_IP:3579`.

1. Connect Ombi to Plex.
2. Connect Ombi to Radarr and Sonarr.
3. Set the application URL to the public URL only after Cloudflare Tunnel is working.

## 7. Network and Remote Access

Keep direct exposure minimal.

Recommended:

1. Give the Ubuntu server a static LAN IP or DHCP reservation.
2. Keep direct Plex forwarding only if you need remote Plex access.
3. Put Ombi behind Cloudflare Tunnel and Cloudflare Access instead of forwarding port `3579`.
4. Do not expose Portainer, Radarr, Sonarr, NZBGet, Prowlarr, Dozzle, or Pi-hole to the public internet.

### Router Port Forwards

Legacy double-NAT setup from the old notes:

| External device | Forward | Purpose |
| --- | --- | --- |
| Google Fiber box | TCP `29482 -> 32400` to internal router | Plex remote access |
| Internal router | TCP `32400 -> 32400` to Ubuntu server | Plex remote access |
| Google Fiber box | TCP `80 -> 3579` | Legacy Ombi exposure; replace with Cloudflare Tunnel |
| Internal router | TCP `3579 -> 3579` | Legacy Ombi exposure; remove after tunnel works |

For the current target state, leave only the Plex forward if required. Ombi should use Cloudflare Tunnel.

You generally do not need to manually set:

```bash
sudo iptables -P FORWARD ACCEPT
sudo sysctl -w net.ipv4.ip_forward=1
```

Docker manages the forwarding it needs for published ports. Only change host firewall or forwarding behavior when you have a specific routing problem and have validated the impact.

### Cloudflare DNS

If keeping Plex direct:

| Record | Name | Target | Proxy |
| --- | --- | --- | --- |
| `CNAME` | `plex` | router DDNS hostname, such as `nothingfortune.asuscomm.com` | DNS only |

Do not proxy Plex media traffic through Cloudflare. Keep it DNS-only.

For Ombi:

Use Cloudflare Tunnel rather than a public A/CNAME to the home WAN IP. See `docs/cloudflared.md`.

Target architecture:

```text
Internet
-> Cloudflare edge
-> Cloudflare Tunnel
-> cloudflared container
-> ombi:3579
```

Add Cloudflare Access in front of Ombi if you are the only user or have a known user list.

## 8. Optional Services Worth Considering

Do not add all of these at once. The most useful next additions for this server are:

| Service | Why it helps | Priority |
| --- | --- | --- |
| Overseerr | A more Plex-native request UI than Ombi. Worth testing before investing more time in Ombi. | High |
| Recyclarr | Syncs TRaSH Guide quality profiles and custom formats into Radarr/Sonarr. | High |
| Unpackerr | Handles stuck imports from archived downloads. Useful if NZBGet leaves completed items that Sonarr/Radarr cannot import. | Medium |
| Uptime Kuma | Simple internal uptime checks for Plex, Ombi, Radarr, Sonarr, and the tunnel. | Medium |
| Scrutiny | SMART disk monitoring with a web UI. Useful on a multi-drive media box. | Medium |
| DIUN | Notifies when container image updates are available without auto-updating them. Safer than Watchtower for this stack. | Medium |
| Restic or Borg | Real backups for appdata and config, ideally to another machine or cloud bucket. | High |
| Homepage | Cleaner dashboard than Heimdall if you want service status and links in one place. | Low |

Avoid automatic container updaters until backups and rollback are boring. A media stack can break from upstream app migrations, image tag changes, or database upgrades.

## 9. Operations

Common repo commands:

```bash
make validate
make pull
make up
make ps
make logs SERVICE=radarr
make down
```

Direct script examples:

```bash
./scripts/logs.sh sonarr
./scripts/up.sh ombi
```

Update containers:

```bash
make pull
make up
```

Create a quick appdata backup before risky changes:

```bash
mkdir -p backups
tar -czf "backups/appdata-$(date +%Y%m%d-%H%M%S).tgz" -C "$HOME/docker" appdata
```

Check container health:

```bash
docker compose --env-file .env.local -f docker/docker-compose.yml ps
docker compose --env-file .env.local -f docker/docker-compose.yml logs --tail=100 SERVICE_NAME
```

## 10. Adding Drives to LVM

Use this when adding a new disk to the existing media volume group. Replace `/dev/sdX`, `vg0`, and `/dev/mapper/vg0-lv--0` with the real values from your server.

Inspect disks first:

```bash
lsblk -f
sudo fdisk -l
```

Create a GPT partition on the new disk:

```bash
sudo parted /dev/sdX --script mklabel gpt
sudo parted /dev/sdX --script mkpart primary 0% 100%
```

Create and add the physical volume:

```bash
sudo pvcreate /dev/sdX1
sudo vgextend vg0 /dev/sdX1
sudo vgdisplay vg0
```

Extend the logical volume and filesystem:

```bash
sudo lvextend -r -l +100%FREE /dev/mapper/vg0-lv--0
```

The `-r` flag resizes the filesystem along with the logical volume. Verify the result:

```bash
df -h /media
lsblk -f
```

## 11. Final Validation Checklist

- Ubuntu packages updated.
- Docker installed from Docker's apt repo.
- `docker compose version` works.
- Admin user is in the `docker` group.
- `/media/downloads` and `/media/libraries` exist.
- Media permissions are group-writable without `chmod 777`.
- `.env.local` exists and matches this host.
- `make validate` passes.
- Stack starts with `make up`.
- NZBGet, Prowlarr, Radarr, Sonarr, Plex, Tautulli, and Ombi are reachable on the LAN.
- Radarr root folder points at the movie library path visible inside its container.
- Sonarr root folder points at the TV library path visible inside its container.
- Downloader categories match Radarr/Sonarr categories.
- Plex libraries point at final library folders, not download folders.
- Plex remote access works if you keep port forwarding.
- Ombi is behind Cloudflare Tunnel before removing router port `3579`.
- Cloudflare DNS records for home-hosted media services are DNS-only unless using Tunnel.

## Current References

- Docker Engine on Ubuntu: https://docs.docker.com/engine/install/ubuntu/
- Docker post-installation steps: https://docs.docker.com/engine/install/linux-postinstall/
- LinuxServer Plex container: https://docs.linuxserver.io/images/docker-plex/
- Plex Debian repository setup: https://support.plex.tv/articles/235974187-enable-repository-updating-for-supported-linux-server-distributions/
- Servarr Docker guide: https://wiki.servarr.com/docker-guide
- TRaSH Guides for Docker paths and hardlinks: https://trash-guides.info/File-and-Folder-Structure/Hardlinks-and-Instant-Moves/
- Cloudflare Tunnel dashboard setup: https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/get-started/create-remote-tunnel/
