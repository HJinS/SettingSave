#!/bin/bash

: << "END"
notion, runcat, keka, slack, 날씨날씨, intellij, pycharm, docker
Neovim PlugInstall
powerlevel10k/powerlevel10k
TSInstall language
END

RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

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
brew install node
brew install fonts-powerline
brew install bash
brew install bat

brew install --cask kitty
brew install --cask font-noto-nerd-font
brew install --cask font-0xproto-nerd-font
brew install --cask karabiner-elements
brew install --cask rectangle

brew install tfenv

brew tap gjbae1212/gossm
brew install gossm
brew upgrade gossm

brew install hashicorp/tap/terraform-ls

brew install tree-sitter
brew install tree-sitter-cli
brew install ripgrep

mkdir -p ~/.config/kitty
mkdir -p ~/.config/karabiner
mkdir -p ~/.config/nvim
mkdir -p ~/.config/coc

cp -f ./.zshrc ~/
cp ./karabiner.json ~/.config/karabiner/
cp ./init.vim ~/.config/nvim/
cp ./coc-settings.json ~/.config/coc/

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

brew install powerlevel10k
echo "source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" >> ~/.zshrc

git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
cp ./.vimrc ~/

sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

npm install -g @fsouza/prettierd

kubectl krew install ctx
kubectl krew install ns

echo "alias kubectl=\"kubecolor\"" >> ~/.zshrc
echo "alias ktx=\"kubectl ctx\"" >> ~/.zshrc
echo "alias kns=\"kubectl ns\"" >> ~/.zshrc

echo "alias k=\"kubectl\"" >> ~/.zshrc

echo "$(brew --prefix)/bin/bash" | sudo tee -a /etc/shells


# Homebrew Bash 경로를 변수에 담기 (보통 /opt/homebrew/bin/bash)
HB_BASH=$(brew --prefix)/bin/bash

# curl로 받은 스크립트를 시스템 bash가 아닌 Homebrew bash로 실행
curl -s "https://get.sdkman.io" | $HB_BASH
source "$HOME/.sdkman/bin/sdkman-init.sh"

nvim --headless +PlugInstall +qa

nvim --headless +"CocInstall -sync coc-json coc-java coc-pyright coc-kotlin" +qa
