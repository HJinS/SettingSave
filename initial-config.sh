#!/bin/bash

: << "END"
notion, runcat, keka, slack, 날씨날씨, intellij, pycharm, docker
Neovim PlugInstall
TSInstall language
END

brew install git
brew install zsh
brew install pyenv pyenv-virtualenv
brew install postgresql@12
brew install awscli
brew install zsh-syntax-highlighting
brew install kubectl
brew install neovim
brew install nvm
brew install fzf
brew install krew
brew install openssl
brew install tmux

brew install --cask alacritty
brew install --cask font-noto-nerd-font
brew install --cask font-0xproto-nerd-font
brew install --cask karabiner-elements
brew install --cask rectangle

brew tap hashicorp/tap
brew install hashicorp/tap/terraform
brew install tfenv

brew tap gjbae1212/gossm
brew install gossm
brew upgrade gossm

mkdir -p ~/.config/alacritty
mkdir -p ~/.config/karabiner
mkdir -p ~/.config/nvim
mkdir -p ~/.config/coc
mkdir -p ~/.config/tmux

cp -f ./.zshrc ~/
cp ./alacritty.toml ~/.config/alacritty/
cp ./karabiner.json ~/.config/karabiner/
cp ./init.vim ~/.config/nvim/
cp ./coc-settings.json ~/.config/coc/
cp ./tmux.conf ~/.config/tmux/

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

kubectl krew install ctx
kubectl krew install ns

git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source ~/.config/tmux/tmux.conf
~/.tmux/plugins/tpm/scripts/install_plugins.sh
