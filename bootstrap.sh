#!/bin/bash
# Run from inside the cloned repo as your normal user (not root): ./bootstrap.sh
set -e
DOTS="$(cd "$(dirname "$0")" && pwd)"

# ---- packages (official repos) ----
sudo pacman -Syu --needed \
  base-devel git neovim zsh kitty pyenv \
  hyprland hypridle hyprlock hyprpaper xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  qt5-wayland qt6-wayland polkit-gnome \
  waybar wofi swaync libnotify network-manager-applet blueman \
  wl-clipboard cliphist pamixer pavucontrol playerctl brightnessctl \
  btop jq pacman-contrib wireguard-tools power-profiles-daemon bluez bluez-utils \
  dolphin kservice archlinux-xdg-menu \
  pipewire pipewire-pulse pipewire-alsa wireplumber mpd \
  ttf-jetbrains-mono-nerd ttf-iosevka-nerd noto-fonts noto-fonts-emoji \
  clang pyright lua-language-server nodejs npm unzip

# ---- yay + things that may live in the AUR ----
if ! command -v yay >/dev/null; then
  tmp=$(mktemp -d) && git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
fi
yay -S --needed hyprshot rmpc cava rofi

# ---- services ----
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
systemctl --user enable --now mpd

# ---- link configs (back up anything already there) ----
mkdir -p ~/.config
for d in nvim waybar hypr mpd rmpc kitty; do
  target=~/.config/$d
  if [ -e "$target" ] && [ ! -L "$target" ]; then mv "$target" "$target.bak.$(date +%s)"; fi
  ln -sfn "$DOTS/config/$d" "$target"
done

# ---- zsh: oh-my-zsh + the two custom plugins .zshrc expects ----
[ -d ~/.oh-my-zsh ] || git clone https://github.com/ohmyzsh/ohmyzsh ~/.oh-my-zsh
ZC=~/.oh-my-zsh/custom/plugins
[ -d $ZC/zsh-autosuggestions ]     || git clone https://github.com/zsh-users/zsh-autosuggestions $ZC/zsh-autosuggestions
[ -d $ZC/zsh-syntax-highlighting ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting $ZC/zsh-syntax-highlighting
ln -sfn "$DOTS/config/.zshrc" ~/.zshrc
[ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ] || chsh -s /usr/bin/zsh

mkdir -p ~/Pictures/screenshots ~/Music
echo "done - log out, log back in, and run: start-hyprland"
