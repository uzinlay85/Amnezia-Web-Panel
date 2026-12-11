# Amnezia Web Panel — လုပ်ဆောင်ချက်များ အပြည့်အစုံ (Fork Features Overview)

> ဤစာရွက်စာတမ်းသည် **Fork Repo (`uzinlay85/Amnezia-Web-Panel`)** ရှိ လုပ်ဆောင်ချက်အားလုံးကို မြန်မာဘာသာဖြင့် စုစည်းဖော်ပြထားပါသည်။ အခြေခံသည် မူရင်း **PRVTPRO/Amnezia-Web-Panel** ဖြစ်ပြီး ဤ fork တွင် ထပ်တိုးချက်များ (အပိုင်း ၁၇) ပါဝင်သည်။

**Amnezia Web Panel** သည် remote Ubuntu server များပေါ်ရှိ VPN protocol/service များကို **web dashboard တစ်ခုတည်းမှ** စီမံနိုင်သော tool ဖြစ်သည်။ FastAPI (Python) + SSH (Paramiko) ဖြင့် တည်ဆောက်ထားသည်။

---

## ၁။ ပံ့ပိုးသော Protocols (VPN)

- **AmneziaWG** — AWG 3.1 / AWG 2.0 / AWG Legacy (S3/S4 junk-packet obfuscation၊ I1–I5 masking၊ HeaderProtection)။ DPI ကျော်လွှားရန်။ Container များစွာ တစ်ပြိုင်နက် တင်နိုင်သည်။
- **Classic WireGuard** — သာမန် WireGuard၊ speed မြင့်၊ device များစွာ ပံ့ပိုး။
- **Xray (VLESS-Reality)** — HTTPS browsing အဖြစ် ဟန်ဆောင်ကာ လုံခြုံသော protocol။ Xray-core v26.x၊ XHTTP transport၊ mux (xmux)၊ uTLS fingerprint၊ **VLESS Encryption + Vision**၊ self-steal၊ core updater၊ `lastSeen` တွက်ချက်။ Panel layout နဲ့ native Amnezia layout နှစ်မျိုးလုံး ဖတ်နိုင်။
- **Telemt (Telegram MTProxy)** — TLS emulation ပါ Telegram proxy၊ quota၊ IP limit၊ live session tracking။
- **Cloudflare WARP** — panel ကနေ WARP connectivity စီမံ၊ Xray egress အဖြစ် သုံးနိုင်၊ profile import၊ runtime status။
- **Dual-stack IPv6** — host နဲ့ container နှစ်ဖက်လုံး IPv6 အဆင်ပြေမှသာ auto ဖွင့်။ `AWG_IPV6=auto|off|on`။
- **IPv4/IPv6 policy** — egress (SNAT) နဲ့ ingress (port binding) ကို server အလိုက် ထိန်း။

## ၂။ ပံ့ပိုးသော Services (Infrastructure)

- **AmneziaDNS** — private docker network (`172.29.172.254`) ပေါ် internal DNS resolver (DNS leak ကာကွယ်)။
- **AdGuard Home** — DNS ad blocker။ Install mode ၂ မျိုး — *Replace AmneziaDNS* (IP ယူ၊ client အားလုံး ချက်ချင်းသုံး) သို့မဟုတ် *Side-by-side*။ Web UI/DoT/DoH ကို ရွေးချယ် expose လုပ်နိုင်။
- **SOCKS5 Proxy** — 3proxy-based single-account SOCKS5။ Password 16-char auto-generate၊ port/credential ကို panel ကနေ ပြင်နိုင်။
- **Proxy accounts (3proxy)** — SOCKS5/HTTP listener များစွာ၊ account အလိုက် log/metrics။
- **NGINX + Let's Encrypt** — reverse proxy + HTTPS cert automation။
- **HAProxy** — load balancer app (marketplace)။
- **Exit Node (`amnezia-exit`)** — egress server (အောက်တွင် အသေးစိတ်)။

## ၃။ Server (VPS) စီမံခန့်ခွဲမှု

- Server **Add / Edit / Delete / Reorder** (drag-and-drop၊ `server_id` auto-remap)။
- တစ်ခုစီတွင် stable **`uid`** (reorder/delete ခံနိုင်)။
- **Live ping** indicator (SSH port TCP probe၊ parallel)။
- **Public address per instance** (🌐) — config/link များ ချိတ်ရမည့် address/port ကို instance အလိုက် သတ်မှတ်။
- **Clear server** — Amnezia containers/images/`/opt/amnezia` အားလုံး ရှင်းလင်းရန် one-click script။
- **Reboot** server (UI ကနေ)။
- Protocol/service status ကို **parallel polling** (UI freeze မဖြစ်၊ async)။
- **Host stats** (CPU/RAM/Disk/Network/Uptime)، **host load**၊ **host tuning** (BBR)။
- **Used ports** စစ်ဆေးခြင်း၊ port validation။
- **Public port forwarding (DNAT)** — container port ကို အပြင်သို့ ဖွင့်ရန် iptables rule ကို idempotent ပြုလုပ် + reboot ခံနိုင်အောင် ပြန်တင်။
- **ICMP echo unblock**။

## ၄။ SSH လုံခြုံရေး

- **SSH Trust / host-key pinning** — host key ကို ပထမဆုံး (trust-on-first-use) pin၊ ပြောင်းသွားရင် သတိပေး + confirm လိုအပ်။ Onboarding flow။
- SSH password/private key များကို **AES-256-GCM** ဖြင့် `data.json` ထဲ encrypt (`CREDENTIAL_KEY_FILE` လိုအပ်)။
- **SSH jump host** — managed host များကို jump server ကနေ ဖောက်နိုင်။
- Pooled/reconnect SSH transport (channel reuse၊ circuit breaker)။

## ၅။ Connections / Peers (Client)

- Per-protocol client/peer **CRUD**၊ enable/disable၊ config ထုတ်ယူ။
- Config ပုံစံ — `.conf` ဖိုင်၊ **`vpn://` key**၊ **QR chunks** (Amnezia client)၊ **`vless://` / `tg://`** link။
- **Rename** (clientTable ထဲ name)၊ **sorting** (name/created/handshake/traffic)။
- **Per-peer speed limit** (tc/bwlimits) + speed badge။
- **⚠️ Data Limit (GB) + Expiration Date (FORK feature)** — connection တစ်ခုချင်းစီအတွက် data limit နဲ့ သက်တမ်းး သတ်မှတ်နိုင်။ ကျော်လွန်ရင် **auto-disable** (quota exceeded / expired)။ Connection card မှာ 📊 used/limit + 📅 expiry badge ပြ။ **⚙️ Edit** modal မှာ ပြင်နိုင် (+7/+30/+90/+1yr shortcut)။ AWG/WireGuard/Xray/Telemt အားလုံး ပံ့ပိုး။
- **Connection flood warning** (P2P/torrent detection) + clear။
- **Instance copy** — protocol instance တစ်ခုကို အခြား server သို့ ကူးယူ (maintenance/migration)။

## ၆။ Users & Roles

- Role အမျိုးအစား — **Admin / Support (read-only လို့ သတ်မှတ်နိုင်) / User / None**။
- **Traffic quota (GB)**၊ **expiration date**၊ **status monitoring**၊ one-click enable/disable။
- **Per-user max connections** (self-service limit)။
- User ကို connection များ ချိတ်/ဖြုတ်၊ traffic reset။
- **Remnawave sync** — external panel မှ user များ import/sync။

## ၇။ Self-Service & Sharing

- **Self-Service** — regular user ကိုယ်တိုင် connection/key ဖန်တီး/ဖျက်၊ config ယူ (allowed protocol များ၊ rate limit၊ global + per-user limit)။
- **Public Sharing** — password-protected link (`/share/<token>`) ဖြင့် panel login မလိုဘဲ config ဒေါင်းလုဒ်။ Auth revision ဖြင့် ဟောင်း cookie ပယ်။

## ၈။ Email Delivery (SMTP)

- User တစ်ဦးချင်း (သို့) အားလုံးထံ config/link ပို့။
- AWG/WireGuard → `.conf` attachment + `vpn://` key၊ Xray/Telemt → link။
- SMTP (host/port/none-STARTTLS-SSL/credentials/sender/Reply-To/timeout) + test mail။
- Mass send ကို background တွင် single SMTP session ဖြင့်၊ per-user progress (sent/skipped/failed)။

## ၉။ Telegram Bot

- Connection/quota အကြောင်း notify၊ command ဖြင့် စီမံ။
- Admin workflow (server/protocol/user/connection ကို Telegram ကနေ စီမံ)။
- Start/Stop state persist၊ init fail ရင် retry (5→60s)၊ API toggle (`/api/settings/telegram/toggle`)။
- Panel language အားလုံးအတွက် localized၊ Telegram WebApp auth။

## ၁၀။ Marketplace Apps / Plugins

- **Cloudflare WARP** — instance အလိုက် egress/import/runtime။
- **RKN Extra Block** — Russia block contour (ipset/iptables၊ scan log၊ boot restore၊ repair)။
- **SmartRoute (for Russia)** — destination-country အလိုက် split egress။ RU prefix list ကို systemd timer ဖြင့် update၊ exit-linked instance ပေါ်တွင် သုံး၊ DNS-via-exit။
- **TorrentGuard** — torrent/P2P traffic ဖော်ထုတ်၊ limit၊ warning badge။
- **CheBurCheck** — Russia အတွင်း server/domain များ block ဖြစ်/မဖြစ် စစ်ဆေး (batch + cache + progress)။
- **Worker** — read-only Docker inventory service (Compose/containers/images/networks/volumes/events/engine info)၊ SSH ဖြင့် auto-install၊ HTTPS + token။
- **Instance Copy** — protocol instance ကို server အခြားသို့ ကူး။

## ၁၁။ Exit Node (entry ≠ egress) & Failover

- **Exit Node** service (`55520/udp`၊ private transit subnet) ကို သီးခြား server မှာ တင်၊ entry AWG instance ကို link။
- Entry က clients ကို exit ဆီ SNAT၊ `exit0` interface ဖြင့် ပို့၊ **kill-switch** (exit သေ = leak မဖြစ်ဘဲ block)။
- Link က container restart/reorder/reinstall ခံနိုင်၊ exit Peers page တွင် handshake/transfer။
- **Default exit node** — အသစ်တင်သမျှ AWG instance ကို auto-link။
- **Automatic failover** — backup exit list၊ timer ဖြင့် handshake age + curl probe စစ်၊ N failure ဆို နောက် healthy exit ကို ပြောင်း (client peer မထိ)၊ primary ပြန်ကောင်းရင် failback။ မအောင်မြင်ရင် `exit0.conf` ပြန် restore။
- DNS ကို entry (default) သို့မဟုတ် exit ကနေ ပို့နိုင်။

## ၁၂။ Networking (client-side)

- **Networks outside the VPN (split tunneling)** — `/settings` မှာ IPv4 network list ထည့်၊ client config အားလုံးတွင် `AllowedIPs = 0.0.0.0/0` မှ ဖယ်။ File (CIDR/range/AmneziaVPN site list/ipset/JSON) load၊ "Load Russian networks" (RIPEstat/ipdeny)၊ "Shorten the list"။
- **Split tunnel** manager (WireGuard/AWG)။
- **Public endpoint** per instance (🌐)။
- **Port forwarding / DNAT**၊ used-ports၊ port validation။

## ၁၃။ Settings (Panel တစ်ခုလုံး)

- **Appearance** (title/logo/subtitle)၊ **Captcha**၊ **Telegram Bot**၊ **Email (SMTP)**၊ **Networks outside VPN**၊ **Tunnels** (Cloudflare Quick Tunnel / ngrok)၊ **SSH via jump host**။
- **SSL / HTTPS** — cert/key path သို့ PEM text၊ panel port၊ **Enable 0.0.0.0** (bind)။
- **DuckDNS** — free domain + auto-renew Let's Encrypt cert။
- **Import Users (Remnawave)**၊ **Simple Backup** (JSON export/restore)၊ **API Tokens**၊ **Exit nodes** (default)၊ **Self-Service**၊ **Subscriptions** (Xray/AmneziaWG)၊ **About & Updates**၊ **Panel access** (IP allowlist / domain-only)၊ **S3 storage**။

## ၁၄။ API & Integrations

- **Swagger UI** `/docs`, **ReDoc** `/redoc` (auth admin-only)။
- Route groups — System Templates, Authentication, Servers, Protocols, Connections, Users, Self-service, Sharing, Settings, Email, API Tokens, …။
- **API Tokens** — Bearer token (`awp_...`၊ SHA-256 hash သာ သိမ်း၊ တစ်ကြိမ်သာ ပြ၊ role inherit၊ revoke)။ Session cookie သို့ Bearer နှစ်မျိုးလုံး admin endpoint အားလုံးတွင် ရ။

## ၁၅။ Data / Storage / Backup / Recovery

- **State**: `data.json` (JSON) + `asyncio.Lock`။ **`PANEL_STORAGE=s3`** ဆိုရင် S3-compatible bucket သို့ AES-256-GCM encrypted snapshot mirror။
- **Panel backup** — bounded zip archive (data.json + SSH trust + journal)၊ admin-only၊ CSRF။ Restore (online compatible restore)။
- **Protocol backup/migrate** — container config ကို backup/upload/restore။
- **Peer recovery / orphan recovery** — accounting ownership၊ absent peer archive၊ operation journal၊ `operation_id` retry။
- **Disaster recovery** — `scripts/panel_recovery.py` (offline)။
- Traffic accounting safeguards (finalization၊ ownership guard၊ mutation locks)။

## ၁၆။ UI / Platform / Security

- **i18n** — English, Russian, French, Chinese, Persian (RTL ပါ)။
- **PWA** — mobile/desktop install၊ service worker (`/static/*` သာ cache)၊ sticky header/bottom tab။
- **UI** — Glassmorphism၊ Dark/Light mode၊ responsive။
- **Update checker** — Settings မှာ version + GitHub release စစ်။
- **Security** — PBKDF2 password၊ CSRF (backup)၊ noindex၊ docs auth၊ captcha၊ credential encryption၊ host-key trust၊ panel access control၊ bind host (localhost default)။
- **Auto-update** — `scripts/auto_update.sh` (12h cron)။

---

## ၁၇။ Fork တွင် ထပ်တိုးထားသော ချက်များ (vs Upstream)

- **Per-connection Data Limit (GB) + Expiration Date** — AWG/WireGuard/Xray/Telemt connection တစ်ခုချင်းစီအတွက် limit/expiry၊ auto-disable၊ badges၊ edit modal။ (manager + app.py + server.html)
- **မြန်မာဘာသာ လမ်းညွှန်များ** — `docs_my/` တွင် guide 01–11 (setup, client, settings, monitoring, Cloudflare, update, fork sync, features)။
- **One-shot update script** — `scripts/vps_update.sh` (self-locate repo → pull → pip → 0.0.0.0 bind → restart)။
- **12-hour auto-update cron** — `scripts/auto_update.sh`။
- **Universal SSL setup** — `scripts/setup_ssl.sh` (DuckDNS/any domain → Let's Encrypt)။
- **Data Limit/Expiry + docs/tooling** ကို upstream update နဲ့တွဲဖက် sync လုပ်ရန် `docs_my/10` guide။

---

## ၁၈။ နည်းပညာ (Tech Stack)

- **Backend**: FastAPI + `asyncio` (concurrent SSH/probe)
- **SSH**: Paramiko (pooled transport, reconnect, sudo)
- **Storage**: `data.json` (JSON) + `asyncio.Lock`; optional S3 mirror (botocore, AES-256-GCM)
- **Frontend**: Jinja2 + vanilla JS + custom CSS (Glassmorphism)
- **Docker**: protocol တစ်ခုစီအတွက် container

## ၁၉။ အဓိက ဖိုင်/module များ

| ဖိုင် | တာဝန် |
|---|---|
| `app.py` | FastAPI entry + route အားလုံး + background tasks |
| `managers/` | protocol တစ်ခုစီအတွက် SSH manager (awg, wireguard, xray, telemt, dns, adguard, socks5, nginx, haproxy, exit, instance_copy, split_tunnel, torrent_guard, worker, …) |
| `connection_service.py` | self-service connection ဖန်တီး/ဖျက် |
| `exit_link_service.py` / `exit_failover.py` | entry↔exit link + failover |
| `smartroute_service.py` | destination-based split egress |
| `warp_service.py` / `warp_runtime.py` | Cloudflare WARP |
| `cheburcheck.py` | Russia block check |
| `torrent_plugin_service.py` / `managers/torrent_guard.py` | torrent protection |
| `panel_storage.py` | optional S3 state mirror |
| `panel_front.py` | public front layer (access control) |
| `mail_service.py` | SMTP delivery |
| `telegram_bot.py` | Telegram bot |
| `peer_create.py` / `peer_finalization.py` / `peer_recovery.py` / `peer_accounting.py` / `peer_lifecycle_lock.py` | peer accounting + recovery |
| `panel_backup.py` | complete panel backup archive |
| `credential_store.py` | AES-256-GCM credential encryption |
| `ipv6_operations.py` / `public_port_forward.py` | IPv6 + DNAT |
| `worker/` | read-only Docker inventory service |
| `tests/` | unit + browser (Playwright) tests |
| `docs_my/` | မြန်မာ guide အားလုံး |

---

## 📚 ဆက်စပ် စာရွက်စာတမ်းများ

- `docs_my/02_SETUP_AND_TROUBLESHOOTING_GUIDE.md` — တပ်ဆင်ခြင်း၊ service၊ SSL၊ fork sync
- `docs_my/03_CLIENT_CONNECTION_GUIDE.md` — client app ချိတ်ဆက်နည်း
- `docs_my/04_SETTINGS_AND_USER_MANAGEMENT_GUIDE.md` — Settings + user roles + self-service
- `docs_my/09_UPDATE_AND_MAINTENANCE_GUIDE.md` — update + bind fix
- `docs_my/10_FORK_UPSTREAM_SYNC_AND_VPS_UPDATE.md` — fork upstream sync + multi-server update
- `docs/S3_STORAGE.md`, `docs/INSTANCE_COPY.md`, `docs/rkn-extra-block.md` စသည်။

---

*Created for Amnezia & Myanmar Internet Freedom.*
