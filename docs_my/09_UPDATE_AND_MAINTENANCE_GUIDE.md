# Amnezia Web Panel — Update & Maintenance Guide (မြန်မာဘာသာ)

ဤ Guide သည် Panel ကို **နောက်ထပ် version အသစ်များသို့ update လုပ်ခြင်း**၊ **service ကို ထိန်းသိမ်းခြင်း** နှင့် update ပြီးနောက် ဖြစ်တတ်သော **`ERR_CONNECTION_REFUSED`** ပြဿနာ ဖြေရှင်းနည်းများကို စုစည်းထားပါသည်။

> ⚡ **အမြန်ဆုံး နည်းလမ်း:** VPS ပေါ်တွင် command တစ်ကြောင်းတည်း —
> ```bash
> cd ~/Amnezia-Web-Panel && sudo bash scripts/vps_update.sh
> ```

---

## 📑 မာတိကာ
1. [One-Click Update Script (အကြံပြုချက်)](#၁-one-click-update-script-အကြံပြုချက်)
2. [Manual ကိုယ်တိုင် Update လုပ်နည်း](#၂-manual-ကိုယ်တိုင်-update-လုပ်နည်း)
3. [ERR_CONNECTION_REFUSED — 0.0.0.0 Bind ပြဿနာ](#၃-err_connection_refused--0000-bind-ပြဿနာ)
4. [၁၂ နာရီတစ်ခါ Auto-Update Cron](#၄-၁၂-နာရီတစ်ခါ-auto-update-cron)
5. [Update ပြီးနောက် စစ်ဆေးရန် Checklist](#၅-update-ပြီးနောက်-စစ်ဆေးရန်-checklist)
6. [Troubleshooting](#၆-troubleshooting)
7. [အခြား Server များအတွက် ပြင်ဆင်ခြင်း](#၇-အခြား-server-များအတွက်-ပြင်ဆင်ခြင်း)

---

## ၁။ One-Click Update Script (အကြံပြုချက်)

Repo ထဲက `scripts/vps_update.sh` သည် အောက်ပါအလုပ်များကို အစဉ်လိုက် အလိုအလျောက် လုပ်ပေးပါသည်:

1. `git fetch` + `git pull --ff-only origin main`
2. `requirements.txt` ပြောင်းထားရင် `venv/bin/pip install -r requirements.txt`
3. Panel ကို `0.0.0.0` မှာ နားထောင်စေရန် systemd drop-in ထည့် (update တိုင်း ပြန်မပျက်အောင်)
4. `systemctl daemon-reload` + `systemctl restart amnezia-panel`
5. Service active ဖြစ်/မဖြစ် နဲ့ listening port ကို ပြပေး

### အသုံးပြုနည်း
```bash
cd ~/Amnezia-Web-Panel

# ပုံမှန် update (0.0.0.0 bind ပါ ထိန်းပေး)
sudo bash scripts/vps_update.sh

# Update ရှိ/မရှိ စစ်ရုံသာ (တကယ် မလုပ်)
sudo bash scripts/vps_update.sh --check

# Update လုပ်ပေမယ့် bind မပြောင်းလိုဘူး (nginx reverse proxy သုံးရင်)
sudo bash scripts/vps_update.sh --no-bind-all
```

> 🌐 **Path မတူလည်း အလုပ်လုပ်တဲ့ တစ်ကြောင်းတည်း (အကြံပြုချက်):**
> Repo က `/root/...` ဒါမှမဟုတ် `/home/<user>/...` မည်သည့်နေရာမှာ ရှိရှိ script က **systemd `WorkingDirectory` ကနေ repo ကို အလိုအလျောက် ရှာပါတယ်**။ ဒါကြောင့် server တစ်လုံးစီမှာ `cd` မလုပ်ဘဲ ဒီတစ်ကြောင်းတည်း run ရုံပါ:
> ```bash
> curl -sSL https://raw.githubusercontent.com/uzinlay85/Amnezia-Web-Panel/main/scripts/vps_update.sh | sudo bash
> ```
> (နောက်ပိုင်း `git pull` မလိုဘဲ script က fetch/pull ကို ကိုယ်တိုင်လုပ်ပေးပါတယ်)

> 📍 **Server တစ်လုံးစီနဲ့ repo path မတူနိုင်တယ်:** ဥပမာ racknerd က `/root/Amnezia-Web-Panel`၊ servarica က `/home/zinko/Amnezia-Web-Panel`။ Repo နေရာ မသေချာရင် ရှာပါ:
> ```bash
> ls -d /root/Amnezia-Web-Panel /home/*/Amnezia-Web-Panel 2>/dev/null
> ```

---

## ၂။ Manual ကိုယ်တိုင် Update လုပ်နည်း

Script မသုံးလိုပါက အောက်ပါအစဉ်အတိုင်း လုပ်ပါ:

```bash
cd ~/Amnezia-Web-Panel

# ၁။ Code အသစ် ဆွဲယူ
git pull origin main

# ၂။ Dependency အသစ် ရှိရင် install (requirements.txt ပြောင်းထားရင် လိုတယ်)
venv/bin/pip install -r requirements.txt

# ၃။ Service restart
sudo systemctl restart amnezia-panel

# ၄။ စစ်ဆေး
sudo systemctl status amnezia-panel --no-pager
```

> `git pull` က dependency ကို **အလိုအလျောက် မသွင်းပေး**ပါ။ ဒါကြောင့် `pip install` ကို လက်ဖြင့် run ရပါတယ်။ (Script သုံးရင် ဒါက အလိုအလျောက် ပါပြီးသား)

---

## ၃။ ERR_CONNECTION_REFUSED — 0.0.0.0 Bind ပြဿနာ

### လက္ခဏာ
Browser တွင် —
```
This site can't be reached
rnawgpannel.example.com refused to connect.
ERR_CONNECTION_REFUSED
```

### အကြောင်းရင်း
v1.8.9 နောက်ပိုင်း Upstream က **security default အဖြစ် panel ကို `127.0.0.1` (localhost) မှာပဲ bind** လုပ်ပါသည်။ ဒါကြောင့် ပြင်ပက `domain:5000` နဲ့ တိုက်ရိုက်ဝင်လို့ မရတော့ပါ။

`app.py` ထဲက logic:
```python
return '0.0.0.0' if ssl_conf.get('bind_all_interfaces') is True else '127.0.0.1'
```

### ဖြေရှင်းနည်း (၂) မျိုး

#### နည်းလမ်း (A) — Settings UI ကနေ (အလွယ်ဆုံး)
Panel ကို ဝင်နိုင်ချိန်မှာ **Settings → SSL / HTTPS Settings** သွားပြီး
☑ **Enable 0.0.0.0** ကို အမှန်ခြစ်ကာ **Save** လုပ်ပါ။ `data.json` ထဲ သိမ်းသွားပြီး နောက် update တွေမှာလည်း ဆက်ရှိနေပါမယ်။

#### နည်းလမ်း (B) — systemd drop-in (panel ကို မဝင်နိုင်ချိန်မှာ)
```bash
sudo mkdir -p /etc/systemd/system/amnezia-panel.service.d
sudo tee /etc/systemd/system/amnezia-panel.service.d/bind.conf >/dev/null <<'EOF'
[Service]
Environment=PANEL_BIND_ALL_INTERFACES=1
EOF
sudo systemctl daemon-reload
sudo systemctl restart amnezia-panel
```
ဒီ drop-in က repo update/restart တွေမှာ မပျက်ဘဲ ဆက်ရှိနေပါတယ်။ (Update script ကလည်း ဒါကို အလိုအလျောက် ထည့်ပေးပါတယ်)

#### စစ်ဆေးရန်
```bash
sudo ss -tlnp | grep 5000
# ကောင်းသော အခြေအနေ:  0.0.0.0:5000   (သို့)  *:5000
# မကောင်းသေး:          127.0.0.1:5000
```

#### Firewall စစ်
```bash
sudo ufw status
sudo ufw allow 5000/tcp   # မဖွင့်ထားရင် (panel port က 5000 ဖြစ်ရင်)
```

> 🔒 **လုံခြုံရေး:** `0.0.0.0` ဖွင့်ရင် panel က internet ပေါ် တိုက်ရိုက် ရောက်ပါတယ်။ Settings ထဲက **Panel access** (IP allowlist)၊ ခိုင်မာတဲ့ password နဲ့ SSL တို့ကို ဖွင့်ထားပါ။ ရေရှည်မှာ **nginx reverse proxy (443 → 127.0.0.1:5000) + Let's Encrypt** နဲ့ ချိတ်ရင် `0.0.0.0` မလိုဘဲ ပိုလုံခြုံပါတယ်။

---

## ၄။ ၁၂ နာရီတစ်ခါ Auto-Update Cron

Update ကို လက်ဖြင့် မလုပ်ချင်ဘဲ ၁၂ နာရီတစ်ခါ အလိုအလျောက် လုပ်စေချင်ပါက:

```bash
cd ~/Amnezia-Web-Panel && sudo bash scripts/auto_update.sh --install
```

- နေ့စဉ် **00:00 နဲ့ 12:00** တွင် run ပါမယ်
- `requirements.txt` ပြောင်းရင် dependency ပါ သွင်းပေးပါတယ်
- Log: `/var/log/amnezia-autoupdate.log`
- ဖျက်ရန်: `sudo bash scripts/auto_update.sh --uninstall`

> ဤ cron သည် ပုံမှန် `git pull + pip + restart` ကို လုပ်ပေးပါတယ်။ Bind (0.0.0.0) ကို systemd drop-in တစ်ကြိမ် ထည့်ထားရင် ဆက်ရှိနေမှာပါ။

---

## ၅။ Update ပြီးနောက် စစ်ဆေးရန် Checklist

- [ ] `sudo systemctl status amnezia-panel --no-pager` → **active (running)**
- [ ] `sudo ss -tlnp | grep <panel_port>` → `0.0.0.0:<port>` (သို့) nginx proxy
- [ ] Browser မှာ panel ဝင်နိုင်
- [ ] **Settings → About & Updates** တွင် version အသစ် ပြနေသည်
- [ ] Login ဝင်နိုင်၊ server/connection များ ပုံမှန်
- [ ] (Custom feature) Connection **Edit** မှာ Data Limit (GB) / Expiration Date ပေါ်နေသည်

---

## ၆။ Troubleshooting

| ပြဿနာ | အကြောင်းရင်း / ဖြေရှင်းနည်း |
|---|---|
| `ERR_CONNECTION_REFUSED` | panel က localhost-only bind ဖြစ်နေသည်။ အပိုင်း ၃ ကို ကြည့် (Enable 0.0.0.0 / drop-in / firewall) |
| Service restart ပြီး မတက် | `sudo journalctl -u amnezia-panel -n 80 --no-pager` ဖြင့် log ကြည့်။ များသောအားဖြင့် dependency မသွင်းရသေး |
| `ModuleNotFoundError` | `cd ~/Amnezia-Web-Panel && venv/bin/pip install -r requirements.txt` ပြီး restart |
| `git pull` မရ / diverged | VPS မှာ local commit မရှိရပါ။ `git status` စစ်၊ လိုအပ်ရင် `git stash` သို့မဟုတ် `git reset --hard origin/main` (သတိထား) |
| Port အခြား (5000 မဟုတ်) | Settings → SSL ထဲက Panel Port ကို ကြည့်၊ firewall မှာ ထို port ဖွင့် |
| `git config --global safe.directory` သတိပေးချက် | Script က အလိုအလျောက် ဖြေရှင်းပေးပါတယ် |

---

## ၇။ အခြား Server များအတွက် ပြင်ဆင်ခြင်း

Panel တင်ထားတဲ့ VPS တစ်လုံးစီမှာ **update မလုပ်ခင် (သို့) update လုပ်ပြီးတာနဲ့** အောက်ပါ command ကို တစ်ကြိမ် run ထားပါ (ဒါမှ update တိုင်း `ERR_CONNECTION_REFUSED` မဖြစ်မှာ):

```bash
sudo bash scripts/vps_update.sh
```

Script က မရှိသေးရင် အပိုင်း ၃ နည်းလမ်း (B) ကို run ပါ၊ ဒါမှမဟုတ် အောက်ပါ one-liner ကို သုံးပါ:

```bash
curl -sSL https://raw.githubusercontent.com/uzinlay85/Amnezia-Web-Panel/main/scripts/vps_update.sh | sudo bash
```

> Panel ထဲက **managed VPN node (server)** များကို ဤ update က မထိခိုက်ပါ။ ဤပြဿနာသည် panel run နေသော VPS host နှင့်သာ သက်ဆိုင်ပါသည်။

---

*Created for Amnezia & Myanmar Internet Freedom.*
