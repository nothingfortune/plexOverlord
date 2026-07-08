Target architecture

Internet → Cloudflare edge (HTTPS + WAF, hides your IP)
         → Tunnel (cloudflared dials OUT, no open ports)
         → cloudflared container → ombi:3579  (plain HTTP, stays on your LAN)
No inbound forwarding, no double-NAT involvement, valid cert handled by Cloudflare. Plex stays exactly as-is on its 32400 forward.

Runbook (on the Plex box + Cloudflare dashboard)

1. Create the tunnel
Cloudflare dashboard → Zero Trust → Networking → Tunnels → Create a tunnel → Cloudflared → name it home → Save. On the next screen choose Docker — it shows a command containing a long --token eyJ.... Copy that token.

2. Add cloudflared to your Docker stack
Best practice is to run it on the same Docker network as Ombi so it can reach the container by name. Add this service to the compose file that runs Ombi:
  cloudflared:
    image: cloudflare/cloudflared:latest
    container_name: cloudflared
    restart: unless-stopped
    command: tunnel --no-autoupdate run --token eyJ...   # paste your token
    networks:
      - <same-network-as-ombi>                            # match Ombi's network
Then docker compose up -d cloudflared. Back in the dashboard the connector should flip to Healthy.

(If Ombi isn't in a compose file, run docker run -d --name cloudflared --restart unless-stopped --network <ombi-net> cloudflare/cloudflared:latest tunnel --no-autoupdate run --token eyJ...)

3. Route your hostname to Ombi
Tunnel → Routes tab → Add route → Published application:
- Subdomain: ombi · Domain: yourdomain.com
- Service URL: http://ombi:3579 (container name, if cloudflared shares Ombi's network) — or http://10.0.0.231:3579 if not
- Save. Cloudflare auto-creates the DNS record and provisions the SSL cert — nothing to do on your end.

4. Point Ombi at the new URL
In Ombi → Settings → Configuration/Customization, set the Application URL to https://ombi.yourdomain.com. Leave Ombi's own SSL off — Cloudflare terminates TLS; Ombi just speaks HTTP on the LAN. (Ombi's SignalR websockets work fine — Cloudflare proxies them by default.)

5. Test: browse to https://ombi.yourdomain.com from off your network (phone on cellular). Valid padlock, Ombi loads → done. That's your phase-2 SSL, already finished.

🔒 Strongly recommended, since you're the only user

You told me earlier you're the sole user — so Ombi doesn't need to be open to the public at all. Add a Cloudflare Access policy in front of it: Zero Trust → Access → Applications → Add → Self-hosted → ombi.yourdomain.com → policy Allow where Emails = alex@alexpetersendesign.com (email one-time-PIN). Now Ombi is invisible to the internet until you pass a login at Cloudflare's edge — bots and scanners never even reach it. If you ever add friends who request media, you just add their emails to the policy.

My part (after you confirm the tunnel works)

Once https://ombi.yourdomain.com is live and verified, tell me and I'll remove the raw 3579 port-forward on the ASUS — that closes the last cleartext hole and leaves Plex 32400 as your only directly-exposed port. I won't touch it until you've confirmed, so Ombi never goes dark.

Want me to stage that router change now so it's a one-liner when you're ready, or wait until you give the go-ahead after testing?