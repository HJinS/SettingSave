#!/bin/bash

: << "END"
notion, runcat, keka, slack, 날씨날씨, intellij, pycharm, docker
Neovim PlugInstall
powerlevel10k/powerlevel10k
TSInstall language
END

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

brew install git
brew install zsh
brew install pyenv pyenv-virtualenv
brew install postgresql@12
brew install awscli
brew install zsh-syntax-highlighting
brew install kubectl
brew install neovim
brew install kubecolor
brew install k9s
brew install vim
brew install nvm
brew install fzf
brew install krew
brew install openssl
brew install tmux
brew install fonts-powerline

brew install --cask alacritty
brew install --cask font-noto-nerd-font
brew install --cask font-0xproto-nerd-font
brew install --cask karabiner-elements
brew install --cask rectangle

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

brew install powerlevel10k
echo "source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" >> ~/.zshrc

git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
cp ./.vimrc ~/

sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
~/.config/tmux/plugins/tpm/bin/install_plugins
tmux source ~/.config/tmux/tmux.conf

npm install -g @fsouza/prettierd

kubectl krew install ctx
kubectl krew install ns

git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source ~/.config/tmux/tmux.conf
~/.tmux/plugins/tpm/scripts/install_plugins.sh

echo "alias kubectl=\"kubecolor\"" >> ~/.zshrc
echo "alias ktx=\"kubectl ctx\"" >> ~/.zshrc
echo "alias kns=\"kubectl ns\"" >> ~/.zshrc

echo "alias k=\"kubectl\"" >> ~/.zshrc

