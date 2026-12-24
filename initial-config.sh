#!/bin/bash

# =========================================================================
# =  SettingSave: Neovim & Java Development Environment Setup Script      =
# =========================================================================

# 1. 패키지 매니저 및 기본 도구 설치 (Homebrew)
echo "Installing base packages..."
brew install git zsh neovim awscli kubectl kubecolor k9s vim nvm fzf krew openssl node bash bat kind
brew install ripgrep fd stylua lazygit tree-sitter tree-sitter-cli gh uv

# 2. GUI 애플리케이션 설치
brew install --cask kitty font-noto-nerd-font font-0xproto-nerd-font font-d2coding-nerd-font karabiner-elements raycast obsidian drawio
brew install --cask google-gemini claude claude-code codex docker antigravity-cli visual-studio-code stablyai/orca/orca

# 3. Oh My Zsh 설치
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 4. 설정 디렉토리 생성
mkdir -p ~/.config/kitty ~/.config/karabiner ~/.config/obsidian/snippets ~/.config/lazygit

# 5. 설정 파일 심볼릭 링크 생성 (강제 적용)
echo "Creating symbolic links..."
ln -sf "$(pwd)/.zshrc" ~/.zshrc
ln -sf "$(pwd)/karabiner.json" ~/.config/karabiner/karabiner.json
ln -sf "$(pwd)/kitty.conf" ~/.config/kitty/kitty.conf
ln -sf "$(pwd)/obsidian-font-setting.css" ~/.config/obsidian/snippets/obsidian-font-setting.css
ln -sf "$(pwd)/lazygit.yml" ~/.config/lazygit/config.yml

# k9s (macOS 설정 경로: ~/Library/Application Support/k9s) - config.yaml과 Catppuccin Latte 스킨
K9S_DIR="$HOME/Library/Application Support/k9s"
mkdir -p "$K9S_DIR/skins"
ln -sf "$(pwd)/k9s/config.yaml" "$K9S_DIR/config.yaml"
ln -sf "$(pwd)/k9s/skins/catppuccin-latte.yaml" "$K9S_DIR/skins/catppuccin-latte.yaml"

# 6. Neovim 설정 링크
# 기존 nvim 설정 디렉토리가 있으면 백업 후 재생성
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim_backup_"$(date +%Y%m%d_%H%M%S)"
fi
mkdir -p ~/.config/nvim/ftplugin

ln -sf "$(pwd)/init.lua" ~/.config/nvim/init.lua
ln -sf "$(pwd)/lua" ~/.config/nvim/lua
ln -sf "$(pwd)/lazy-lock.json" ~/.config/nvim/lazy-lock.json
ln -sf "$(pwd)/ftplugin/java.lua" ~/.config/nvim/ftplugin/java.lua
ln -sf "$(pwd)/ftplugin/kotlin.lua" ~/.config/nvim/ftplugin/kotlin.lua

# 7. 런타임 및 프로바이더 설치
echo "Installing runtimes and providers..."
brew install powerlevel10k
# Neovim Node/Python provider는 쓰지 않으므로(options.lua에서 비활성화) neovim npm / pynvim은 설치하지 않음
npm install -g @fsouza/prettierd @mdx-js/language-server

# 8. SDKMAN 설치 및 Java 설정 (jdtls 런타임: JDK 25 기본 + 21)
source "$HOME/.sdkman/bin/sdkman-init.sh" || {
    echo "Installing SDKMAN..."
    HB_BASH=$(brew --prefix)/bin/bash
    curl -s "https://get.sdkman.io" | $HB_BASH
    source "$HOME/.sdkman/bin/sdkman-init.sh"
}

# coding.lua가 SDKMAN에서 메이저 버전별 최신 JDK를 찾으므로 배포판 · 패치 버전은 바뀌어도 됨
# 마지막에 설치한 버전이 기본값이 되도록 21 → 25 순서로 설치
export sdkman_auto_answer=true
for JAVA_ID in 21.0.11-oracle 25.0.3-oracle; do
    sdk install java "$JAVA_ID" || echo "Java $JAVA_ID already installed or failed to install."
done

# 9. Rust (rustup stable + rustfmt · clippy · rust-analyzer · rust-src, cargo-nextest · cargo-edit)
bash "$(pwd)/setup-rust.sh"

# 10. Neovim 플러그인 설치 (Headless)
# LSP 서버는 mason-lspconfig ensure_installed가 nvim 시작 시 자동 설치 (lua/plugins/coding.lua)
echo "Setting up Neovim plugins..."
nvim --headless +"Lazy! restore" \
    +"MasonInstall java-debug-adapter java-test" \
    +qa

# 11. 마무리
kubectl krew install ctx ns

# 12. Raycast 설정 가져오기 (창 관리/클립보드 히스토리 등)
# Raycast 설정은 CLI로 적용할 수 없어서, 저장소에 raycast.rayconfig(Raycast > Settings > Advanced > Export)가
# 있으면 열어서 Import 창까지만 띄운다. (export 시 정한 비밀번호 입력 필요)
if [ -f "$(pwd)/raycast.rayconfig" ]; then
    echo "Opening Raycast config import..."
    open "$(pwd)/raycast.rayconfig"
fi

# 13. ECC (Claude Code 플러그인, 글로벌 설치 + standard 훅) 및 rules(common/java/kotlin/python)
ECC_VERSION=2.2.3
echo "Installing ECC ${ECC_VERSION}..."
npx -y ecc-universal@${ECC_VERSION} setup --mode claude-plugin --scope user --hooks standard --yes
ECC_SRC=$(mktemp -d)
git clone -q --depth 1 --branch v${ECC_VERSION} https://github.com/affaan-m/ECC.git "$ECC_SRC" && {
    mkdir -p ~/.claude/rules/ecc
    cp -R "$ECC_SRC"/rules/{common,java,kotlin,python} ~/.claude/rules/ecc/
}
rm -rf "$ECC_SRC"

# 14. Git alias 설정 (list-gone / prune-gone)
bash "$(pwd)/setup-git-aliases.sh"

# 15. VS Code Rust 확장 (rust-analyzer). 디버거 확장 vadimcn.vscode-lldb와 함께 설치
code --install-extension rust-lang.rust-analyzer
code --install-extension vadimcn.vscode-lldb

echo "Setup complete! JDK 25 (default) + 21 installed for jdtls. Please restart your terminal."

