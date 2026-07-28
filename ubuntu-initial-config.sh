#!/bin/bash

# =========================================================================
# =  SettingSave: Ubuntu Development Environment Setup Script             =
# =========================================================================

set -e

# 1. 시스템 패키지 업데이트 및 기본 도구 설치
echo "Installing base packages..."
# DNS 임시 실패 대비 재시도
for i in 1 2 3; do
    sudo apt update && break
    echo "apt update failed (attempt $i/3), retrying in 5s..."
    sleep 5
done
sudo apt upgrade -y
sudo apt install -y \
    git zsh curl wget unzip \
    fzf ripgrep fd-find bat tree \
    vim neovim \
    kitty \
    zsh-syntax-highlighting \
    libsecret-tools \
    apt-transport-https ca-certificates gnupg \
    python3-pip python3-venv \
    awscli \
    xclip wl-clipboard

# kubectl은 공식 Kubernetes 저장소에서 설치
echo "Adding Kubernetes apt repository..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | \
    sudo gpg --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /' | \
    sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt update
sudo apt install -y kubectl

# fd는 Ubuntu에서 fdfind로 설치됨 - fd 심볼릭 링크 생성
ln -sf $(which fdfind) ~/.local/bin/fd 2>/dev/null || true

# bat은 Ubuntu에서 batcat으로 설치됨 - bat 심볼릭 링크 생성
ln -sf $(which batcat) ~/.local/bin/bat 2>/dev/null || true

# 2. Nerd Fonts 설치 (NotoSansM, 0xProto)
echo "Installing Nerd Fonts..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

NERD_FONTS_VERSION=$(curl -s https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep '"tag_name"' | cut -d'"' -f4)

curl -Lo /tmp/NotoSansM.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/NerdFontsSymbolsOnly.zip" || true
curl -Lo /tmp/NotoSansMNerdFont.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/Noto.zip"
curl -Lo /tmp/0xProtoNerdFont.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/0xProto.zip"

unzip -o /tmp/NotoSansMNerdFont.zip -d "$FONT_DIR/NotoSansM"
unzip -o /tmp/0xProtoNerdFont.zip -d "$FONT_DIR/0xProto"
fc-cache -fv

# 설치된 폰트 이름 확인 (kitty.conf의 font_family에 이 이름을 사용해야 함)
echo "=== 설치된 NotoSansM Nerd Font 이름 확인 ==="
fc-list | grep -i "noto" | grep -i "nerd" | sort

# 3. Oh My Zsh 설치
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 4. Powerlevel10k 설치
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
fi

# 5. 설정 디렉토리 생성
mkdir -p ~/.config/kitty ~/.local/bin

# 6. 설정 파일 심볼릭 링크 생성
echo "Creating symbolic links..."
REPO_DIR=$(pwd)

# zshrc: ubuntu 전용 파일을 .zshrc로 연결
ln -sf "$REPO_DIR/.zshrc.ubuntu" ~/.zshrc

# kitty: linux 전용 conf 사용
ln -sf "$REPO_DIR/kitty.conf.linux" ~/.config/kitty/kitty.conf

# 7. Neovim 설정 링크
# 기존 nvim 설정 디렉토리가 있으면 백업 후 재생성
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim_backup_$(date +%Y%m%d_%H%M%S)
fi
mkdir -p ~/.config/nvim/ftplugin

ln -sf "$REPO_DIR/init.lua" ~/.config/nvim/init.lua
ln -sf "$REPO_DIR/lua" ~/.config/nvim/lua
ln -sf "$REPO_DIR/coc-settings.json" ~/.config/nvim/coc-settings.json
ln -sf "$REPO_DIR/ftplugin/java.lua" ~/.config/nvim/ftplugin/java.lua
ln -sf "$REPO_DIR/ftplugin/kotlin.lua" ~/.config/nvim/ftplugin/kotlin.lua

# 8. NVM 설치
if [ ! -d "$HOME/.nvm" ]; then
    echo "Installing NVM..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

# 9. Pyenv 설치
if [ ! -d "$HOME/.pyenv" ]; then
    echo "Installing pyenv..."
    curl https://pyenv.run | bash
fi

# 10. 런타임 및 프로바이더 설치 (NVM 로드 후)
export NVM_DIR="$HOME/.nvm"
source "$NVM_DIR/nvm.sh"

nvm install --lts
npm install -g @fsouza/prettierd neovim

# 11. SDKMAN 설치 및 Java 21 설정
if [ ! -d "$HOME/.sdkman" ]; then
    echo "Installing SDKMAN..."
    curl -s "https://get.sdkman.io" | bash
fi
source "$HOME/.sdkman/bin/sdkman-init.sh"

sdk install java 21.0.10-tem || echo "Java 21 already installed."

# 12. keyd 설치 및 설정
echo "Installing keyd..."
if ! command -v keyd &>/dev/null; then
    sudo apt install -y keyd 2>/dev/null || {
        # apt에 없는 경우 소스 빌드
        git clone https://github.com/rvaiya/keyd /tmp/keyd
        cd /tmp/keyd && make && sudo make install
        cd "$REPO_DIR"
    }
fi
sudo mkdir -p /etc/keyd
sudo ln -sf "$REPO_DIR/keyd/default.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd

# 13. kubecolor 설치
if ! command -v kubecolor &>/dev/null; then
    KUBECOLOR_VERSION=$(curl -sf https://api.github.com/repos/kubecolor/kubecolor/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
    if [ -n "$KUBECOLOR_VERSION" ]; then
        curl -fLo /tmp/kubecolor.tar.gz \
            "https://github.com/kubecolor/kubecolor/releases/download/${KUBECOLOR_VERSION}/kubecolor_linux_amd64.tar.gz"
        tar -xzf /tmp/kubecolor.tar.gz -C ~/.local/bin kubecolor
    else
        echo "Warning: kubecolor 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
fi

# 14. lazygit 설치
if ! command -v lazygit &>/dev/null; then
    LAZYGIT_VERSION=$(curl -sf https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
    if [ -n "$LAZYGIT_VERSION" ]; then
        curl -fLo /tmp/lazygit.tar.gz \
            "https://github.com/jesseduffield/lazygit/releases/download/${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION#v}_Linux_x86_64.tar.gz"
        tar -xzf /tmp/lazygit.tar.gz -C ~/.local/bin lazygit
    else
        echo "Warning: lazygit 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
fi

# 15. kubectl krew 플러그인
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
kubectl krew install ctx ns 2>/dev/null || true

# 16. Kotlin Language Server 설치
KLS_VERSION=$(curl -sf https://api.github.com/repos/fwcd/kotlin-language-server/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
if [ -n "$KLS_VERSION" ]; then
    curl -fLo /tmp/kotlin-language-server.zip \
        "https://github.com/fwcd/kotlin-language-server/releases/download/${KLS_VERSION}/server.zip"
    unzip -o /tmp/kotlin-language-server.zip -d ~/.local/kotlin-language-server
    ln -sf ~/.local/kotlin-language-server/bin/kotlin-language-server ~/.local/bin/kotlin-language-server
else
    echo "Warning: Kotlin Language Server 버전을 가져오지 못했습니다. 수동 설치 필요."
fi

# 17. Neovim 플러그인 및 COC 익스텐션 설치
echo "Setting up Neovim plugins and CoC extensions..."
nvim --headless +"Lazy! sync" \
    +"CocInstall -sync coc-java coc-java-debug coc-json coc-pyright coc-kotlin coc-tsserver coc-yaml coc-html coc-css coc-git coc-snippets" \
    +"MasonInstall java-debug-adapter java-test" \
    +qa

# 18. Claude Code 설치
npm install -g @anthropic-ai/claude-code

# 19. 기본 쉘을 zsh로 변경
chsh -s $(which zsh)

echo ""
echo "Setup complete!"
echo "- keyd 설정: /etc/keyd/default.conf"
echo "- 한/영 전환: ibus 설정에서 f13 키를 한영 전환으로 등록 필요"
echo "- lmstudio 토큰 저장: secret-tool store --label='lmstudio-token' service lmstudio-token account \$USER"
echo "Please restart your terminal."
