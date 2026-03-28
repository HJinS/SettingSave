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
brew install jdtls
brew install lazygit
brew install gemini-cli # gemini-cli 추가

# Oh My Zsh 설치 (설치되어 있지 않은 경우에만 무인 설치 진행)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

mkdir -p ~/.config/kitty
mkdir -p ~/.config/karabiner
mkdir -p ~/.config/nvim
mkdir -p ~/.config/coc

# 설정 파일들 심볼릭 링크 생성 (기존 파일이 있으면 강제로 덮어씁니다)
echo "Creating symbolic links for configuration files..."
ln -sf $(pwd)/.zshrc ~/.zshrc
ln -sf $(pwd)/karabiner.json ~/.config/karabiner/karabiner.json
ln -sf $(pwd)/kitty.conf ~/.config/kitty/kitty.conf
ln -sf $(pwd)/coc-settings.json ~/.config/nvim/coc-settings.json

# Neovim 설정 백업 및 심볼릭 링크 생성
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    echo "Existing Neovim config directory found. Backing up..."
    mv ~/.config/nvim ~/.config/nvim_backup_$(date +%Y%m%d_%H%M%S)
    mkdir -p ~/.config/nvim
fi

ln -sf $(pwd)/init.lua ~/.config/nvim/init.lua
ln -sf $(pwd)/lua ~/.config/nvim/lua
ln -sf $(pwd)/ftplugin ~/.config/nvim/ftplugin

brew install powerlevel10k

npm install -g @fsouza/prettierd

kubectl krew install ctx
kubectl krew install ns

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
# 추가로 Mason을 통해 자바 디버그 및 테스트 번들을 설치합니다.
nvim --headless +"Lazy! sync" +"CocInstall -sync coc-json coc-pyright coc-kotlin coc-tsserver coc-yaml coc-html coc-css coc-terraform-ls coc-git coc-snippets" +"MasonInstall java-debug-adapter java-test" +qa

# neotest-java: JUnit Standalone JAR download
echo "Downloading JUnit Standalone JAR for neotest-java..."
mkdir -p "$HOME/.local/share/nvim/neotest-java"
curl -L https://repo1.maven.org/maven2/org/junit/platform/junit-platform-console-standalone/6.0.3/junit-platform-console-standalone-6.0.3.jar -o "$HOME/.local/share/nvim/neotest-java/junit-platform-console-standalone-6.0.3.jar"
