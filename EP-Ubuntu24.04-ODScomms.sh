#!/usr/bin/env bash
set -euo pipefail

echo "[+] Updating apt..."
sudo apt update

echo "[+] Installing apt packages..."
sudo apt install -y \
  keepassxc \
  yubikey-manager-qt \
  kleopatra \
  adb \
  p7zip-full \
  curl \
  wget \
  gnupg \
  ca-certificates

echo "[+] Installing Brave..."
curl -fsS https://dl.brave.com/install.sh | sh

echo "[+] Installing SimpleX..."
cd /tmp
wget -O simplex.deb \
  https://github.com/simplex-chat/simplex-chat/releases/latest/download/simplex-desktop-ubuntu-24_04-x86_64.deb
sudo apt install -y ./simplex.deb

echo "[+] Installing VeraCrypt..."
wget -O veracrypt.deb \
  https://launchpad.net/veracrypt/trunk/1.26.24/+download/veracrypt-1.26.24-Ubuntu-24.04-amd64.deb
sudo apt install -y ./veracrypt.deb

echo "[+] Installing Mullvad Browser..."
sudo curl -fsSLo /usr/share/keyrings/mullvad-keyring.asc \
  https://repository.mullvad.net/deb/mullvad-keyring.asc

echo "deb [signed-by=/usr/share/keyrings/mullvad-keyring.asc arch=$(dpkg --print-architecture)] https://repository.mullvad.net/deb/stable stable main" \
  | sudo tee /etc/apt/sources.list.d/mullvad.list >/dev/null

sudo apt update
sudo apt install -y mullvad-browser

echo "[+] Setting Brave as default browser..."
xdg-settings set default-web-browser brave-browser.desktop || true
xdg-mime default brave-browser.desktop x-scheme-handler/http
xdg-mime default brave-browser.desktop x-scheme-handler/https
xdg-mime default brave-browser.desktop text/html

echo "[+] Applying Brave managed policies..."
sudo mkdir -p /etc/brave/policies/managed

sudo tee /etc/brave/policies/managed/privacy-hardening.json >/dev/null <<'EOF'
{
  "PasswordManagerEnabled": false,
  "AutofillAddressEnabled": false,
  "AutofillCreditCardEnabled": false,
  "PaymentMethodQueryEnabled": false,
  "SafeBrowsingProtectionLevel": 1,
  "DnsOverHttpsMode": "off",
  "DefaultCookiesSetting": 1,
  "BlockThirdPartyCookies": true,
  "JavascriptOptimizerAllowed": false,
  "DefaultEthereumProviderSetting": 2,
  "DefaultSolanaProviderSetting": 2,
  "MetricsReportingEnabled": false,
  "PromotionalTabsEnabled": false,
  "BraveRewardsDisabled": true,
  "BraveWalletDisabled": true,
  "TorDisabled": false
}
EOF

echo "[+] Applying Brave user preferences..."
BRAVE_DIR="$HOME/.config/BraveSoftware/Brave-Browser/Default"
mkdir -p "$BRAVE_DIR"

python3 <<'PY'
import json
from pathlib import Path

prefs_path = Path.home() / ".config/BraveSoftware/Brave-Browser/Default/Preferences"

prefs = {}
if prefs_path.exists():
    try:
        prefs = json.loads(prefs_path.read_text())
    except Exception:
        prefs = {}

def set_path(obj, path, value):
    cur = obj
    for key in path[:-1]:
        cur = cur.setdefault(key, {})
    cur[path[-1]] = value

settings = {
    ("brave", "show_full_urls"): True,
    ("brave", "webtorrent_enabled"): False,
    ("brave", "wallet", "show_wallet_icon_on_toolbar"): False,
    ("brave", "rewards", "show_brave_rewards_button"): False,
    ("brave", "leo", "show_sidebar_icon"): False,
    ("brave", "leo", "context_menu_enabled"): False,
    ("brave", "p3a", "enabled"): False,
    ("brave", "stats", "reporting_enabled"): False,
    ("brave", "news", "show_news"): False,
    ("brave", "new_tab_page", "show_background_image"): False,
    ("brave", "new_tab_page", "show_rewards"): False,
    ("brave", "new_tab_page", "show_stats"): False,
    ("brave", "new_tab_page", "show_cards"): False,
    ("brave", "shields", "advanced_view_enabled"): True,
    ("profile", "password_manager_enabled"): False,
    ("credentials_enable_service",): False,
    ("credentials_enable_autosignin",): False,
    ("autofill", "profile_enabled"): False,
    ("autofill", "credit_card_enabled"): False,
    ("download", "prompt_for_download"): True,
    ("browser", "enable_spellchecking"): False,
    ("webkit", "webprefs", "spellcheck_enabled"): False,
    ("alternate_error_pages", "enabled"): False,
    ("search", "suggest_enabled"): False,
    ("net", "network_prediction_options"): 2,
    ("signin", "allowed"): False
}

for path, value in settings.items():
    set_path(prefs, path, value)

prefs_path.write_text(json.dumps(prefs, indent=2))
PY

echo
echo "[!] Manual Brave checks still recommended:"
echo
echo "==============================="
echo "MANUAL BRAVE CONFIGURATION"
echo "==============================="
echo "Open brave://settings and apply:"
echo "- Shields: Aggressive"
echo "- HTTPS: Strict"
echo "- Fingerprinting: Block"
echo "- Leo: Disabled"
echo "- Rewards: Disabled and Reset"
echo "- Wallet: Disabled"
echo "- Search Engine: Startpage"
echo "- Web Discovery Project: Disabled"
echo "- Download Prompt: Enabled"
echo "==============================="
echo "[+] Done. Close and reopen Brave."
