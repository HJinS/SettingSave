# AGENTS.md

AI 에이전트(Claude Code, agy, Codex 등)가 이 저장소에서 작업할 때 따르는 규칙과 현재 구성입니다.
코드가 항상 기준이며, 이 문서와 코드가 다르면 코드를 따르고 이 문서를 고칩니다.
`CLAUDE.md`는 이 파일을 가리키는 심볼릭 링크입니다. 수정은 항상 `AGENTS.md`에서 합니다.

## 저장소 개요

macOS와 Ubuntu 개발 환경을 재현하기 위한 개인 dotfiles 저장소입니다.
Neovim과 Kitty를 중심으로, Java · Kotlin · Python 백엔드 개발에 맞춰져 있고 Rust도 지원합니다.

설치 스크립트는 도구를 설치한 뒤 저장소 파일을 `~/.config/...`로 **심볼릭 링크**합니다.
저장소 파일을 고치면 실제 환경에 바로 반영되므로, 수정은 곧 라이브 환경 변경입니다.

| 경로 | 역할 |
| --- | --- |
| `init.lua`, `lua/config/` | Neovim 진입점, 옵션, 전역 키맵, lazy.nvim 부트스트랩, 포매터 선택(`format_detect.lua`) |
| `lua/plugins/` | 플러그인 정의. `coding.lua`(LSP·자동완성·DAP·포맷), `editor.lua`(편집·탐색·Git·터미널), `ui.lua`, `nvim-tree.lua` |
| `ftplugin/` | Java · Kotlin 파일 전용 설정 (Kotlin Gradle 빌드와 quickfix 연동) |
| `initial-config.sh` | macOS 설치 스크립트 (저장소 루트에서 실행) |
| `setup-rust.sh`, `setup-git-aliases.sh` | macOS · Ubuntu 설치 스크립트가 함께 호출하는 공통 설치 (Rust 툴체인 · cargo 도구, Git alias) |
| `ubuntu/` | Ubuntu 설치 스크립트(`sudo bash ubuntu/initial-config.sh`)와 Docker · ROCm · Ollama 설치, keyd, Linux용 kitty · zsh 설정 |
| `kitty.conf`, `.zshrc`, `lazygit.yml`, `k9s/`, `karabiner.json`, `raycast.rayconfig`, `obsidian-font-setting.css` | 터미널 · 셸 · 도구 설정 |
| `backup/` | 예전 설정 보관용 (init.vim, tmux, alacritty). 현재 사용하지 않으므로 수정하지 않습니다. |

## 작업 규칙

1. 사용자에게는 **한국어**로 답합니다.
2. 요청과 관계없는 설정은 건드리지 않습니다.
3. Neovim 설정은 **Lua**로만 작성하고, 플러그인은 `lua/plugins/*.lua` 구조를 따릅니다. Vimscript는 쓰지 않습니다.
4. 단축키를 추가 · 변경 · 삭제하면 `docs/KEYMAPS.md`(전체 목록)를 함께 고칩니다.
   매일 쓰는 핵심 단축키라면 `README.md`의 "자주 쓰는 단축키"도 반영합니다.
5. 설치가 필요한 도구를 추가하거나 빼면 `initial-config.sh`와 `ubuntu/initial-config.sh`를 **둘 다** 반영합니다.
   Ubuntu 스크립트는 `[n/23]` 형태로 단계 번호를 출력하므로 단계를 추가하거나 빼면 번호도 맞춥니다.
6. Neovim을 종료할 때 터미널 · LSP · 임시 버퍼 같은 리소스가 남지 않게 합니다.
7. 구성이 바뀌어 이 문서 내용과 달라지면 `AGENTS.md`도 함께 고칩니다.

## 금지 사항

- **TagBar 금지.** 심볼 탐색은 Aerial, `Trouble symbols`(`<leader>cs`), fzf-lua LSP 검색을 씁니다.
- **`<C-t>`는 nvim-tree 전용**이며 다른 동작에 매핑하지 않습니다.
- **`c` / `d`는 Vim 기본 동작**(Change / Delete)을 그대로 씁니다. 예전의 "`c` = yank 없는 삭제" 매핑은 없어졌습니다.
- **coc.nvim은 사용하지 않습니다.** coc 기반 설정이나 `CocInstall` 단계를 다시 넣지 않습니다.

## Neovim 구성 (현재 기준)

- **플러그인 관리:** lazy.nvim. 시작할 때 업데이트를 확인합니다(`checker`). 플러그인 버전은 `lazy-lock.json`으로 고정해 커밋합니다. 설치 스크립트가 `~/.config/nvim/lazy-lock.json`을 저장소 파일로 링크하므로 lazy.nvim이 lock을 갱신하면 곧바로 저장소 diff로 보입니다. `:Lazy update` 후 이 파일이 바뀌면 함께 커밋하고, 문제가 생기면 이전 파일로 되돌린 뒤 `:Lazy restore`로 복구합니다.
- **Treesitter:** nvim-treesitter `main` 브랜치(rewrite). 파서는 `install()`로 설치하고, 하이라이트는 `FileType`에서 `vim.treesitter.start()`로 켭니다. 예전 `ensure_installed` / `highlight` 옵션은 rewrite에서 무시되니 쓰지 않습니다. 파서 컴파일에는 tree-sitter CLI가 필요합니다.
- **LSP:** Neovim 0.11+ 내장 API(`vim.lsp.config`) + nvim-lspconfig + Mason / mason-lspconfig.
  - 자동 설치: `jdtls`, `pyright`, `ruff`, `jsonls`, `yamlls`, `html`, `cssls`, `ts_ls`, `marksman`
  - Kotlin: JetBrains **kotlin-lsp** (`mason/bin/intellij-server --stdio`). EAP 빌드라 2~3주마다 만료되므로, Mason 레지스트리의 최신 버전과 다르면 시작할 때 자동으로 업데이트합니다.
  - Java: jdtls. 런타임은 SDKMAN의 JDK 25(기본)와 JDK 21입니다.
  - Rust: rust-analyzer는 Mason이 아니라 rustup 컴포넌트로 설치합니다(`setup-rust.sh`). 툴체인과 버전을 맞추기 위해서이며, mason-lspconfig 자동 활성화 대상이 아니므로 `coding.lua`에서 실행 파일이 있을 때 `vim.lsp.enable`로 직접 켭니다. 검사 명령은 `clippy`입니다.
  - Python: pyright가 프로젝트 위쪽의 `.venv`를 찾아 씁니다. uv 프로젝트인데 `.venv`가 없으면 `uv sync`를 안내합니다. hover는 pyright만 담당하고 ruff는 끕니다.
  - YAML: 경로 패턴이나 `apiVersion` / `kind` 내용으로 Kubernetes 스키마를 붙입니다. Helm `templates/`는 제외합니다.
  - LSP 단축키는 `coding.lua`의 `LspAttach`에서 버퍼 로컬로 설정합니다.
- **자동완성:** blink.cmp + LuaSnip(friendly-snippets). `<CR>`로 확정합니다.
- **주석:** Comment.nvim. 줄 주석 `gcc` / `gc`, 블록 주석 `gbc` / `gb`. Neovim 내장 `gc`에는 블록 주석이 없으므로 내장 기능으로 대체하지 않습니다.
- **포맷팅:** conform.nvim. 저장할 때 자동 실행하지만 **Kotlin은 제외**합니다. 수동 실행은 `<leader>f`입니다.
  - `lua/config/format_detect.lua`가 프로젝트 설정 파일을 보고 포매터를 고릅니다.
  - Rust: rustfmt (Cargo.toml의 edition과 프로젝트 `rustfmt.toml`을 따름).
  - Python: ruff 설정이 있으면 ruff, black · isort 설정이 있으면 isort와 black, 둘 다 없으면 ruff. 프로젝트 `.venv/bin`의 실행 파일을 우선 씁니다.
  - Kotlin: ktfmt를 쓰면 ktfmt, ktlint를 쓰면 ktlint, 둘 다 아니면 LSP 포맷.
- **디버깅:** nvim-dap + dap-ui. Python은 debugpy, Java는 java-debug-adapter / java-test(Mason)를 씁니다.
- **테스트:** `<leader>tr` / `<leader>tf` / `<leader>ta`는 **Kotlin 전용**입니다. `gradlew test --tests ...`를 하단 터미널에서 실행하며, Kotest 중첩 구조에 맞춰 위쪽 줄에서 테스트 이름을 찾습니다.
- **Kotlin 빌드:** `ftplugin/kotlin.lua`. 저장할 때 `compileKotlin`을 백그라운드로 실행하고, 결과를 errorformat으로 파싱해 quickfix에 넣습니다.
- **Markdown:** render-markdown으로 버퍼 안에서 렌더링하고, markdown-preview.nvim으로 브라우저 미리보기를 띄웁니다(`<leader>mp`). `<leader>mo`는 현재 Markdown 파일을 kitty 원격 제어로 새 kitty 창의 nvim에 옮깁니다(`lua/config/doc_window.lua`). 이 nvim은 `NVIM_DOC_WINDOW=1`로 실행되고, `coding.lua`가 이 값을 보면 kotlin-lsp · jdtls를 자동 활성화에서 뺍니다. 같은 프로젝트에 kotlin-lsp가 두 개 뜨면 프로젝트 인덱스 DB lock 충돌로 두 번째 서버가 실패하기 때문입니다.
- **Rust 툴체인:** `setup-rust.sh`가 rustup(stable)과 `rustfmt` · `clippy` · `rust-analyzer` · `rust-src`, cargo 도구(`cargo-nextest`, `cargo-edit`)를 설치합니다. 셸 설정은 저장소가 관리하므로 rustup을 `--no-modify-path`로 설치하고, PATH는 `.zshrc` / `ubuntu/.zshrc.ubuntu`가 `~/.cargo/env`를 source해 잡습니다. macOS는 VS Code용 `rust-lang.rust-analyzer` · `vadimcn.vscode-lldb` 확장도 설치합니다.
- **AI:** Claude Code · agy CLI를 toggleterm 오른쪽 분할로 띄웁니다(`<leader>al` / `<leader>ag`). Avante와 CodeCompanion은 제거되었습니다. Codex CLI는 설치 스크립트로만 설치하며(macOS: Homebrew cask, Ubuntu: npm) Neovim 단축키는 없습니다.

## 알려진 함정

- 같은 프로젝트를 nvim 두 개에서 열고 둘 다 Kotlin 파일을 열면 두 번째 kotlin-lsp가 `Another process holds the database ... LOCK`으로 실패합니다. 문서는 `<leader>mo`로 띄운 문서 전용 창에서 봅니다.
- kotlin-lsp가 `This build of kotlin-server has expired`로 죽으면 `gd` / `gi` / `gr`가 동작하지 않습니다. `~/.local/state/nvim/lsp.log`를 확인하고 nvim을 다시 시작하거나 `:LspRestart`를 실행합니다.

## 검증 방법

- **CI (GitHub Actions, PR마다 실행):** shellcheck(`-S warning`) · zsh 문법 검사, 그리고 빈 환경에서 플러그인 설치 후 `.github/nvim-smoke.lua`로 주요 파일타입을 열어 에러가 없는지 확인합니다. 로컬에서도 `nvim --headless -c "luafile .github/nvim-smoke.lua"`로 같은 검사를 돌릴 수 있습니다.
- **실제로 적용된 키맵 확인:** `nvim --headless -c 'redir! > /tmp/maps.txt' -c 'silent verbose nmap <키>' -c 'redir END' -c 'qa!'`
- **플러그인 동기화:** lock 버전으로 설치 `nvim --headless "+Lazy! restore" +qa`, 최신으로 올리기 `:Lazy update` (lock 변경분 커밋)
- **셸 스크립트 검사:** `git ls-files -z '*.sh' | xargs -0 shellcheck -S warning` (CI와 동일), 간단히는 `bash -n initial-config.sh ubuntu/initial-config.sh`
- **상태 점검:** Neovim 안에서 `:checkhealth`, `:LspInfo`, `:Mason`

## Git 규칙

- 커밋 메시지는 한국어로, 무엇을 바꿨는지 한 줄로 요약합니다.
  예: `kotlin-lsp 시작 시 Mason 레지스트리 최신 버전으로 자동 업데이트`
- `Co-Authored-By` 트레일러는 붙이지 않습니다.
- 커밋과 push는 사용자가 요청했을 때만 합니다.
