#!/bin/bash -eux

##
## zBox shell tuning
##


echo '> Installing zBox Shell...'

# zoxide and atuin from Debian (in /usr/bin; .zshrc finds both through $PATH)
apt-get install -y \
  zsh \
  zoxide \
  atuin

usermod --shell /bin/zsh root

echo '> Installing oh-my-zsh...'
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

echo '> Installing oh-my-posh...'
wget -q https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/posh-linux-amd64 -O /usr/local/bin/oh-my-posh
chmod +x /usr/local/bin/oh-my-posh

echo '> Installing posh themes...'
mkdir -vp $HOME/.poshthemes
mkdir -vp $HOME/.cache

wget -q https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/themes.zip -O $HOME/.poshthemes/themes.zip
unzip $HOME/.poshthemes/themes.zip -d $HOME/.poshthemes
chmod u+rw $HOME/.poshthemes/*.json
rm -vf $HOME/.poshthemes/themes.zip


# Set some zsh plugins
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting


# tmux catppuccin theme (loaded directly from tmux.conf, no plugin manager)
mkdir -p ~/.config/tmux/plugins/catppuccin
git clone -b v2.3.2 https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin/tmux


echo '> Done'

