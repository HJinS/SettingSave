#!/bin/bash

# =========================================================================
# =  SettingSave: Neovim & Java Development Environment Setup Script      =
# =========================================================================

# 1. 패키지 매니저 및 기본 도구 설치 (Homebrew)
echo "Installing base packages..."
brew install git zsh awscli kubectl kubecolor k9s vim nvm fzf krew openssl node bash bat kind
brew install ripgrep fd stylua lazygit tree-sitter tree-sitter-cli gh uv

# 2. GUI 애플리케이션 설치
brew install --cask kitty font-noto-nerd-font font-0xproto-nerd-font karabiner-elements raycast obsidian
brew install --cask google-gemini claude claude-code docker antigravity-cli visual-studio-code stablyai/orca/orca

# 3. Oh My Zsh 설치
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 4. 설정 디렉토리 생성
mkdir -p ~/.config/kitty ~/.config/karabiner ~/.config/obsidian/snippets ~/.config/lazygit

# 5. 설정 파일 심볼릭 링크 생성 (강제 적용)
echo "Creating symbolic links..."
ln -sf $(pwd)/.zshrc ~/.zshrc
ln -sf $(pwd)/karabiner.json ~/.config/karabiner/karabiner.json
ln -sf $(pwd)/kitty.conf ~/.config/kitty/kitty.conf
ln -sf $(pwd)/obsidian-font-setting.css ~/.config/obsidian/snippets/obsidian-font-setting.css
ln -sf $(pwd)/lazygit.yml ~/.config/lazygit/config.yml

# k9s (macOS 설정 경로: ~/Library/Application Support/k9s) - config.yaml과 Catppuccin Latte 스킨
K9S_DIR="$HOME/Library/Application Support/k9s"
mkdir -p "$K9S_DIR/skins"
ln -sf "$(pwd)/k9s/config.yaml" "$K9S_DIR/config.yaml"
ln -sf "$(pwd)/k9s/skins/catppuccin-latte.yaml" "$K9S_DIR/skins/catppuccin-latte.yaml"

# 6. Neovim 설정 링크
# 기존 nvim 설정 디렉토리가 있으면 백업 후 재생성
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim_backup_$(date +%Y%m%d_%H%M%S)
fi
mkdir -p ~/.config/nvim/ftplugin

ln -sf $(pwd)/init.lua ~/.config/nvim/init.lua
ln -sf $(pwd)/lua ~/.config/nvim/lua
ln -sf $(pwd)/ftplugin/java.lua ~/.config/nvim/ftplugin/java.lua
ln -sf $(pwd)/ftplugin/kotlin.lua ~/.config/nvim/ftplugin/kotlin.lua

# 7. 런타임 및 프로바이더 설치
echo "Installing runtimes and providers..."
brew install powerlevel10k
npm install -g @fsouza/prettierd neovim @mdx-js/language-server # neovim npm 패키지 추가
pip3 install pynvim # COC Snippets 및 Python 지원을 위해 필수
# 8. SDKMAN 설치 및 자바 설정 (Java 21 권장)
source "$HOME/.sdkman/bin/sdkman-init.sh" || {
    echo "Installing SDKMAN..."
    HB_BASH=$(brew --prefix)/bin/bash
    curl -s "https://get.sdkman.io" | $HB_BASH
    source "$HOME/.sdkman/bin/sdkman-init.sh"
}

# Neovim 안정성을 위해 Java 21 강제 설치 및 설정
echo "Ensuring Java 21 is installed for Neovim (jdtls)..."
sdk install java 21.0.10-tem || echo "Java 21 already installed or failed to install."

# 9. Neovim 플러그인 및 COC 익스텐션 설치 (Headless)
echo "Setting up Neovim plugins and CoC extensions..."
# coc-kotlin, coc-java-debug 필수 포함
nvim --headless +"Lazy! sync" \
    +"CocInstall -sync coc-java coc-java-debug coc-json coc-pyright coc-kotlin coc-tsserver coc-yaml coc-html coc-css coc-git coc-snippets" \
    +"MasonInstall java-debug-adapter java-test" \
    +qa

# 10. Kotlin 및 기타 도구 추가 설치
echo "Installing Kotlin Language Server & Debugger..."
brew install kotlin-language-server
# Kotlin 빌드 지원 (:make) 및 Quickfix 연동 설정 완료 (ftplugin/kotlin.lua)
# npm install -g kotlin-debug-adapter # 필요한 경우 수동 설치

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

echo "Setup complete! Java 21 (Temurin) is set for Neovim. Please restart your terminal."

