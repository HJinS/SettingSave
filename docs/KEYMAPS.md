# ⌨️ Neovim 단축키 전체 목록

> `<leader>`는 **Space**입니다. 자주 쓰는 것만 추린 목록은 [README](../README.md#-자주-쓰는-단축키)에 있습니다.
> 실제로 적용된 매핑은 Neovim에서 `:verbose nmap <키>`로 확인할 수 있습니다.

## 목차

- [파일 탐색 · 검색](#파일-탐색--검색)
- [창 · 탭 · 버퍼](#창--탭--버퍼)
- [LSP · 코드 탐색](#lsp--코드-탐색)
- [이동 · 텍스트 오브젝트](#이동--텍스트-오브젝트)
- [편집 · 리팩토링](#편집--리팩토링)
- [진단 · Trouble](#진단--trouble)
- [빌드 · 테스트 · 디버깅](#빌드--테스트--디버깅)
- [Git](#git)
- [터미널 · AI](#터미널--ai)
- [Markdown](#markdown)
- [기타](#기타)
- [사용자 명령](#사용자-명령)

---

## 파일 탐색 · 검색

| 키 | 동작 | 도구 |
| --- | --- | --- |
| `<C-t>` | 왼쪽 파일 트리 토글 | nvim-tree |
| `<leader>e` | 컬럼 방식 파일 탐색기 | mini.files |
| `-` | 현재 폴더를 버퍼로 열기 (파일명 수정 · 이동) | oil.nvim |
| `<C-p>` | 파일 이름 검색 | fzf-lua |
| `<C-g>` | Git 추적 파일 검색 | fzf-lua |
| `<C-f>` | 프로젝트 전체 텍스트 검색 (live grep) | fzf-lua |
| `<C-e>` | 최근 파일 | fzf-lua |
| `<leader>sr` | 프로젝트 전체 찾아 바꾸기 | grug-far |

## 창 · 탭 · 버퍼

| 키 | 동작 |
| --- | --- |
| `<C-h/j/k/l>` | 왼쪽 / 아래 / 위 / 오른쪽 창으로 이동 (smart-splits) |
| `<leader><Tab>` / `<leader><S-Tab>` | 다음 / 이전 탭 (Vim 기본 `gt` / `gT`도 동작) |
| `<A-h/j/k/l>` | 현재 창 크기 조절 |
| `<C-w>s` / `<C-w>v` | 수평 / 수직 분할 |
| `<leader>df` | 현재 파일을 다른 파일과 수직 diff로 비교 |
| `<S-h>` / `<S-l>` | 이전 / 다음 버퍼 |
| `<leader>bb` | 열린 버퍼 목록 (fzf-lua) |
| `<C-o>` / `<C-i>` | 이전 / 다음 점프 위치 (Vim 기본, `gd` 후 복귀) |
| `<leader>1` ~ `<leader>9` | 버퍼 탭 바의 n번째 버퍼로 이동 |
| `Q` / `<leader>bd` | 현재 버퍼 닫기 (창 레이아웃 유지) |
| `<leader>bo` | 현재 버퍼만 남기고 모두 닫기 |
| `<leader>z` | Zen 모드 토글: 현재 버퍼만 가운데 120칸 폭으로 (긴 문서 읽기용, snacks.nvim) |

## LSP · 코드 탐색

LSP가 붙은 버퍼에서만 동작합니다.

| 키 | 동작 |
| --- | --- |
| `gd` | 정의로 이동 |
| `gy` | 타입 정의로 이동 |
| `gi` | 구현체로 이동 |
| `gr` | 참조 목록 |
| `K` | 문서 / 타입 정보 팝업 |
| `<leader>rn` | 심볼 이름 변경 (프로젝트 전체) |
| `<leader>ca` | 코드 액션 |
| `<leader>qf` | Quick Fix 바로 적용 |
| `<leader>co` | import 정리 |
| `<leader>f` | 포맷 (프로젝트 설정에 맞는 포매터 자동 선택) |
| `[d` / `]d` | 이전 / 다음 진단 |
| `<leader>ld` | 현재 줄 진단 팝업 |
| `<leader>cs` | 심볼 목록 (Trouble) |
| `<leader>cl` | 정의 · 참조 등 LSP 목록 (Trouble, 오른쪽) |

## 이동 · 텍스트 오브젝트

| 키 | 동작 |
| --- | --- |
| `s` | 화면 안 아무 곳으로 점프 (flash) |
| `S` | Treesitter 노드 단위 점프 · 선택 (flash) |
| `]f` / `[f` | 다음 / 이전 함수 시작 |
| `]F` / `[F` | 다음 / 이전 함수 끝 |
| `]c` / `[c` | 다음 / 이전 클래스 시작 (diff 모드에서는 다음 / 이전 변경 위치) |
| `]C` / `[C` | 다음 / 이전 클래스 끝 |
| `af` / `if` | 함수 전체 / 본문 (예: `vaf`, `dif`) |
| `ac` / `ic` | 클래스 전체 / 본문 |
| `zR` / `zM` | 모든 폴드 열기 / 닫기 |

> 중첩 함수가 있어 `[f` · `]F`가 안쪽 함수로 잡히면 `vaf` 후 `o`로 양 끝을 오가면 됩니다.

## 편집 · 리팩토링

| 키 | 동작 |
| --- | --- |
| `gcc` / `gc` (Visual) | 줄 / 선택 영역 줄 주석 토글 (`//`) |
| `gbc` / `gb` (Visual) | 줄 / 선택 영역 블록 주석 토글 (`/* */`) |
| `gco` / `gcO` / `gcA` | 아래 줄 / 위 줄 / 줄 끝에 주석 추가 |
| `ysiw(` | 단어를 `()`로 감싸기 |
| `ds"` | 감싸는 `"` 삭제 |
| `cs"'` | `"`를 `'`로 바꾸기 |
| `<leader>m` | 코드 블록 한 줄로 합치기 / 펼치기 (TreeSJ) |
| `<leader>mj` / `<leader>mk` | 아래 / 위에 커서 추가 |
| `<leader>mn` / `<leader>mN` | 다음 / 이전 일치 단어에 커서 추가 |
| `<leader>ma` | 일치하는 모든 단어에 커서 추가 |
| `<Esc>` | 멀티 커서 해제 · 검색 하이라이트 끄기 |
| `<leader>re` (Visual) | 함수로 추출 |
| `<leader>rv` (Visual) | 변수로 추출 |
| `<leader>ri` | 변수 인라인 |
| `<leader>u` | Undo 트리 |
| `<CR>` (자동완성 중) | 후보 확정 (blink.cmp) |

## 진단 · Trouble

| 키 | 동작 |
| --- | --- |
| `<leader>xx` / `<leader>le` | 프로젝트 전체 진단 |
| `<leader>xX` | 현재 파일 진단 |
| `<leader>xQ` | Quickfix 목록 (빌드 에러) |
| `<leader>xL` | Location 목록 |

## 빌드 · 테스트 · 디버깅

| 키 | 동작 | 범위 |
| --- | --- | --- |
| `<leader>tr` | 커서 위치 테스트 실행 (Kotest 중첩 이름 탐색) | Kotlin |
| `<leader>tf` | 현재 파일 테스트 실행 | Kotlin |
| `<leader>ta` | 전체 테스트 실행 | Kotlin |
| `<leader>mc` | `compileKotlin` (빠른 컴파일, 에러는 quickfix로) | Kotlin |
| `<leader>mb` | 전체 Gradle 빌드 | Kotlin |
| `<leader>mt` | 하단 터미널에서 빌드 (로그 확인용) | Kotlin |
| `:make` | Gradle 빌드 후 에러를 quickfix로 | Kotlin |
| `<leader>db` | 중단점 토글 | DAP |
| `<leader>dc` | 디버깅 시작 / 계속 (continue) | DAP |

> Kotlin 파일은 저장할 때마다 `compileKotlin`이 백그라운드로 돌아 에러를 quickfix에 채웁니다.

## Git

| 키 | 동작 |
| --- | --- |
| `<leader>gg` | Lazygit |
| `<leader>gd` | 변경 사항 보기 (Diffview) |
| `<leader>gh` | 현재 파일 수정 이력 (Diffview) |
| `<leader>gl` | 현재 줄 blame |
| `<leader>gB` | 원격 저장소에서 파일 열기 |
| `<leader>gp` | 변경 hunk 미리보기 |
| `<leader>gr` | 변경 hunk 되돌리기 |
| `[x` / `]x` | 이전 / 다음 충돌 |
| `<leader>gco` / `<leader>gct` | 충돌 해결: Ours / Theirs |
| `<leader>gcb` / `<leader>gcn` | 충돌 해결: 둘 다 / 둘 다 버림 |
| `<leader>gcq` | 충돌 목록을 quickfix로 |

## 터미널 · AI

| 키 | 동작 |
| --- | --- |
| `<C-2>` | 하단 터미널 열기 |
| `to` / `<C-\>` | 플로팅 터미널 토글 (toggleterm) |
| `<leader>al` | Claude Code 오른쪽 터미널 토글 (세션 유지) |
| `<leader>aL` | Claude Code 이전 대화 이어서 (`claude -c`) |
| `<leader>ag` | agy 오른쪽 터미널 토글 (세션 유지) |
| `<leader>aG` | agy 이전 대화 이어서 (`agy -c`) |

## Markdown

Markdown 버퍼에서만 동작합니다. 문서를 다른 모니터에 띄워 두고 코드와 나란히 볼 때 씁니다.

| 키 | 동작 |
| --- | --- |
| `<leader>mo` | 현재 파일을 새 kitty 창의 nvim으로 옮김 (이쪽 버퍼는 닫힘). 새 창에서는 kotlin-lsp · jdtls를 켜지 않아 코드 창과 충돌하지 않음 |
| `<leader>mp` | 브라우저 미리보기 켜기 / 끄기. 편집 내용과 커서 위치를 따라가고, 다른 Markdown 버퍼로 옮기면 그 파일을 보여줌 |

> `<leader>mo`는 kitty 원격 제어(`allow_remote_control`, `listen_on`)를 씁니다. `kitty.conf`를 바꾼 뒤에는 kitty를 완전히 종료했다가 다시 켜야 합니다.

## 기타

| 키 | 동작 |
| --- | --- |
| `<leader>n` | 알림 기록 |
| `<leader>un` | 알림 모두 닫기 |

## 사용자 명령

| 명령 | 동작 |
| --- | --- |
| `:PR` | 프로젝트 목록에서 열기 (neovim-project) |
| `:G <args>` | `:Git <args>` 단축 |
| `:Claude <args>` / `:Agy <args>` | 인자를 붙여 AI CLI 새로 시작 (예: `:Claude --resume`) |
