# Homelab chat handoff (Sept–Dec 2026)

Everything from the planning chat that isn't already in `HOMELAB-PLAN.md` (read that first; §13–14 hold the latest decisions).
Repo: `mrab1168/Plex-Personal-Server`, branch `claude/eager-darwin-pbaxv8`.

## Files in this repo
| File | What |
|---|---|
| `HOMELAB-PLAN.md` | Full plan. §13 decisions, §14 drive assignments + never-lose-data rules |
| `host/inventory.sh` | Read-only spec report for the Unraid box |
| `SESSION-HANDOFF.md` | This file |

## Hardware
| Machine | Specs | Role |
|---|---|---|
| Server (old PC) | Gigabyte B85M-DS3H, i5-4690, 16 GB DDR3 (2 free slots), GTX 750 Ti (remove), 1 GbE, 6 SATA, Unraid 6.12.10 **trial**, BIOS clock wrong (replace CR2032) | Unraid server, 24/7, ≤75 W avg |
| Desktop | i7-6700K, Gigabyte Z170M-D3H, 32 GB DDR4 (G.Skill F4-3200C16, running 2133: turn on XMP; 2 free slots), Intel 660p 1 TB NVMe (41 GB free), GTX 1050 2 GB, 750 W PSU, Windows 10 (out of support) | Gaming + AI, bare metal |
| Server IP | 192.168.50.180 (SSH must be enabled: Settings → Management Access) | |
| Internet | 101 Mbps upload | Enough for 2 households at 1080p; remote cap ~20 Mbps |

## Shopping list (≈$500 now, $100/month)
1. Unraid license (Unleashed, ~$110), before the trial ends
2. Used RTX 3060 12 GB (~$200–250) for the desktop (AI + 1440p)
3. USB IDE/SATA adapter (~$20–25) to check the old IDE drives
4. CR2032 battery
5. Next: 2nd 14 TB+ CMR drive (becomes parity), then 2×16 GB DDR4 (same kit), later a new CPU platform
- Kingston 480 GB SSD you already own = server cache (no SSD purchase)

## Gaming check (Steam + RescueTime)
Top: Rocket League 1008 h, Cities: Skylines 544, Pirates! 426, OOTP 271, GTA V 249, Borderlands, FM2019, CoD MW2, BioShock, Flight Sim, OSRS/RuneLite (most 2025 hours), D2R.
VM-safe except GTA Online (BattlEye), possibly Rocket League (EAC). Desktop stays bare metal anyway.
Heaviest: Flight Simulator and modded Cities (CPU-limited by the 6700K).
RescueTime API: `https://www.rescuetime.com/anapi/data?key=KEY&format=csv&perspective=interval&resolution_time=day&restrict_kind=activity&restrict_begin=YYYY-MM-DD&restrict_end=YYYY-MM-DD` (RescueTime Claude integration now works too).

## Cloud pricing researched (Nov 2026)
| Service | Price | Note |
|---|---|---|
| Backblaze B2 | $6.95/TB/mo | Free egress up to 3× stored |
| Google One | 10 TB $49/mo, 20 TB $99/mo | |
| Hetzner Storage Box | BX41 20 TB €40.60/mo excl. VAT | Cheapest bulk, SFTP |
| Glacier Deep Archive | ~$1/TB/mo | Slow, costly restores |
| Wasabi | ~$7–8/TB/mo | 90-day minimum |
| Amazon Drive | Shut down 12/2023 | |
| Plex Pass | $6.99/mo, $69.99/yr, 5-yr $249.99, lifetime $749.99 | Remote Watch Pass $29.99/yr per viewer |
Plan: start family on Jellyfin (Sony Google TV app), Plex as fallback.

## rclone state (Dec 12, 2026)
| Remote | Config | Status |
|---|---|---|
| `BackBlaze` (b2) + `BackBlaze_Crypt` → `BackBlaze:Final-for-HDDs` | `C:\Personal\Code Claude\Rclone\rclone-recovered.conf` | ✅ Works. Old drives' data (C_Drive_Backup, HD103SJ, ST2000DL003, ST3000DM001 partitions). **Never delete** |
| `Google` + `Google_Crypt` → `Google:/Archive/Encrypted` | `C:\Users\Matt\.rclone.conf` | ⚠ Token expired: `rclone config reconnect Google: --config C:\Users\Matt\.rclone.conf` |
| `backblaze_reg` (b2) | live | ❌ Key revoked (401). Keep as record |
| `Backblaze_REMOTE` (crypt) | live | ❌ Points at itself. **Keep: its passwords may unlock `CryptData` / `Exos-Backup`** |
| `ACD`, `Amaozi` | live | Dead service (keep archived) |
| `SAMSUNG_*_rclone_conf.txt`, `Local_rclone_conf.txt` | old rclone | Fragments/empty; archive |
- B2 buckets: `CryptData`, `Exos-Backup` (sizes + encryption unknown), `Final-for-HDDs` 5.27 TB (~$37/mo).
- rclone: use 1.75.1; move to `C:\Tools\rclone\`.
- SSH keys `rclonekey`/`Mattrclonekey.ppk` copied in Downloads/Desktop/Personal/efu: keep one in `C:\Users\Matt\.ssh\` + password manager.

## Open items, in order
1. **Save crypt passwords + configs** to Bitwarden **and paper**; test a decrypt from the saved copy (biggest single risk)
2. B2 web console: bucket sizes, monthly cost, lifecycle ("keep all versions"?), turn on 2FA, whether `CryptData`/`Exos-Backup` names look encrypted. Don't delete anything
3. Reconnect Google; `rclone size Google_Crypt:`
4. If those two buckets are encrypted: run the temp-config password test (tries both password sets; deletes itself)
5. Build one master `rclone.conf` (legacy remotes kept), `rclone config encryption set`, archive old copies to `C:\Personal\Homelab\rclone-archive\`
6. Tonight/tomorrow checklist (flash backup, label drives, B2 gate check, spot restore, array setup with only Exos + Kingston connected)
7. Consolidate offsite backups: recommended **irreplaceable only (~6 TB) to one encrypted target** (Hetzner 10 TB ~$25/mo or stay on B2 ~$42). Copy → `rclone check` → spot-restore → wait 30 days → delete old
8. Copy `Final-for-HDDs` to the server (`/mnt/user/archive/old-drives`) so there's a local copy too
9. Check IDE drives for 2001–2006 files with the USB adapter
10. Then: media stack, Jellyfin/Plex for family, Sunshine/Moonlight, Ollama + Open WebUI, Immich, Paperless-ngx, n8n, JupyterLab
