#!/bin/bash
# ThinkPad X260 Hyperland Full Setup Script
# Arch/EndeavourOS/ArcoLinux
# Автор: ChatGPT 😎

echo "[*] Обновляем систему..."
sudo pacman -Syu --noconfirm

# === Базовые пакеты ===
sudo pacman -S --noconfirm \
    base-devel git wget curl unzip \
    xorg-xwayland wl-clipboard xdg-desktop-portal-hyprland \
    polkit dbus nano

# === Hyprland и экосистема ===
sudo pacman -S --noconfirm \
    hyprland waybar rofi-wayland \
    swaylock-effects swayidle \
    swww \
    alacritty

# === Звук ===
sudo pacman -S --noconfirm pipewire pipewire-pulse wireplumber pavucontrol

# === Сеть ===
sudo pacman -S --noconfirm networkmanager network-manager-applet nm-connection-editor
sudo systemctl enable --now NetworkManager

# === Жесты ===
sudo pacman -S --noconfirm xf86-input-libinput wmctrl
if ! command -v yay &>/dev/null; then
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    cd /tmp/yay && makepkg -si --noconfirm
    cd ~
fi
yay -S --noconfirm libinput-gestures
libinput-gestures-setup autostart
libinput-gestures-setup start

# === Power management ThinkPad ===
sudo pacman -S --noconfirm tlp tlp-rdw thinkfan brightnessctl acpilight
sudo systemctl enable --now tlp
sudo systemctl enable thinkfan
echo "thinkpad_acpi" | sudo tee /etc/modules-load.d/thinkpad.conf
sudo usermod -aG video $USER

# Настройка зарядки батареи (бережем АКБ)
sudo sed -i 's/^#START_CHARGE_THRESH_BAT0=.*/START_CHARGE_THRESH_BAT0=40/' /etc/tlp.conf
sudo sed -i 's/^#STOP_CHARGE_THRESH_BAT0=.*/STOP_CHARGE_THRESH_BAT0=80/' /etc/tlp.conf

# === Display Manager ===
sudo pacman -S --noconfirm sddm qt5-graphicaleffects qt5-quickcontrols2
yay -S --noconfirm sddm-theme-catppuccin
sudo sed -i 's/^Current=.*/Current=catppuccin/' /etc/sddm.conf || echo -e "[Theme]\nCurrent=catppuccin" | sudo tee /etc/sddm.conf
sudo systemctl enable sddm

# Hyprland в SDDM
sudo tee /usr/share/wayland-sessions/hyprland.desktop > /dev/null <<'EOF'
[Desktop Entry]
Name=Hyprland
Comment=Hyprland Session
Exec=Hyprland
Type=Application
EOF

# === Fonts ===
sudo pacman -S --noconfirm noto-fonts noto-fonts-cjk noto-fonts-emoji
yay -S --noconfirm nerd-fonts-jetbrains-mono

# === Pywal ===
yay -S --noconfirm python-pywal

# === Fish shell ===
sudo pacman -S --noconfirm fish
chsh -s /usr/bin/fish $USER
mkdir -p ~/.config/fish
cat > ~/.config/fish/config.fish <<'EOF'
alias ll="ls -lh --color=auto"
alias la="ls -lah --color=auto"
EOF
# Импорт алиасов из .bashrc
if [ -f ~/.bashrc ]; then
    grep '^alias ' ~/.bashrc >> ~/.config/fish/config.fish
fi

# === Double Commander (GUI) ===
sudo pacman -S --noconfirm doublecmd-qt5

# === Firefox ESR + профиль ===
sudo pacman -S --noconfirm firefox-esr
firefox-esr -CreateProfile default
FIREFOX_PROFILE=$(ls ~/.mozilla/firefox | grep "default" | head -n1)
PROFILE_PATH=~/.mozilla/firefox/$FIREFOX_PROFILE

cat > $PROFILE_PATH/user.js <<'EOF'
/* Privacy & Security */
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.trackingprotection.enabled", true);
user_pref("network.cookie.cookieBehavior", 1);
user_pref("dom.security.https_only_mode", true);
user_pref("media.peerconnection.enabled", true);
user_pref("dom.webaudio.enabled", true);
user_pref("browser.safebrowsing.malware.enabled", true);
user_pref("browser.safebrowsing.phishing.enabled", true);
user_pref("browser.startup.homepage", "https://duckduckgo.com");
EOF

# Extensions
EXT_DIR=$PROFILE_PATH/extensions
mkdir -p "$EXT_DIR"
wget -O "$EXT_DIR/ublock_origin.xpi" "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
wget -O "$EXT_DIR/sponsorblock.xpi" "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi"
wget -O "$EXT_DIR/privacy_badger.xpi" "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi"
wget -O "$EXT_DIR/clearurls.xpi" "https://addons.mozilla.org/firefox/downloads/latest/clearurls/latest.xpi"
wget -O "$EXT_DIR/localcdn.xpi" "https://addons.mozilla.org/firefox/downloads/latest/localcdn/latest.xpi"

# === GTK Theme + Icons ===
sudo pacman -S --noconfirm papirus-icon-theme
yay -S --noconfirm nordic-theme

mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0
for ver in 3.0 4.0; do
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

# --- Alacritty ---
cat > ~/.config/alacritty/alacritty.yml <<'EOF'
window:
  opacity: 0.9
  padding: { x: 8, y: 8 }
font:
  normal:
    family: JetBrainsMono Nerd Font
    size: 12
EOF

# --- Hyprland ---
cat > ~/.config/hypr/hyprland.conf <<'EOF'
monitor=,preferred,auto,1

input {
    kb_layout = us,ua(mac)
    kb_options = grp:caps_toggle
}

bind=SUPER,Return,exec,alacritty
bind=SUPER,D,exec,rofi -show drun
bind=SUPER,Q,killactive,
bind=SUPER,E,exec,doublecmd
bind=SUPER,L,exec,swaylock-effects -f --clock --indicator
bind=SUPER,F,exec,firefox

bind=SUPER,1,workspace,1
bind=SUPER,2,workspace,2
bind=SUPER,3,workspace,3
bind=SUPER,4,workspace,4
bind=SUPER,5,workspace,5

general {
    gaps_in=5
    gaps_out=10
    border_size=2
    col.active_border=0xff82aaff
    col.inactive_border=0xff3b4252
}

decoration {
    blur = yes
    blur_size = 8
    blur_passes = 3
    blur_new_optimizations = on
    inactive_opacity = 0.9
    active_opacity = 0.95
    drop_shadow = yes
    shadow_range = 10
    shadow_render_power = 3
}

exec-once = waybar
exec-once = nm-applet
exec-once = swww init && ~/.config/hypr/wallpaper_cycle.sh
exec-once = libinput-gestures
EOF

# --- Waybar ---
cat > ~/.config/waybar/config.jsonc <<'EOF'
{
  "layer": "top",
  "modules-left": ["workspaces"],
  "modules-center": ["clock"],
  "modules-right": ["cpu", "memory", "pulseaudio", "network", "battery"],

  "clock": { "format": "{:%H:%M  %d.%m}" },
  "cpu": { "format": "{usage}% ", "tooltip": false },
  "memory": { "format": "{used:0.1f}G/{total:0.1f}G ", "tooltip": false },
  "pulseaudio": { "format": "{volume}% " },
  "network": { "format-wifi": "{essid} ", "format-ethernet": "eth " },
  "battery": { "format": "{capacity}% ", "format-discharging": "{capacity}% " }
}
EOF
cat > ~/.config/waybar/style.css <<'EOF'
* {
  font-family: JetBrainsMono Nerd Font;
  font-size: 12px;
}
#workspaces button.focused { background: #88c0d0; }
#battery.critical { color: #bf616a; }
EOF

# --- Wallpaper rotation script ---
mkdir -p ~/Pictures/wallpapers
cat > ~/.config/hypr/wallpaper_cycle.sh <<'EOF'
#!/bin/bash
WALLPAPER_DIR=~/Pictures/wallpapers
DELAY=$((300 + RANDOM % 120)) # 5–7 минут

while true; do
    WALL=$(find "$WALLPAPER_DIR" -type f | shuf -n1)
    if [ -n "$WALL" ]; then
        swww img "$WALL" --transition-type any --transition-duration 3
        wal -i "$WALL" -q
        pkill -USR1 waybar
    fi
    sleep $DELAY
done
EOF
chmod +x ~/.config/hypr/wallpaper_cycle.sh

# systemd сервис для автозапуска цикла обоев
mkdir -p ~/.config/systemd/user
cat > ~/.config/systemd/user/wallpaper-cycle.service <<'EOF'
[Unit]
Description=Wallpaper cycle for Hyprland
After=graphical.target

[Service]
ExecStart=%h/.config/hypr/wallpaper_cycle.sh
Restart=always

[Install]
WantedBy=default.target
EOF
systemctl --user enable wallpaper-cycle.service

# === Default wallpaper if folder is empty ===
curl -L -o ~/Pictures/wallpapers/default.jpg https://w.wallhaven.cc/full/4x/wallhaven-4x3k8y.jpg

# === Flatpak ===
sudo pacman -S --noconfirm flatpak
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# === CLI утилиты ===
sudo pacman -S --noconfirm htop btop neofetch bat exa fzf ripgrep fd

# === Bluetooth ===
sudo pacman -S --noconfirm bluez bluez-utils blueman
sudo systemctl enable --now bluetooth

# === Локаль и время ===
sudo ln -sf /usr/share/zoneinfo/Europe/Kiev /etc/localtime
sudo hwclock --systohc
echo "en_US.UTF-8 UTF-8" | sudo tee -a /etc/locale.gen
echo "uk_UA.UTF-8 UTF-8" | sudo tee -a /etc/locale.gen
sudo locale-gen
echo "LANG=uk_UA.UTF-8" | sudo tee /etc/locale.conf

echo "✅ Установка завершена!"
echo "Перезагрузи ноут, выбери Hyprland в SDDM."
echo "Кидай любые картинки в ~/Pictures/wallpapers — они будут меняться каждые 5–7 минут."

