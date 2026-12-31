# 🛠️ SettingSave

macOS · Ubuntu 개발 환경을 한 번에 재현하는 개인 dotfiles 저장소입니다.
**Neovim + Kitty**를 중심으로 **Java · Kotlin · Python** 백엔드 개발에 맞춰져 있고, **Rust**도 지원합니다.

- 📖 [전체 단축키 목록](docs/KEYMAPS.md)
- 🤖 [AI 에이전트용 작업 규칙](AGENTS.md)

---

## 📦 무엇이 들어 있나

| 영역 | 구성 |
| --- | --- |
| **에디터** | Neovim (lazy.nvim) · 내장 LSP + Mason · blink.cmp · conform.nvim · nvim-dap · Treesitter |
| **터미널 · 셸** | Kitty · zsh (Oh My Zsh + Powerlevel10k) |
| **Git** | lazygit · Diffview · gitsigns · git-conflict · `git list-gone` / `prune-gone` alias |
| **Rust** | rustup (stable) · rustfmt · clippy · rust-analyzer · rust-src · cargo-nextest · cargo-edit |
| **Kubernetes** | kubectl (kubecolor) · krew (ctx, ns) · k9s (Catppuccin Latte) · kind |
| **AI** | Claude Code · agy (Neovim 분할 터미널) · Codex CLI · Ollama 로컬 LLM (`llm` 셸 함수, Mac → Meshnet → Ubuntu) |
| **macOS 앱** | Karabiner-Elements · Raycast · Obsidian · draw.io · Docker · Orca |
| **Ubuntu 전용** | keyd · Docker Engine · draw.io · ROCm (AMD GPU) · Ollama · fcitx5 한글 입력 · GNOME 창 타일링 |

## 🚀 설치

설치 스크립트는 도구를 설치한 뒤 이 저장소의 설정 파일을 `~/.config/...`로 **심볼릭 링크**합니다.
저장소 파일을 고치면 실제 환경에 바로 반영됩니다.

**macOS** (Homebrew 필요, 저장소 루트에서 실행)

```bash
./initial-config.sh
```

**Ubuntu**

```bash
sudo bash ubuntu/initial-config.sh
```

첫 실행 뒤 Neovim을 열면 Mason이 LSP 서버(jdtls, pyright, ruff, yamlls 등)와 kotlin-lsp를 자동으로 설치합니다.

## 📁 구조

```text
.
├── init.lua                 # Neovim 진입점
├── lua/
│   ├── config/              # 옵션 · 전역 키맵 · lazy 부트스트랩 · 포매터 자동 선택
│   └── plugins/             # coding(LSP·포맷·DAP) · editor · ui · nvim-tree
├── ftplugin/                # Java · Kotlin 전용 설정 (Gradle 빌드 ↔ quickfix)
├── docs/KEYMAPS.md          # 전체 단축키 목록
├── initial-config.sh        # macOS 설치
├── setup-rust.sh            # Rust 툴체인 · cargo 도구 (macOS · Ubuntu 공통)
├── ubuntu/                  # Ubuntu 설치 · 드라이버 · 리눅스용 설정
├── kitty.conf  .zshrc  lazygit.yml  k9s/  karabiner.json  raycast.rayconfig
└── backup/                  # 예전 설정 보관 (사용 안 함)
```

---

## ⌨️ 자주 쓰는 단축키

`<leader>`는 **Space**입니다. 하루 작업 흐름 순서로 정리했고, 나머지는 [전체 목록](docs/KEYMAPS.md)에 있습니다.

### 1. 프로젝트 열고 파일 찾기

| 키 | 동작 |
| --- | --- |
| `:PR` | 프로젝트 목록에서 열기 |
| `<C-p>` | 파일 이름으로 찾기 |
| `<C-f>` | 프로젝트 전체 텍스트 검색 |
| `<C-e>` | 최근 파일 |
| `<C-t>` | 왼쪽 파일 트리 토글 |
| `-` | 현재 폴더를 버퍼로 열기 (파일명 수정 · 이동을 텍스트 편집처럼) |

### 2. 코드 읽기

| 키 | 동작 |
| --- | --- |
| `gd` / `gi` / `gr` | 정의 / 구현체 / 참조 |
| `K` | 문서 · 타입 팝업 |
| `]f` `[f` · `]c` `[c` | 다음 · 이전 함수 / 클래스로 이동 |
| `s` | 화면 안 원하는 위치로 바로 점프 |
| `<S-h>` / `<S-l>` | 이전 / 다음 버퍼 |
| `Q` | 현재 버퍼 닫기 (창 배치 유지) |
| `<C-h/j/k/l>` | 왼쪽 / 아래 / 위 / 오른쪽 창으로 이동 |
| `<C-o>` | `gd` 등으로 이동한 뒤 원래 위치로 돌아오기 |

### 3. 수정하고 정리하기

| 키 | 동작 |
| --- | --- |
| `<leader>rn` | 이름 변경 (프로젝트 전체) |
| `<leader>ca` | 코드 액션 (import 추가, 퀵픽스 등) |
| `<leader>co` | import 정리 |
| `<leader>f` | 포맷 (저장할 때도 자동, Kotlin 제외) |
| `vaf` / `dif` | 함수 전체 선택 / 함수 본문 삭제 |
| `gcc` / `gbc` | 줄 주석 / 블록 주석 토글 (Visual에서는 `gc` / `gb`) |
| `<leader>sr` | 프로젝트 전체 찾아 바꾸기 |

### 4. 빌드 · 테스트 · 에러 확인

| 키 | 동작 |
| --- | --- |
| `<leader>tr` / `<leader>tf` | 커서 위치 / 현재 파일 테스트 (Kotlin, Gradle) |
| `<leader>mc` | Kotlin 빠른 컴파일 (저장할 때도 자동 실행) |
| `[d` / `]d` | 이전 / 다음 에러 |
| `<leader>xx` | 프로젝트 전체 진단 목록 |
| `<leader>xQ` | 빌드 에러 목록 (quickfix) |

### 5. Git

| 키 | 동작 |
| --- | --- |
| `<leader>gg` | Lazygit |
| `<leader>gd` | 변경 사항 리뷰 (Diffview) |
| `<leader>gl` | 현재 줄 blame |
| `[x` / `]x` | 이전 / 다음 충돌 |
| `<leader>gco` / `<leader>gct` | 충돌 해결: Ours / Theirs |

### 6. 터미널 · AI

| 키 | 동작 |
| --- | --- |
| `<leader>al` | Claude Code 오른쪽 터미널 토글 (세션 유지) |
| `<leader>ag` | agy 오른쪽 터미널 토글 |
| `<leader>aL` / `<leader>aG` | 이전 대화 이어서 시작 (`-c`) |
| `<C-2>` | 하단 터미널 |
| `to` | 플로팅 터미널 |

---

## 🧩 언어별 지원

| 언어 | LSP | 포맷 | 그 외 |
| --- | --- | --- | --- |
| **Kotlin** | JetBrains kotlin-lsp (시작 시 자동 업데이트) | ktfmt / ktlint / LSP 중 프로젝트 설정에 맞춰 선택 | 저장 시 `compileKotlin` → quickfix, Kotest 실행 |
| **Java** | jdtls (JDK 25 · 21) | LSP | java-debug-adapter, java-test |
| **Python** | pyright + ruff | ruff 또는 black · isort (프로젝트 `.venv` 우선) | `.venv` 자동 인식, debugpy |
| **Rust** | rust-analyzer (rustup 컴포넌트, 검사는 clippy) | rustfmt | `cargo nextest run`, `cargo upgrade` |
| **YAML** | yamlls | prettierd | Kubernetes 매니페스트 스키마 자동 연결 |
| **JS · TS · JSON · HTML · CSS · Markdown** | ts_ls, jsonls, html, cssls, marksman | prettierd | MDX 지원 |

## 🖥️ 터미널 · 도구

- **zsh alias**: `k` / `kubectl` → kubecolor, `ktx` / `kns` → 컨텍스트 / 네임스페이스 전환, `sso` → `aws sso login`
- **`llm`**: Ollama의 Anthropic 호환 API로 Claude Code를 로컬 모델로 실행합니다. Ubuntu에서 Ollama를 설치하고(`sudo bash ubuntu/ollama-install.sh`) `ollama-up` / `ollama-down`으로 서빙을 켜고 끄며, Mac은 NordVPN Meshnet으로 붙습니다. 주소(`OLLAMA_URL`, 기본 `http://localhost:11434`)와 모델(`LLM_MODEL`, 기본 `gpt-oss:20b`)은 커밋하지 않는 `~/.zshrc.local`에 둡니다.
- **`ollama-up` / `ollama-down`** (Ubuntu): Ollama 서비스를 시작/중지하면서 ufw로 11434 포트를 Meshnet(`nordlynx`)에서만 허용/해제합니다. ufw가 꺼져 있었다면 `ollama-down`이 원래대로 다시 끕니다. Ollama는 부팅 시 자동 시작하지 않습니다.
- **Git alias**: `git list-gone` / `git prune-gone`은 원격에서 지워진 로컬 브랜치를 보여주거나 정리합니다.
- **Raycast**: 설치 스크립트가 `raycast.rayconfig` import 창까지 띄웁니다. 내보낼 때 정한 비밀번호가 필요합니다.

## 🩺 문제 해결

| 증상 | 해결 |
| --- | --- |
| Kotlin에서 `gd` · `gi` · `gr`가 안 됨 | kotlin-lsp 빌드 만료일 수 있습니다. `~/.local/state/nvim/lsp.log`에서 `expired`를 확인하고 nvim을 다시 시작합니다. |
| Python import를 못 찾음 | 프로젝트에서 `uv sync`로 `.venv`를 만든 뒤 `:LspRestart` |
| 키가 문서와 다르게 동작함 | `:verbose nmap <키>`로 실제 매핑과 정의 위치를 확인합니다. |
| LSP · 플러그인 상태 점검 | `:checkhealth`, `:LspInfo`, `:Mason`, `:Lazy` |

## 📄 라이선스

[MIT](LICENSE). 자유롭게 가져다 쓰셔도 됩니다.
