# Network Optimization — Stability & Security

- **Date:** 2026-07-08
- **Status:** Draft for review
- **Owner:** Alex (sole admin)
- **Related:** `docs/cloudflared.md`, `docs/superpowers/specs/2026-07-08-media-stack-modernization-design.md`

## 1. Problem statement

The home network "has never really been good." Investigation narrowed the felt symptoms to two, both **primarily on Wi-Fi** (wired is fine, coverage is fine):

1. **Intermittent lag / stalls**
2. **Slower than it should be**

Root-cause diagnosis (from live router inspection):

- **160 MHz + DFS on 5 GHz is the headline offender.** 160 MHz forces the radio onto DFS channels. Radar-detection events were observed blanking the 5 GHz radio for **84–190 seconds** during testing. Each event is a stall and a mass client-drop.
- **Smart Connect band-steering** merges both bands under one SSID and steers devices non-deterministically; some land on slow 2.4 GHz.
- **Auto channel selection** can park the radios on congested channels.
- The gateway path (double-NAT, WAN bufferbloat) is real but **secondary** — wired clients feel fine, so it is not the daily pain and is deferred to an optional phase.

The network is a **1 Gig** Google Fiber plan. The RT-AX82U has gigabit-only ports, so ~940 Mbps is the ceiling — **appropriate for 1 Gig**; hardware is not the bottleneck.

## 2. Goals

- **Stability first:** eliminate the Wi-Fi stalls and band-steering flakiness.
- **Security:** network-wide encrypted DNS + filtering; isolate untrusted IoT; consolidate the hardening already applied.
- **Preserve everything that works:** public Plex, all static reservations, the DMZ passthrough, and Ombi's external access.
- Phased so any phase can be a stopping point that leaves the network strictly better.

## 3. Non-goals

- No new networking hardware (mesh/multi-gig) — coverage and the 1 Gig ceiling don't require it.
- Not solving WAN bufferbloat as a headline item (optional Phase 5).
- Not re-speccing Ombi external access — already in progress via `cloudflared` + `npm_proxy` in the compose stack (see `docs/cloudflared.md`).
- Not bridging the Google Fiber router — it is Google-managed; the DMZ passthrough is the accepted solution.

## 4. Current state (as-built)

**Router:** ASUS RT-AX82U, stock firmware `3.0.0.4.388_25101`, ARMv7, 512 MB RAM.

**Topology:** `Internet → Google Fiber Wi-Fi 6 router (OpenWrt-based, 192.168.1.1, DMZ → 192.168.1.111) → RT-AX82U (WAN 192.168.1.111, LAN 10.0.0.1/24)`. Public IP `136.34.243.165`. DMZ verified passing inbound (live external Plex sessions observed).

**LAN/DHCP:** `10.0.0.1/24`, pool `10.0.0.2–.126`. Six static reservations (must preserve):

| MAC | IP | Name |
|---|---|---|
| E4:5F:01:33:95:97 | 10.0.0.10 | pi-printer |
| DC:A6:32:8C:0F:C0 | 10.0.0.8 | mk3s-right |
| DC:A6:32:57:BA:6F | 10.0.0.6 | mk3s-left |
| EC:6C:9A:1A:86:22 | 10.0.0.24 | LGTV |
| E0:98:06:0E:BD:88 | 10.0.0.226 | wled |
| D0:50:99:8B:6F:D7 | 10.0.0.231 | Plex (wired gigabit) |

**Port forwards (on RT-AX82U, needed even with DMZ):** `32400 → 10.0.0.231:32400` (Plex), `3579 → 10.0.0.231:3579` (Ombi).

**Wi-Fi:** single SSID "untrustednetwork" on both bands; WPA2-PSK/AES; Smart Connect on; 5 GHz 160 MHz + DFS; 2.4 GHz auto.

**Hardening already applied this engagement (keep):** stale port-10000 forward removed; DoS protection on; WPS off; PMF (802.11w) capable on both bands; UPnP/NAT-PMP off.

**Already reverted / not viable on stock:** DNS-over-TLS (firmware would not route dnsmasq→stubby behind the double-NAT); native IPv6 (Google box does no DHCPv6-PD); WPA3 transition (broke all association on stock firmware).

## 5. Design overview

Six phases, ordered by impact-on-felt-pain then security. Each is independently valuable and independently reversible.

```
Phase 0  Flash Asuswrt-Merlin              (enabler)
Phase 1  Wi-Fi RF stability               (fixes the daily pain)   ← core
Phase 2  IoT network isolation            (security + airtime)
Phase 3  AdGuard Home encrypted DNS        (security, in plexOverlord)
Phase 4  Security hardening consolidation  (WPA3 retry, SSH, admin)
Phase 5  (optional) cake SQM bufferbloat   (only if heavy-upload lag surfaces)
```

### Phase 0 — Asuswrt-Merlin firmware (enabler)

Flash Asuswrt-Merlin for the RT-AX82U. Unlocks working DoT (unused here — DNS moves to AdGuard), cake SQM, finer RF control, DNS Director, and `amtm`/scripting.

- **Pre-flight:** export current stock config (`Administration → Restore/Save/Upload Setting`) and record the nvram snapshot (Appendix A) as belt-and-suspenders. Note: ASUS config files are **not** portable stock→Merlin for full restore; treat Appendix A as the source of truth for reconfiguration.
- **Flash:** matching Merlin build for RT-AX82U; do a **factory reset after flashing and reconfigure from Appendix A** (dirty upgrades from stock are a common source of the exact instability we're fixing).
- **Post-flash re-apply:** LAN 10.0.0.1/24, DHCP pool, all six static reservations, both Plex/Ombi forwards, DMZ is upstream (nothing to redo on the ASUS), and the Phase-1 Wi-Fi settings below.
- **Risk:** a firmware flash. Mitigation: 1 Gig line stays up via the Google router during the flash; reconfiguration is scripted from Appendix A; rollback = reflash stock.

### Phase 1 — Wi-Fi RF stability (core fix)

Deterministic radios, no DFS gambling.

- **Split the merged SSID into two explicit bands** (decision: separate SSIDs chosen):
  - 5 GHz SSID (primary for phones/laptops)
  - 2.4 GHz SSID (long-range / legacy)
  - Disable Smart Connect.
- **5 GHz:** channel width **80 MHz** (not 160), **fixed non-DFS channel** (36–48 **or** 149–165, whichever is cleaner on a site scan). Eliminates DFS radar dropouts — the primary stall source.
- **2.4 GHz:** width **20 MHz**, **fixed channel 1/6/11** (cleanest on scan).
- **Security:** WPA2-AES + PMF (already on). WPA3 retry deferred to Phase 4 (Merlin may succeed where stock failed).
- **Roaming/airtime:** enable airtime fairness; leave roaming-assist at a conservative threshold; universal beamforming on.
- **Validation:** 48-hour watch with no DFS channel-change events in the log; 5 GHz throughput steady; devices land on the intended band.

### Phase 2 — IoT network isolation (security + stability)

Move untrusted IoT off the main network onto an isolated segment.

- Create a **dedicated IoT SSID** on 2.4 GHz (Guest Network Pro / VLAN on Merlin) with **"Access Intranet: off"** so IoT cannot reach the main LAN or each other's management surfaces.
- **Members:** wled, mk3s-left, mk3s-right, pi-printer, LGTV. Preserve their reserved IPs (or re-reserve within the IoT segment — see Open Decisions).
- **Rationale:** ESP/printer devices are the least-trusted, least-patched nodes; isolating them contains compromise and keeps their chatter off your primary airtime. The Plex box stays on the main LAN (wired).
- **Validation:** IoT devices reach the internet and their apps; cannot ping/reach 10.0.0.x main hosts; Plex still reaches any device it must control (verify Plex↔device needs first — see Open Decisions).

### Phase 3 — AdGuard Home encrypted DNS + filtering (security)

Deliver the encrypted-DNS goal that stock firmware blocked — at the LAN level, in the existing `plexOverlord` Docker stack.

- **Add `adguardhome`** to `docker/docker-compose.yml` (linuxserver or official image), on the `npm_proxy` network, binding host **:53** (TCP/UDP) plus its admin UI behind `npm_proxy`.
- **Host prep (Ubuntu):** free port 53 by disabling `systemd-resolved`'s stub listener (`DNSStubListener=no`), point `/etc/resolv.conf` at 127.0.0.1. Documented in the phase runbook.
- **Upstreams:** DoT/DoH to Cloudflare (`1.1.1.1`) and/or Quad9 (`9.9.9.9`) — encrypted egress. Enable DNSSEC in AdGuard (validated at AdGuard, not the router — avoids the stock-firmware issue entirely).
- **Filtering:** default blocklists (ads + malware) — complements the router's AiProtection.
- **Point the LAN at it:** router DHCP hands out the Plex box's IP as DNS. On Merlin, enable **DNS Director** to force all clients through AdGuard and block DoH-bypass, so IoT/guest devices can't route around it.
- **Resilience:** because DNS now depends on the Plex box being up, set a **secondary DNS** (router itself or `1.1.1.1`) in DHCP so a container restart doesn't blackhole the whole LAN's DNS. Accept slightly weaker "forced" guarantee for availability.
- **Validation:** `nslookup` from a LAN client resolves; AdGuard query log shows the traffic; a known-ad domain is blocked; encrypted upstream confirmed in AdGuard.

### Phase 4 — Security hardening consolidation

- **WPA3 retry (Merlin):** attempt WPA2/WPA3-transition on the primary SSID with the Phase-1 clean config (80 MHz, fixed channel). If association breaks again, stay WPA2-AES + PMF. Same verify-and-revert method (record connected clients, apply, confirm reconnect, else revert).
- **SSH:** key-only auth (disable password), keep it LAN-only (already not WAN-exposed), non-default port retained.
- **Admin:** HTTPS-only admin UI; confirm WAN admin stays off; strong admin password; auto-logout.
- **Forwards audit:** keep only Plex `32400`; **retire Ombi `3579`** once Ombi is confirmed reachable via the Cloudflare tunnel (coordinated with `docs/cloudflared.md`).
- **Keep as-is:** DoS on, UPnP off, WPS off, PMF on, DMZ.

### Phase 5 — Optional: cake SQM bufferbloat control

Only pursue if, after Phase 1, heavy Plex uploads still cause household lag.

- Enable **cake** SQM on Merlin, shaped just below line rate (e.g. 950/950 down/up, tuned by bufferbloat test).
- **Trade-off:** enabling QoS/SQM **disables hardware NAT acceleration**; the CPU-bound shaping ceiling on this SoC may land well under 940 Mbps. Measure and decide. Given the pain is Wi-Fi-side, this is expected to be unnecessary.

## 6. Preservation requirements (must not break)

- Public Plex at `10.0.0.231:32400` reachable from the internet throughout.
- All six static reservations intact (IP↔MAC).
- DMZ passthrough (upstream, untouched by ASUS work).
- Ombi external access (via tunnel, per its own doc).
- No LAN-wide DNS outage during Phase 3 (secondary DNS guard).

## 7. Rollback

| Phase | Rollback |
|---|---|
| 0 Firmware | Reflash stock; reconfigure from Appendix A |
| 1 RF | Revert channel/width/SSID nvram to Appendix A values; `restart_wireless` |
| 2 IoT VLAN | Delete guest/VLAN; devices rejoin main SSID |
| 3 AdGuard | Point DHCP DNS back to router/`1.1.1.1`; stop container |
| 4 Hardening | Per-setting nvram revert (WPA3→psk2 as already proven) |
| 5 SQM | Disable QoS; hardware accel returns |

## 8. Validation criteria (definition of "good")

- **No DFS channel-change events** in a 48-hour syslog window (Phase 1).
- 5 GHz throughput steady near expected (~500–900 Mbps close range) with no periodic stalls.
- IoT segment cannot reach main-LAN hosts; internet + device apps still work (Phase 2).
- LAN DNS resolves via AdGuard with encrypted upstream and a working secondary fallback (Phase 3).
- Public Plex uninterrupted across all phases.

## 9. Open decisions (resolve during implementation)

1. **IoT ↔ Plex control paths:** does Plex (or any main-LAN service) need to reach the LG TV or a printer directly (DLNA, casting, PrusaLink polling)? If yes, add scoped allow-rules from the IoT isolation, or keep specific devices on the main LAN. **Audit before enforcing isolation.**
2. **Static reservations for isolated IoT:** re-home reservations into the IoT segment's subnet vs. keeping IoT on the main subnet with firewall isolation. Merlin Guest Pro / VLAN capabilities on this model decide which is clean.
3. **DNS upstream choice:** Cloudflare (speed) vs Quad9 (malware-blocking) vs both — pick in AdGuard.
4. **5 GHz band:** low (36–48) vs high (149–165) — decide from an on-site channel scan.

## Appendix A — Current nvram snapshot (reconfiguration source of truth)

To be captured immediately before Phase 0 flash: `nvram show` filtered for `lan_*`, `dhcp_*`, `vts_*`, `wl0_*`, `wl1_*`, `fw_*`, `misc_*`, `sshd_*` plus the reservation and forward lists documented in §4. (Values in §4 reflect the state at spec time.)
