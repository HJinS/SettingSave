#!/usr/bin/env bash
# setup-rust.sh
# Rust 개발 환경: rustup(stable) + 컴포넌트 + cargo 도구. macOS · Ubuntu 설치 스크립트가 함께 쓴다.
# 다시 실행해도 안전하다 (설치된 것은 건너뛰고, 빠진 컴포넌트 · 도구만 채운다).
# Ubuntu에서는 root가 아니라 실제 유저로 실행해야 한다 (~/.rustup, ~/.cargo가 유저 홈에 생김).
set -euo pipefail

# rust-analyzer는 Mason이 아니라 rustup 컴포넌트로 설치한다 (툴체인 버전과 맞추기 위해)
RUST_COMPONENTS=(rustfmt clippy rust-analyzer rust-src)

# cargo 도구는 최소한만 둔다
#   cargo-nextest: 병렬 실행 · 테스트별 출력이 깔끔한 테스트 러너 (cargo nextest run)
#   cargo-edit   : cargo upgrade로 Cargo.toml 의존성 버전 올리기 (add/remove는 cargo 내장)
CARGO_TOOLS=(cargo-nextest cargo-edit)

CARGO_ENV="$HOME/.cargo/env"

# 셸 설정(.zshrc)은 저장소가 관리하므로 rustup이 고치지 않게 --no-modify-path로 설치한다.
# PATH는 .zshrc / ubuntu/.zshrc.ubuntu에서 ~/.cargo/env를 source해 잡는다.
if ! command -v rustup &>/dev/null && [ ! -x "$HOME/.cargo/bin/rustup" ]; then
    echo "Installing rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
        | sh -s -- -y --no-modify-path --profile minimal --default-toolchain stable
fi

# shellcheck source=/dev/null
source "$CARGO_ENV"

rustup toolchain install stable --profile minimal
rustup default stable
rustup component add --toolchain stable "${RUST_COMPONENTS[@]}"

# pipefail에서 grep -q가 일찍 끝나 SIGPIPE로 오판하지 않도록 목록을 먼저 받아 둔다
INSTALLED_TOOLS=$(cargo install --list)
for tool in "${CARGO_TOOLS[@]}"; do
    if grep -q "^${tool} " <<<"$INSTALLED_TOOLS"; then
        echo "  ${tool} 이미 설치됨, 스킵"
    else
        cargo install --locked "$tool"
    fi
done

echo "✅ Rust 설치 완료: $(rustc --version)"
