#!/bin/bash
# Скрипт устанавливает все пакеты, конфиги и готовую систему Hyprland на Arch
# Подходит для ThinkPad X260 с Wi-Fi

echo "[*] Обновляем систему..."
pacman -Syu --noconfirm

# === Базовые пакеты ===
pacman -S --noconfirm base-devel git wget curl unzip xorg-xwayland wl-clipboard xdg-desktop-portal-hyprland polkit dbus

# === Hyprland и Wayland стек ===
pacman -S --noconfirm hyprland waybar rofi-wayland swaylock-effects swayidle swww alacritty

# === Звук ===
pacman -S --noconfirm pipewire pipewire-pulse wireplumber pavucontrol

# === Сеть ===
pacman -S --noconfirm networkmanager network-manager-applet
systemctl enable --now NetworkManager

# === Жесты ===
pacman -S --noconfirm xf86-input-libinput wmctrl
if ! command -v yay &>/dev/null; then
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    cd /tmp/yay && makepkg -si --noconfirm
    cd ~
fi
yay -S --noconfirm libinput-gestures
libinput-gestures-setup autostart
libinput-gestures-setup start

# === Power management ===
pacman -S --noconfirm tlp tlp-rdw thinkfan brightnessctl acpilight
systemctl enable --now tlp
systemctl enable thinkfan
echo "thinkpad_acpi" | tee /etc/modules-load.d/thinkpad.conf
usermod -aG video $USER

# === Display Manager ===
pacman -S --noconfirm sddm qt5-graphicaleffects qt5-quickcontrols2
systemctl enable sddm

# === Fonts ===
pacman -S --noconfirm noto-fonts noto-fonts-cjk noto-fonts-emoji
yay -S --noconfirm nerd-fonts-jetbrains-mono

# === Pywal ===
yay -S --noconfirm python-pywal

# === Fish shell ===
pacman -S --noconfirm fish
chsh -s /usr/bin/fish $USER
mkdir -p ~/.config/fish
cat > ~/.config/fish/config.fish <<'EOF'
alias ll="ls -lh --color=auto"
alias la="ls -lah --color=auto"
EOF

# === Double Commander ===
pacman -S --noconfirm doublecmd-qt5

# === Firefox ESR + приватный профиль ===
pacman -S --noconfirm firefox-esr
firefox-esr -CreateProfile default
FIREFOX_PROFILE=$(ls ~/.mozilla/firefox | grep ".default" | head -n1)
PROFILE_PATH=~/.mozilla/firefox/$FIREFOX_PROFILE

cat > $PROFILE_PATH/user.js <<'EOF'
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.trackingprotection.enabled", true);
user_pref("network.cookie.cookieBehavior", 1);
user_pref("privacy.firstparty.isolate", false);
user_pref("dom.security.https_only_mode", true);
user_pref("media.peerconnection.enabled", true);
user_pref("dom.webaudio.enabled", true);
user_pref("browser.safebrowsing.malware.enabled", true);
user_pref("browser.safebrowsing.phishing.enabled", true);
user_pref("browser.startup.homepage", "https://duckduckgo.com");
EOF

# === Extensions ===
EXT_DIR=$PROFILE_PATH/extensions
mkdir -p "$EXT_DIR"
wget -O "$EXT_DIR/ublock_origin.xpi" "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
wget -O "$EXT_DIR/sponsorblock.xpi" "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi"
wget -O "$EXT_DIR/privacy_badger.xpi" "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi"
wget -O "$EXT_DIR/clearurls.xpi" "https://addons.mozilla.org/firefox/downloads/latest/clearurls/latest.xpi"
wget -O "$EXT_DIR/localcdn.xpi" "https://addons.mozilla.org/firefox/downloads/latest/localcdn/latest.xpi"

# === GTK Theme + Icons ===
pacman -S --noconfirm papirus-icon-theme
yay -S --noconfirm nordic-theme

for ver in 3.0 4.0; do
mkdir -p ~/.config/gtk-$ver
cat > ~/.config/gtk-$ver/settings.ini <<'EOF'
[Settings]
gtk-theme-name = Nordic
gtk-icon-theme-name = Papirus
gtk-font-name = JetBrains Mono 11
gtk-application-prefer-dark-theme = true
EOF
done

# === Config dirs ===
mkdir -p ~/.config/{hypr,waybar,rofi,alacritty,swaylock,libinput-gestures,wal}

# === Hyprland config ===
cat > ~/.config/hypr/hyprland.conf <<'EOF'
monitor=,preferred,auto,1
input { kb_layout = us,ua(mac) kb_options = grp:caps_toggle }
bind=SUPER,Return,exec,alacritty
bind=SUPER,D,exec,rofi -show drun
bind=SUPER,Q,killactive,
bind=SUPER,E,exec,doublecmd
bind=SUPER,L,exec,swaylock-effects -f --clock --indicator
bind=SUPER,F,exec,firefox

