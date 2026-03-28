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
brew install fd
brew install stylua
brew install lazygit
brew install gemini-cli # gemini-cli 추가

mkdir -p ~/.config/kitty
mkdir -p ~/.config/karabiner
mkdir -p ~/.config/nvim
mkdir -p ~/.config/coc

cp -f ./.zshrc ~/
cp ./karabiner.json ~/.config/karabiner/
# coc-settings.json 위치를 Neovim 설정 폴더로 수정
cp ./coc-settings.json ~/.config/nvim/coc-settings.json

# Neovim 설정 백업 및 심볼릭 링크 생성
if [ -d ~/.config/nvim ]; then
    echo "Existing Neovim config found. Backing up to ~/.config/nvim_backup"
    mv ~/.config/nvim ~/.config/nvim_backup_$(date +%Y%m%d_%H%M%S)
fi

mkdir -p ~/.config/nvim
ln -sf $(pwd)/init.lua ~/.config/nvim/init.lua
ln -sf $(pwd)/lua ~/.config/nvim/lua
ln -sf $(pwd)/kitty.conf ~/.config/kitty/kitty.conf

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

brew install powerlevel10k
echo "source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" >> ~/.zshrc

git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
cp ./.vimrc ~/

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

# gemini-cli 인증 (브라우저 로그인이 필요한 경우)
echo "--------------------------------------------------------"
echo "Setting up Gemini AI..."
echo "1. Login with Google"
echo "--------------------------------------------------------"
# gemini-cli login # 수동 실행이 필요할 수 있으므로 안내 메시지만 띄우거나 주석 처리

# nvim 실행 시 자동으로 Lazy.nvim이 플러그인을 설치하고 CoC 확장 기능을 설치합니다.
# 설치할 목록: JSON, Java, Python, Kotlin, TypeScript/JS, YAML, HTML, CSS, Terraform, Git, Snips
nvim --headless +"CocInstall -sync coc-json coc-java coc-pyright coc-kotlin coc-tsserver coc-yaml coc-html coc-css coc-terraform-ls coc-git coc-snippets" +qa

# neotest-java: JUnit Standalone JAR download
echo "Downloading JUnit Standalone JAR for neotest-java..."
mkdir -p "$HOME/.local/share/nvim/neotest-java"
curl -L https://repo1.maven.org/maven2/org/junit/platform/junit-platform-console-standalone/6.0.3/junit-platform-console-standalone-6.0.3.jar -o "$HOME/.local/share/nvim/neotest-java/junit-platform-console-standalone-6.0.3.jar"
