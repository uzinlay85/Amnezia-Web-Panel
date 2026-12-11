# Amnezia Web Panel — Fork Upstream Sync & VPS Update Guide (မြန်မာဘာသာ)

ဤစာရွက်စာတမ်းသည် **Fork Repo (uzinlay85/Amnezia-Web-Panel)** ကို မူရင်း Upstream (`PRVTPRO/Amnezia-Web-Panel`) နှင့် Sync လုပ်နည်းနှင့် **VPS အားလုံး (၃ လုံး)** တွင် Update လုပ်နည်းတို့ကို တစ်စုတစ်စည်းတည်း ရှင်းပြထားပါသည်။

> သင့် setup ကို **အပိုင်း A (PC) → အပိုင်း B (VPS)** အစဉ်အတိုင်း လုပ်ပါ။ Update တစ်ကြိမ်လုပ်တိုင်း Server ၃ လုံးစလုံးမှာ **အပိုင်း B** ကို run ရုံပါ။

---

## ⚡ အနှစ်ချုပ် (TL;DR)

| လုပ်ဆောင်ရာ | ဘယ်မှာ | Command |
|---|---|---|
| Upstream update ယူ (fork sync) | သင့် PC (local repo) | `git fetch upstream` → `git merge upstream/main` → `git push origin main` |
| VPS update (server တိုင်း) | VPS (root) | `curl -sSL https://raw.githubusercontent.com/uzinlay85/Amnezia-Web-Panel/main/scripts/vps_update.sh \| sudo bash` |

---

## အပိုင်း A — သင့် PC မှာ: Fork ကို Upstream နှင့် Sync လုပ်နည်း

> GitHub Web က "Sync fork" ကို သုံးနိုင်သော်လည်း **"Discard commits" ပေါ်လာရင် လုံးဝ မနှိပ်ပါနှင့်** — သင့် custom commits (Data Limit, Myanmar docs, SSL/update scripts) အားလုံး ပျက်သွားမည်။ Command line နည်းက လုံခြုံဆုံးဖြစ်သည်။

### A-1. ကြိုတင်ပြင်ဆင်မှု (တစ်ကြိမ်သာ)

```bash
# Git identity (မသတ်မှတ်ရင် merge commit မရ)
git config --global user.name  "your-name"
git config --global user.email "your-email@example.com"

# Upstream remote ချိတ် (တစ်ကြိမ်သာ)
cd ~/Amnezia-Web-Panel
git remote add upstream https://github.com/PRVTPRO/Amnezia-Web-Panel.git

# ချိတ်မှု စစ်
git remote -v
```
> `error: remote upstream already exists` ဆိုရင် ချိတ်ပြီးသား — ကျော်လိုက်ပါ။

### A-2. Update တိုင်း လုပ်ရမည့် အဆင့်များ

```bash
# ၁။ မူရင်း (upstream) မှ code အသစ် ဆွဲ
git fetch upstream

# ၂။ upstream/main ကို မိမိ main ထဲ ပေါင်းစပ်
git merge upstream/main

# ၃။ (conflict ရှိရင် ဖြေရှိး — အောက်တွင် ကြည့်)

# ၄။ မိမိ GitHub Fork သို့ တင်
git push origin main
```

### A-3. Conflict ဖြေရှင်းနည်း (အရေးကြီး)

Upstream က code ကို အကြီးအကျယ် ပြန်ရေးထားရင် **`app.py`, `managers/*.py`, `templates/server.html`** များတွင် conflict ဖြစ်တတ်သည်။ ယခင်တစ်ကြိမ်က ဤနည်းဖြင့် ဖြေရှိခဲ့သည်:

1. **Upstream version ကို ယူ** (သင့် custom changes ကို ဘေးဖယ်):
   ```bash
   git checkout upstream/main -- app.py managers/awg_manager.py managers/xray_manager.py templates/server.html
   ```
2. သင့် **custom feature (Data Limit (GB) + Expiry Date + auto-disable + badges + edit)** ကို upstream version ပေါ် ပြန်ထည့် (WireGuard manager ရဲ့ implementation ကို reference ယူ)။
3. စစ်ဆေး: `python -m py_compile app.py managers/awg_manager.py managers/xray_manager.py` နှင့် template/JS tests။
4. `git add -A && git commit` (merge message) → `git push origin main`။

> conflict ဖြေရှိး မသေချာရင် `git merge --abort` နဲ့ မူလအခြေအနေ ပြန်ထားနိုင်သည်။ (working tree ကို မထိခိုက်)

### A-4. Sync အောင်မြင်ကြောင်း စစ်

```bash
git log --oneline -3          # merge commit ပေါ်ရမယ်
git status                    # clean ဖြစ်ရမယ် (untracked .commandcode/ ကိစ္စမရှိ)
git push origin main          # origin/main နဲ့ တူရမယ်
```

---

## အပိုင်း B — VPS မှာ Update လုပ်နည်း (Server ၃ လုံးစလုံး)

### B-1. Universal One-Command (အကြံပြုချက် ⭐)

Server တစ်လုံးစီမှာ **ဒီတစ်ကြောင်းတည်း** run ပါ — repo path မည်သည့်နေရာမှာ ရှိရှိ အလုပ်လုပ်သည်:

```bash
curl -sSL https://raw.githubusercontent.com/uzinlay85/Amnezia-Web-Panel/main/scripts/vps_update.sh | sudo bash
```

Script က အလိုအလျောက်:
1. Repo ကို ရှာ (systemd `WorkingDirectory` → `/root/...` → `/home/*/...`)
2. `git pull origin main`
3. `requirements.txt` ပြောင်းရင် `venv/bin/pip install`
4. `0.0.0.0` bind (drop-in) ထည့်
5. `systemctl daemon-reload` + `restart`
6. Service active + listening port ပြ

### B-2. Repo ထဲက Script ဖြင့် (တစ်ကြိမ် pull ပြီးရင်)

```bash
# မိမိ server ရဲ့ repo path သို့ ဝင်ပြီး
sudo bash scripts/vps_update.sh

# Update ရှိ/မရှိ စစ်ရုံ
sudo bash scripts/vps_update.sh --check

# bind မပြောင်းလိုဘူး (nginx reverse proxy သုံးရင်)
sudo bash scripts/vps_update.sh --no-bind-all
```

### B-3. Manual (Script မသုံးလိုရင်)

```bash
cd <repo-path>
git pull origin main
venv/bin/pip install -r requirements.txt
sudo systemctl restart amnezia-panel
```

---

## အပိုင်း C — Server ၃ လုံးအတွက် မှတ်စု

Server တစ်လုံးစီတွင် **repo path၊ panel port၊ access ပုံစံ** မတူနိုင်ပါ။ Script က path ကို အလိုအလျောက် ရှာပေးသော်လည်း အောက်ပါအချက်များကို သိထားပါ:

| အချက် | Server A | Server B | Server C |
|---|---|---|---|
| Repo path | `/root/Amnezia-Web-Panel` (သို့) `/home/<user>/Amnezia-Web-Panel` | `/home/<user>/Amnezia-Web-Panel` | `/home/<user>/Amnezia-Web-Panel` |
| Service နာမည် | `amnezia-panel` | `amnezia-panel` | `amnezia-panel` |
| Panel port | 5000 (Settings → SSL) | 5000 | Settings → SSL မှာ စစ် (မတူနိုင်) |
| Access | `:5000` တိုက်ရိုက် / nginx | `:5000` (HTTPS ဖြစ်နိုင်) | port အလိုက် |

> 📍 **Path မသေချာရင် ရှာပါ:**
> ```bash
> ls -d /root/Amnezia-Web-Panel /home/*/Amnezia-Web-Panel 2>/dev/null
> ```
> 🧭 **Service နာမည် စစ်ရန်:** `systemctl list-units --type=service | grep -i amnezia`
> Service နာမည် မတူရင်: `SERVICE_NAME=<နာမည်> sudo bash scripts/vps_update.sh`

### Update ပြီးနောက် စစ်ဆေးရန် (server တိုင်း)
- [ ] `sudo systemctl status amnezia-panel --no-pager` → **active (running)**
- [ ] `ss` output တွင် `0.0.0.0:<port>` (သို့) nginx reverse proxy
- [ ] Browser မှာ panel ဝင်နိုင်၊ version အသစ် ပြ
- [ ] Connection **⚙️ Edit** တွင် Data Limit (GB) / Expiration Date ပေါ်

---

## 🔧 Troubleshooting

| ပြဿနာ | ဖြေရှင်းနည်း |
|---|---|
| `ERR_CONNECTION_REFUSED` | Panel localhost-only bind ဖြစ်နေသည်။ Script က `0.0.0.0` drop-in ထည့်ပေးသည်။ Firewall စစ်: `sudo ufw allow 5000/tcp` |
| `cd ~/...: No such file` | `~` = လက်ရှိ user home။ Repo က အခြား user home မှာရှိရင် absolute path သုံး၊ ဒါမှမဟုတ် universal one-liner သုံး |
| Service restart ပြီး မတက် | `sudo journalctl -u amnezia-panel -n 80 --no-pager` |
| `ModuleNotFoundError` | `cd <repo> && venv/bin/pip install -r requirements.txt` → restart |
| Version မပြောင်း | `git -C <repo> rev-parse --short HEAD` စစ်၊ `git pull` လုပ်ပြီး restart |
| Listening port က 5000 မဟုတ် | Settings → SSL → Panel Port ကို ကြည့် (server တစ်လုံးစီ မတူနိုင်) |

---

## 🔁 အမြန်ရည်ညွှန်း (မှတ်ထားရန်)

```bash
# ---- PC (fork sync) ----
git fetch upstream && git merge upstream/main && git push origin main

# ---- VPS (server တိုင်း) ----
curl -sSL https://raw.githubusercontent.com/uzinlay85/Amnezia-Web-Panel/main/scripts/vps_update.sh | sudo bash
```

---

*Created for Amnezia & Myanmar Internet Freedom.*
