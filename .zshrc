# 1. Homebrew 빈(bin) 폴더를 PATH 최상단에 배치 (최신 Bash 및 도구 우선순위)
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

# 2. Oh My Zsh 경로 설정
export ZSH="$HOME/.oh-my-zsh"

# 3. Powerlevel10k 인스턴트 프롬프트
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ZSH 테마 및 플러그인 설정
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
  git
  fzf
)

source $ZSH/oh-my-zsh.sh

# 언어 설정
export LANG=ko_KR.UTF-8
export LC_ALL=ko_KR.UTF-8

# 환경 변수 및 경로 추가
export PATH=$PATH:/opt/homebrew/opt/postgresql@12/bin
export PATH="/opt/homebrew/opt/awscli/bin:$PATH"
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# OpenSSL 설정
export LDFLAGS="-L/opt/homebrew/opt/openssl/lib"
export CPPFLAGS="-I/opt/homebrew/opt/openssl/include"

# NVM 설정
source $(brew --prefix nvm)/nvm.sh

# Krew 및 기타 도구
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
export KUBECTL_CONTEXT=null
export BAT_THEME="OneHalfLight"
export PYTHONUNBUFFERED=true
TFENV_ARCH=arm64
source <(kubectl completion zsh)

# RVM 설정 (PATH 변경의 마지막 쯤에 위치)
export PATH="$PATH:$HOME/.rvm/bin"

# 별칭(Alias) 설정
alias sso='aws sso login'
alias awsp="source _awsp"
alias kubectl="kubecolor"
alias k="kubecolor"
alias ktx="kubectl ctx"
alias kns="kubectl ns"

# 4. SDKMAN 설정 (최하단에 배치하여 PATH 우선순위 확보)
export SDKMAN_DIR="$HOME/.sdkman"
# SDKMAN 자동 환경 설정 (.sdkmanrc 감지) - 반드시 source 전에 선언 필요
export sdkman_auto_answer=true
export sdkman_auto_env=true
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh" > /dev/null 2>&1

# Powerlevel10k 커스텀 프롬프트 로드
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# OneCLI
export PATH="/Users/jin/.local/bin:$PATH"


# 머신별 비공개 설정 (레포에 커밋하지 않음): OLLAMA_URL, LLM_MODEL 등
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Ollama(Anthropic 호환 API)로 Claude Code를 로컬 모델로 실행
# - OLLAMA_URL: Ollama 서버 주소 (기본 localhost, Mac에서는 Meshnet으로 Ubuntu 서버 지정)
# - LLM_MODEL : Ollama 모델 태그 (기본 gpt-oss:20b)
# 환경변수는 이 claude 실행에만 적용되어 일반 claude 세션에 영향을 주지 않는다.
llm() {
    ANTHROPIC_BASE_URL="${OLLAMA_URL:-http://localhost:11434}" \
    ANTHROPIC_AUTH_TOKEN=ollama \
    ANTHROPIC_API_KEY= \
    CLAUDE_CODE_ATTRIBUTION_HEADER=0 \
        claude --model "${LLM_MODEL:-gpt-oss:20b}" "$@"
}

# bun completions
[ -s "/Users/jin/.bun/_bun" ] && source "/Users/jin/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
