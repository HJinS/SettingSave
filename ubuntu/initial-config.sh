#!/bin/bash

# =========================================================================
# =  SettingSave: Ubuntu Development Environment Setup Script             =
# =  run script using sudo -E option                                      =
# =========================================================================

set -e

# 반드시 sudo 로 실행할 것: sudo bash initial-config.sh
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: sudo bash initial-config.sh 로 실행해주세요."
    exit 1
fi

# 실제 유저의 HOME 경로로 재설정 (sudo 실행 시 HOME=/root 방지)
if [ -z "$SUDO_USER" ]; then
    echo "Error: sudo 로 실행해주세요."
    exit 1
fi
HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
export HOME

# 이 스크립트(ubuntu/) 및 저장소 루트 경로 계산 (실행 위치(pwd)와 무관하게 항상 정확한 경로를 가리킴)
UBUNTU_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(cd "$UBUNTU_DIR/.." && pwd)
echo "  UBUNTU_DIR: $UBUNTU_DIR"
echo "  REPO_DIR: $REPO_DIR"

echo ""
echo "=========================================="
echo "  Ubuntu Dev Environment Setup 시작"
echo "=========================================="
echo ""

# 1. 시스템 패키지 업데이트 및 기본 도구 설치
echo "[1/23] 시스템 패키지 업데이트..."
for i in 1 2 3; do
    sudo apt update && break
    echo "  apt update 실패 ($i/3), 5초 후 재시도..."
    sleep 5
done
sudo apt upgrade -y
sudo apt install -y \
    git zsh curl wget unzip \
    build-essential \
    fzf ripgrep fd-find bat tree \
    vim neovim \
    kitty \
    zsh-syntax-highlighting \
    libsecret-tools \
    apt-transport-https ca-certificates gnupg \
    python3-pip python3-venv \
    awscli \
    xclip wl-clipboard \
    gnome-shell-extension-manager
echo "[1/23] 완료"

# 2. kubectl 설치
echo "[2/23] kubectl 설치..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | \
    sudo gpg --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /' | \
    sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt update
sudo apt install -y kubectl
echo "[2/23] 완료"

mkdir -p ~/.local/bin
ln -sf "$(which fdfind)" ~/.local/bin/fd 2>/dev/null || true
ln -sf "$(which batcat)" ~/.local/bin/bat 2>/dev/null || true

# 3. Nerd Fonts 설치
echo "[3/23] Nerd Fonts 다운로드 및 설치..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

NERD_FONTS_VERSION=$(curl -s https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
echo "  버전: $NERD_FONTS_VERSION"

curl -Lo /tmp/NotoSansMNerdFont.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/Noto.zip"
curl -Lo /tmp/0xProtoNerdFont.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/0xProto.zip"
curl -Lo /tmp/D2CodingNerdFont.zip \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_FONTS_VERSION}/D2Coding.zip"

unzip -o /tmp/NotoSansMNerdFont.zip -d "$FONT_DIR/NotoSansM"
unzip -o /tmp/0xProtoNerdFont.zip -d "$FONT_DIR/0xProto"
unzip -o /tmp/D2CodingNerdFont.zip -d "$FONT_DIR/D2Coding"
sudo -u "$SUDO_USER" HOME="$HOME" fc-cache -fv
echo "[3/23] 완료"
echo "  설치된 D2Coding Nerd Font 이름 (kitty font_family에 사용):"
fc-list | grep -i "koding" | grep -i "nerd" | awk -F: '{print "    " $2}' | sort -u

# 4. Oh My Zsh 설치
echo "[4/23] Oh My Zsh 설치..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sudo -u "$SUDO_USER" HOME="$HOME" sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    echo "[4/23] 완료"
else
    echo "[4/23] 이미 설치됨, 스킵"
fi

# 5. Powerlevel10k 설치
echo "[5/23] Powerlevel10k 설치..."
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
    sudo -u "$SUDO_USER" HOME="$HOME" git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
    echo "[5/23] 완료"
else
    echo "[5/23] 이미 설치됨, 스킵"
fi

# 6. 심볼릭 링크 생성
echo "[6/23] 심볼릭 링크 생성..."

mkdir -p ~/.config/kitty

ln -sf "$UBUNTU_DIR/.zshrc.ubuntu" ~/.zshrc
echo "  ~/.zshrc 완료"

ln -sf "$UBUNTU_DIR/kitty.conf.linux" ~/.config/kitty/kitty.conf
echo "  ~/.config/kitty/kitty.conf 완료"

# k9s (Linux 설정 경로: ~/.config/k9s) - config.yaml과 Catppuccin Latte 스킨
mkdir -p ~/.config/k9s/skins
ln -sf "$REPO_DIR/k9s/config.yaml" ~/.config/k9s/config.yaml
ln -sf "$REPO_DIR/k9s/skins/catppuccin-latte.yaml" ~/.config/k9s/skins/catppuccin-latte.yaml
echo "  ~/.config/k9s 완료"
echo "[6/23] 완료"

# 7. Neovim 설정 링크
echo "[7/23] Neovim 설정 링크 생성..."
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim_backup_"$(date +%Y%m%d_%H%M%S)"
    echo "  기존 nvim 설정 백업 완료"
fi
mkdir -p ~/.config/nvim/ftplugin

ln -sf "$REPO_DIR/init.lua" ~/.config/nvim/init.lua
ln -sf "$REPO_DIR/lua" ~/.config/nvim/lua
ln -sf "$REPO_DIR/lazy-lock.json" ~/.config/nvim/lazy-lock.json
ln -sf "$REPO_DIR/ftplugin/java.lua" ~/.config/nvim/ftplugin/java.lua
ln -sf "$REPO_DIR/ftplugin/kotlin.lua" ~/.config/nvim/ftplugin/kotlin.lua
echo "[7/23] 완료"

# 8. NVM 설치
echo "[8/23] NVM 설치..."
if [ ! -d "$HOME/.nvm" ]; then
    sudo -u "$SUDO_USER" HOME="$HOME" bash -c "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
    echo "[8/23] 완료"
else
    echo "[8/23] 이미 설치됨, 스킵"
fi

# uv 설치 (공식 설치 스크립트, ~/.local/bin/uv) - 실제 유저 권한으로 설치
echo "uv 설치..."
if [ ! -x "$HOME/.local/bin/uv" ]; then
    sudo -u "$SUDO_USER" HOME="$HOME" bash -c "curl -LsSf https://astral.sh/uv/install.sh | sh"
else
    echo "  uv 이미 설치됨, 스킵"
fi

# 9. Node LTS 및 npm 패키지
echo "[9/23] Node LTS 및 npm 패키지 설치..."
sudo -u "$SUDO_USER" HOME="$HOME" bash -c "
    export NVM_DIR=\"$HOME/.nvm\"
    source \"\$NVM_DIR/nvm.sh\"
    nvm install --lts
    npm install -g @fsouza/prettierd @mdx-js/language-server tree-sitter-cli
"
echo "[9/23] 완료"

# 10. SDKMAN 및 Java (jdtls 런타임: JDK 25 기본 + 21, 마지막 설치 버전이 기본값)
echo "[10/23] SDKMAN 및 Java 25 · 21 설치..."
if [ ! -d "$HOME/.sdkman" ]; then
    sudo -u "$SUDO_USER" HOME="$HOME" bash -c "curl -s 'https://get.sdkman.io' | bash"
fi
sudo -u "$SUDO_USER" HOME="$HOME" bash -c "
    source \"$HOME/.sdkman/bin/sdkman-init.sh\"
    export sdkman_auto_answer=true
    for JAVA_ID in 21.0.11-oracle 25.0.3-oracle; do
        sdk install java \"\$JAVA_ID\" || echo \"  Java \$JAVA_ID 이미 설치됨\"
    done
"
echo "[10/23] 완료"

# 11. Rust (rustup stable + rustfmt · clippy · rust-analyzer · rust-src, cargo-nextest · cargo-edit)
# 링커(cc)는 1단계의 build-essential이 제공한다. ~/.rustup, ~/.cargo가 유저 홈에 생기도록 실제 유저로 실행
echo "[11/23] Rust 설치..."
sudo -u "$SUDO_USER" HOME="$HOME" bash "$REPO_DIR/setup-rust.sh"
echo "[11/23] 완료"

# 12. keyd
echo "[12/23] keyd 설치 및 설정..."
if ! command -v keyd &>/dev/null; then
    sudo apt install -y keyd 2>/dev/null || {
        git clone https://github.com/rvaiya/keyd /tmp/keyd
        cd /tmp/keyd && make && sudo make install
        cd "$UBUNTU_DIR"
    }
fi
sudo mkdir -p /etc/keyd
sudo ln -sf "$UBUNTU_DIR/keyd/default.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
echo "[12/23] 완료"

# 13. kubecolor
echo "[13/23] kubecolor 설치..."
if ! command -v kubecolor &>/dev/null; then
    KUBECOLOR_DEB_VERSION=$(wget -q -O- https://kubecolor.github.io/packages/deb/version)
    KUBECOLOR_ARCH=$(dpkg --print-architecture)
    wget -O /tmp/kubecolor.deb \
        "https://kubecolor.github.io/packages/deb/pool/main/k/kubecolor/kubecolor_${KUBECOLOR_DEB_VERSION}_${KUBECOLOR_ARCH}.deb"
    sudo dpkg -i /tmp/kubecolor.deb
    echo "[13/23] 완료"
else
    echo "[13/23] 이미 설치됨, 스킵"
fi

# 14. lazygit
echo "[14/23] lazygit 설치..."
if ! command -v lazygit &>/dev/null; then
    LAZYGIT_VERSION=$(curl -sf https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
    if [ -n "$LAZYGIT_VERSION" ]; then
        curl -fLo /tmp/lazygit.tar.gz \
            "https://github.com/jesseduffield/lazygit/releases/download/${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION#v}_Linux_x86_64.tar.gz"
        tar -xzf /tmp/lazygit.tar.gz -C ~/.local/bin lazygit
        echo "[14/23] 완료"
    else
        echo "[14/23] Warning: 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
else
    echo "[14/23] 이미 설치됨, 스킵"
fi

# Docker Engine - Docker 공식 apt 저장소 등록 후 설치, 실제 유저를 docker 그룹에 추가 (sudo 없이 사용)
echo "Docker Engine 설치..."
if ! command -v docker &>/dev/null; then
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
        sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$SUDO_USER"
    sudo systemctl enable --now docker
    echo "  Docker Engine 설치 완료 (docker 그룹 적용은 재로그인 필요)"
else
    echo "  Docker 이미 설치됨, 스킵"
fi

# kind (Kubernetes in Docker) - 공식 바이너리를 /usr/local/bin에 설치 (Docker 필요)
echo "kind 설치..."
if ! command -v kind &>/dev/null; then
    KIND_VERSION=$(curl -sf https://api.github.com/repos/kubernetes-sigs/kind/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
    if [ -n "$KIND_VERSION" ]; then
        curl -fLo /tmp/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-$(dpkg --print-architecture)"
        sudo install -m 0755 /tmp/kind /usr/local/bin/kind
        rm -f /tmp/kind
        echo "  kind 설치 완료"
    else
        echo "  Warning: kind 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
else
    echo "  kind 이미 설치됨, 스킵"
fi

# Orca (AI 코딩 에이전트 오케스트레이션 IDE) - GitHub 릴리스의 .deb 설치 (amd64/arm64), 앱 내 자동 업데이트
echo "Orca 설치..."
if ! dpkg -s orca-ide &>/dev/null; then
    ORCA_VERSION=$(curl -sf https://api.github.com/repos/stablyai/orca/releases/latest | grep '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')
    if [ -n "$ORCA_VERSION" ]; then
        ORCA_DEB="/tmp/orca-ide_${ORCA_VERSION}_$(dpkg --print-architecture).deb"
        curl -fLo "$ORCA_DEB" "https://github.com/stablyai/orca/releases/download/v${ORCA_VERSION}/$(basename "$ORCA_DEB")"
        sudo apt-get install -y "$ORCA_DEB"
        rm -f "$ORCA_DEB"
        echo "  Orca ${ORCA_VERSION} 설치 완료"
    else
        echo "  Warning: Orca 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
else
    echo "  Orca 이미 설치됨, 스킵"
fi

echo "draw.io 설치..."
if ! dpkg -s draw.io &>/dev/null; then
    DRAWIO_VERSION=$(curl -sf https://api.github.com/repos/jgraph/drawio-desktop/releases/latest | grep '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')
    if [[ "$DRAWIO_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        # root 로 설치하므로 예측 가능한 /tmp 경로 대신 전용 임시 디렉터리에 받고, 릴리스의 SHA256 으로 검증
        DRAWIO_URL="https://github.com/jgraph/drawio-desktop/releases/download/v${DRAWIO_VERSION}"
        DRAWIO_FILE="drawio-$(dpkg --print-architecture)-${DRAWIO_VERSION}.deb"
        DRAWIO_TMP=$(mktemp -d)
        if curl -fLo "$DRAWIO_TMP/$DRAWIO_FILE" "$DRAWIO_URL/$DRAWIO_FILE" \
            && curl -fsSL "$DRAWIO_URL/Files-SHA256-Hashes.txt" | grep " ${DRAWIO_FILE}\$" > "$DRAWIO_TMP/SHA256SUMS" \
            && (cd "$DRAWIO_TMP" && sha256sum -c SHA256SUMS); then
            sudo apt-get install -y "$DRAWIO_TMP/$DRAWIO_FILE"
            echo "  draw.io ${DRAWIO_VERSION} 설치 완료"
        else
            echo "  Warning: draw.io 다운로드 또는 SHA256 검증 실패. 수동 설치 필요."
        fi
        rm -rf "$DRAWIO_TMP"
    else
        echo "  Warning: draw.io 버전을 가져오지 못했습니다. 수동 설치 필요."
    fi
else
    echo "  draw.io 이미 설치됨, 스킵"
fi

# 15. kubectl krew 및 플러그인 설치
echo "[15/23] kubectl krew 및 플러그인 설치..."
if ! kubectl krew version &>/dev/null; then
    sudo -u "$SUDO_USER" HOME="$HOME" bash -c '
        set -e
        cd "$(mktemp -d)"
        OS="$(uname | tr "[:upper:]" "[:lower:]")"
        ARCH="$(uname -m | sed -e "s/x86_64/amd64/" -e "s/arm.*$/arm/" -e "s/aarch64$/arm64/")"
        KREW_VERSION=$(curl -sf https://api.github.com/repos/kubernetes-sigs/krew/releases/latest | grep "\"tag_name\"" | cut -d"\"" -f4)
        curl -fLo krew.tar.gz "https://github.com/kubernetes-sigs/krew/releases/download/${KREW_VERSION}/krew-${OS}_${ARCH}.tar.gz"
        tar -xzf krew.tar.gz
        ./krew-"${OS}_${ARCH}" install krew
    '
fi
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
kubectl krew install ctx ns 2>/dev/null || true
echo "[15/23] 완료"


# 16. Neovim 플러그인 (LSP 서버는 mason-lspconfig가 nvim 시작 시 자동 설치)
echo "[16/23] Neovim 플러그인 설치..."
sudo -u "$SUDO_USER" HOME="$HOME" nvim --headless +"Lazy! restore" \
    +"MasonInstall java-debug-adapter java-test" \
    +qa
echo "[16/23] 완료"

# 17. Claude Code
echo "[17/23] Claude Code 설치..."
sudo -u "$SUDO_USER" HOME="$HOME" bash -c "
    export NVM_DIR=\"$HOME/.nvm\"
    source \"\$NVM_DIR/nvm.sh\"
    npm install -g @anthropic-ai/claude-code
"
echo "[17/23] 완료"

# ECC (Claude Code 플러그인, 글로벌 설치 + standard 훅) 및 rules(common/java/kotlin/python)
echo "ECC 설치..."
ECC_VERSION=2.2.3
sudo -u "$SUDO_USER" HOME="$HOME" bash -c "
    export NVM_DIR=\"$HOME/.nvm\"
    source \"\$NVM_DIR/nvm.sh\"
    npx -y ecc-universal@${ECC_VERSION} setup --mode claude-plugin --scope user --hooks standard --yes
    ECC_SRC=\$(mktemp -d)
    git clone -q --depth 1 --branch v${ECC_VERSION} https://github.com/affaan-m/ECC.git \"\$ECC_SRC\" && {
        mkdir -p \"$HOME/.claude/rules/ecc\"
        cp -R \"\$ECC_SRC\"/rules/{common,java,kotlin,python} \"$HOME/.claude/rules/ecc/\"
    }
    rm -rf \"\$ECC_SRC\"
" || echo "  Warning: ECC 설치 실패. 수동 설치 필요."

# 18. Codex CLI
echo "[18/23] Codex CLI 설치..."
sudo -u "$SUDO_USER" HOME="$HOME" bash -c "
    export NVM_DIR=\"$HOME/.nvm\"
    source \"\$NVM_DIR/nvm.sh\"
    npm install -g @openai/codex
"
echo "[18/23] 완료"

# 19. 기본 쉘을 zsh로 변경
echo "[19/23] 기본 쉘을 zsh로 변경..."
chsh -s "$(which zsh)" "$SUDO_USER"
echo "[19/23] 완료"

# 20. GNOME 창 타일링 단축키 설정 (mac Rectangle의 ctrl+option+h/j/k/l 대응)
echo "[20/23] GNOME 창 타일링 단축키 설정..."
USER_ID=$(id -u "$SUDO_USER")
GSETTINGS_USER="sudo -u $SUDO_USER DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$USER_ID/bus"
if [ -S "/run/user/$USER_ID/bus" ]; then
    $GSETTINGS_USER gnome-extensions enable tiling-assistant@ubuntu.com 2>/dev/null || true
    $GSETTINGS_USER gsettings set org.gnome.shell.extensions.tiling-assistant tile-left-half "['<Super>Left','<Super>KP_4','<Control><Alt>h']"
    $GSETTINGS_USER gsettings set org.gnome.shell.extensions.tiling-assistant tile-right-half "['<Super>Right','<Super>KP_6','<Control><Alt>l']"
    $GSETTINGS_USER gsettings set org.gnome.shell.extensions.tiling-assistant tile-top-half "['<Super>KP_8','<Control><Alt>k']"
    $GSETTINGS_USER gsettings set org.gnome.shell.extensions.tiling-assistant tile-bottom-half "['<Super>KP_2','<Control><Alt>j']"
    $GSETTINGS_USER gsettings set org.gnome.shell.extensions.tiling-assistant tile-maximize "['<Super>Up','<Super>KP_5','<Control><Alt>Return']"
    $GSETTINGS_USER gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-left "['<Super><Shift>Left','<Control><Alt>Left']"
    $GSETTINGS_USER gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-right "['<Super><Shift>Right','<Control><Alt>Right']"
    # 워크스페이스 전환 기본값이 Ctrl+Alt+Left/Right를 선점하고 있어 모니터 이동과 충돌 → 제거
    $GSETTINGS_USER gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-left "['<Super>Page_Up','<Super>KP_Prior','<Super><Alt>Left']"
    $GSETTINGS_USER gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-right "['<Super>Page_Down','<Super>KP_Next','<Super><Alt>Right']"
    echo "[20/23] 완료"
else
    echo "[20/23] 건너뜀: GNOME 세션 없음 (로그인 후 아래 명령을 수동 실행하세요)"
    echo "  gsettings set org.gnome.shell.extensions.tiling-assistant tile-left-half \"['<Super>Left','<Super>KP_4','<Control><Alt>h']\""
    echo "  gsettings set org.gnome.shell.extensions.tiling-assistant tile-right-half \"['<Super>Right','<Super>KP_6','<Control><Alt>l']\""
    echo "  gsettings set org.gnome.shell.extensions.tiling-assistant tile-top-half \"['<Super>KP_8','<Control><Alt>k']\""
    echo "  gsettings set org.gnome.shell.extensions.tiling-assistant tile-bottom-half \"['<Super>KP_2','<Control><Alt>j']\""
    echo "  gsettings set org.gnome.shell.extensions.tiling-assistant tile-maximize \"['<Super>Up','<Super>KP_5','<Control><Alt>Return']\""
    echo "  gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-left \"['<Super>Page_Up','<Super>KP_Prior','<Super><Alt>Left']\""
    echo "  gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-right \"['<Super>Page_Down','<Super>KP_Next','<Super><Alt>Right']\""
    echo "  gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-left \"['<Super><Shift>Left','<Control><Alt>Left']\""
    echo "  gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-right \"['<Super><Shift>Right','<Control><Alt>Right']\""
fi

# 21. Clipboard Indicator (클립보드 히스토리) 확장 설치
# 주의: gnome-extensions install 로 파일을 넣어도 실행 중인 GNOME Shell 프로세스는
#       즉시 인식하지 못함 (Wayland는 셸만 재시작 불가) → 로그아웃/로그인 후 활성화됨
echo "[21/23] Clipboard Indicator 확장 설치..."
CLIPBOARD_INDICATOR_UUID="clipboard-indicator@tudmotu.com"
CLIPBOARD_INDICATOR_DIR="$HOME/.local/share/gnome-shell/extensions/$CLIPBOARD_INDICATOR_UUID"
if [ ! -d "$CLIPBOARD_INDICATOR_DIR" ]; then
    SHELL_VERSION=$(gnome-shell --version 2>/dev/null | grep -oP '[0-9]+(\.[0-9]+)?' | head -1)
    DOWNLOAD_PATH=$(curl -sf "https://extensions.gnome.org/extension-info/?pk=779&shell_version=${SHELL_VERSION:-46}" \
        | python3 -c "import json,sys; print(json.load(sys.stdin).get('download_url',''))" 2>/dev/null || true)
    if [ -n "$DOWNLOAD_PATH" ]; then
        curl -fsSL -o /tmp/clipboard-indicator.zip "https://extensions.gnome.org${DOWNLOAD_PATH}"
        sudo -u "$SUDO_USER" HOME="$HOME" gnome-extensions install --force /tmp/clipboard-indicator.zip
        echo "  설치 완료 (신규 설치 시 로그아웃/로그인 후 GNOME Shell이 인식합니다)"
    else
        echo "  Warning: 다운로드 URL을 가져오지 못했습니다. 수동 설치 필요 (extensions.gnome.org/extension/779)"
    fi
else
    echo "  이미 설치됨, 스킵"
fi
if [ -S "/run/user/$USER_ID/bus" ]; then
    $GSETTINGS_USER gnome-extensions enable "$CLIPBOARD_INDICATOR_UUID" 2>/dev/null || true
fi
echo "[21/23] 완료"

# 22. Mission Center (GUI 시스템 리소스 모니터, AMD GPU 사용률 표시 지원)
echo "[22/23] Mission Center 설치..."
if ! snap list mission-center &>/dev/null; then
    sudo snap install mission-center
    echo "[22/23] 완료"
else
    echo "[22/23] 이미 설치됨, 스킵"
fi

# 23. fcitx5 한글 입력기
echo "[23/23] fcitx5 한글 입력기 설치 및 설정..."
apt install -y \
    fcitx5 fcitx5-hangul fcitx5-configtool \
    fcitx5-frontend-gtk2 fcitx5-frontend-gtk3 fcitx5-frontend-gtk4 fcitx5-frontend-qt5

# /etc/environment 에 IM 환경변수 추가 (중복 방지)
for var in "GTK_IM_MODULE=fcitx" "QT_IM_MODULE=fcitx" "XMODIFIERS=@im=fcitx"; do
    key="${var%%=*}"
    if grep -q "^${key}=" /etc/environment; then
        sed -i "s|^${key}=.*|${var}|" /etc/environment
        echo "  ${key} 업데이트"
    else
        echo "$var" >> /etc/environment
        echo "  ${key} 추가"
    fi
done

# fcitx5를 기본 입력기로 설정
sudo -u "$SUDO_USER" HOME="$HOME" im-config -n fcitx5 2>/dev/null || true
echo "[23/23] 완료 (로그아웃 후 fcitx5 설정에서 Hangul 입력기 추가 필요)"

# Git alias 설정 (list-gone / prune-gone) - 실제 유저 ~/.gitconfig 에 적용
echo "Git alias 설정..."
sudo -u "$SUDO_USER" HOME="$HOME" bash "$REPO_DIR/setup-git-aliases.sh"

# 소유권 복구 (sudo로 생성된 root 소유 파일을 실제 유저 소유로 일괄 변경)
echo "파일 소유권 복구 중..."
find "$HOME" -user root -exec chown "$SUDO_USER:$SUDO_USER" {} + 2>/dev/null || true
echo "소유권 복구 완료"

echo ""
echo "=========================================="
echo "  Setup 완료!"
echo "=========================================="
echo "- keyd 설정: /etc/keyd/default.conf"
echo "- 한/영 전환: fcitx5 설정 → Input Method → Hangul 추가, keyd default.conf 의 F13 을 fcitx5 에서 한영 전환으로 등록"
echo "- 로컬 LLM: sudo bash ubuntu/ollama-install.sh 후 ollama-up → ollama pull <모델>, 종료는 ollama-down, 모델은 ~/.zshrc.local 의 LLM_MODEL 로 지정"
echo "- 터미널을 재시작해 주세요."
echo ""
