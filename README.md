# 🧠 SettingSave: AI-Powered Neovim Configuration

이 저장소는 **Neovim native LSP**와 `LazyVim` 철학을 결합하여 **Java, Kotlin, Python** 개발에 최적화된 Neovim 환경 설정을 담고 있습니다. 특히 `jsDB` 프로젝트와 같은 모던 코틀린 환경을 완벽하게 지원합니다.

---

## 🛠️ 핵심 편집 철학 (중요!)

이 설정은 실수 없는 삭제와 직관적인 편집을 위해 기본 Vim의 `d`/`c` 동작을 수정했습니다.

| 단축키 | 동작               | 설명                                                   |
| :----- | :----------------- | :----------------------------------------------------- |
| `c`    | **삭제 (Delete)**  | 기본 Vim의 `d`와 같으나 레지스터(Yank)에 저장하지 않음 |
| `cc`   | **한 줄 삭제**     | 기본 Vim의 `dd`와 같으나 레지스터에 저장하지 않음      |
| `C`    | **줄 끝까지 삭제** | 현재 커서부터 끝까지 삭제 (Yank 안 함)                 |
| `d`    | **일반 동작**      | 기본 삭제 기능을 대체하거나 다른 용도로 사용 가능      |
| `x`    | **글자 삭제**      | 한 글자 삭제 (Yank 안 함)                              |

---

## 📂 파일 탐색 및 프로젝트 관리

| 단축키      | 도구             | 사용법                                                 |
| :---------- | :--------------- | :----------------------------------------------------- |
| `<C-t>`     | **Nvim-Tree**    | 왼쪽 사이드바 탐색기 토글                              |
| `<leader>e` | **Mini.files**   | 화면 중앙에 뜨는 현대적인 컬럼 방식 탐색기             |
| `-`         | **Oil.nvim**     | 현재 폴더를 텍스트 버퍼처럼 열어 파일명 대량 수정/이동 |
| `<C-p>`     | **FZF Files**    | 프로젝트 내 파일 이름으로 초고속 찾기                  |
| `<C-f>`     | **Live Grep**    | 프로젝트 전체 코드 내 텍스트 검색                      |
| `<C-e>`     | **Recent Files** | 최근에 열었던 파일 목록 보기 (FZF)                     |
| `<C-o>`     | **Buffers**      | 현재 열려 있는 버퍼(파일) 목록                         |

---

## 🪟 화면 분할 및 창 관리 (Smart-Splits)

`Smart-Splits` 도입으로 창 이동과 크기 조절이 훨씬 직관적입니다. (터미널 창과도 연동 가능)

| 단축키        | 동작           | 설명                                                     |
| :------------ | :------------- | :------------------------------------------------------- |
| `<C-h/j/k/l>` | **창 이동**    | 왼쪽/아래/위/오른쪽 창으로 즉시 이동 (기존 `<C-w>` 대체) |
| `<A-h/j/k/l>` | **크기 조절**  | Alt + 방향키로 활성 창의 너비/높이를 조절합니다.         |
| `<C-w>s`      | **수평 분할**  | 현재 창을 위아래로 나눕니다.                             |
| `<C-w>v`      | **수직 분할**  | 현재 창을 좌우로 나눕니다.                               |
| `<leader>dc`  | **비교(Diff)** | 현재 파일을 다른 파일과 선택하여 수직 분할로 비교합니다. |

---

## 📑 버퍼 및 탭 관리 (Buffers & Tabs)

| 단축키             | 대상          | 동작                                           |
| :----------------- | :------------ | :--------------------------------------------- |
| `<S-h>` / `<S-l>`  | **버퍼 이동** | 이전/다음 버퍼(파일)로 즉시 전환               |
| `<leader>1~9`      | **버퍼 점프** | 상단 바에 표시된 숫자로 즉시 이동              |
| `Q` / `<leader>bd` | **닫기**      | 현재 버퍼를 안전하게 닫기 (화면 레이아웃 유지) |
| `<leader>bo`       | **기타 닫기** | 현재 버퍼만 남기고 다른 버퍼 모두 닫기         |
| `<C-j>` / `<C-k>`  | **탭 이동**   | 이전/다음 탭 레이아웃으로 이동                 |
| `<leader>bb`       | **목록**      | 현재 열려 있는 모든 버퍼 목록 보기             |

---

## 💻 코드 개발 및 AI Assistant

### 🔍 탐색 및 확인 (Native LSP)

- `gd`: **Definition** - 정의로 이동
- `gy`: **Type Definition** - 타입 정의로 이동
- `gi`: **Implementation** - 인터페이스 구현체로 이동
- `gr`: **References** - 사용된 모든 곳 목록 확인
- `K`: **Hover Docs** - 심볼의 문서나 타입 정보를 팝업으로 확인

### 📝 편집 및 리팩토링

- `<leader>rn`: **Rename** - 변수/함수 이름 일괄 변경
- `<leader>ca`: **Code Action** - 자동 수정 제안 확인
- `c`: **Change** - 삭제 후 입력 모드 전환 (Vim 기본 동작)
- `d`: **Delete** - 삭제 (Vim 기본 동작)

- `<leader>rn`: **Rename** - 심볼 이름 변경 (프로젝트 전체 반영)
- `<leader>ca`: **Code Action** - 퀵픽스, 임포트 추가 등
- `<leader>co`: **Organize Imports** - (Java) 불필요한 임포트 제거 및 정렬
- `<leader>sr`: **Grug-far** - 프로젝트 전체 찾기 및 바꾸기 (강력한 UI 제공)
- `gcc` / `gc`: **Comment** - 한 줄 또는 블록 주석 토글
- `<leader>re`: **Extract Function** - (Visual 모드) 함수 추출
- `<leader>rv`: **Extract Variable** - (Visual 모드) 변수 추출
- `<leader>ri`: **Inline Variable** - 변수 인라인화

### 🤖 AI 및 자동화

- `<leader>aa`: **Avante Ask** - (Cursor IDE 스타일) 코드 수정 및 질문
- `<leader>ae`: **Avante Edit** - (Visual 모드) 선택 영역 AI 수정 제안
- `<leader>a`: **AI Chat** - CodeCompanion 채팅창 토글
- `<leader>m`: **TreeSJ Toggle** - 코드 블록 한 줄로 합치기 / 펼치기
- `<leader>mj / mk`: **Multi-Cursor Add** - 아래 / 위로 커서 추가
- `<leader>mn / ma`: **Multi-Cursor Match** - 다음 일치 단어 / 모든 일치 단어에 커서 추가
- `Esc`: **Clear Cursors** - 멀티 커서 해제

### 괄호 감싸기 (Surround)

- `ysiw(`: 단어를 `(`로 감싸기
- `ds"`: 감싸고 있는 `"` 삭제
- `cs"'`: `" `를 `'`로 변경

---

## 🧪 테스트 및 에러 관리

| 단축키       | 동작           | 설명                                                  |
| :----------- | :------------- | :---------------------------------------------------- |
| `:make`      | **Build**      | Kotlin: Gradle 빌드 실행 (에러 발생 시 Quickfix 등록) |
| `<leader>tr` | **Run Test**   | 현재 커서 위치의 테스트 실행 (Java/Kotlin 자동 분기)  |
| `<leader>tf` | **Run File**   | 현재 파일의 모든 테스트 실행                          |
| `<leader>td` | **Debug Test** | (Java) 현재 테스트를 디버그 모드로 실행               |
| `<leader>xx` | **Trouble**    | 프로젝트 전체 에러/경고 목록 보기                     |
| `<leader>xQ` | **Quickfix**   | 빌드 에러 목록 보기 (Trouble UI)                      |
| `[d` / `]d`  | **Diagnostic** | 이전/다음 에러 위치로 즉시 이동                       |

---

## 🛰️ Git 및 터미널

| 단축키        | 도구                | 설명                                |
| :------------ | :------------------ | :---------------------------------- |
| `<leader>gg`  | **Lazygit**         | 터미널 기반 최강의 Git UI 팝업 실행 |
| `<leader>gd`  | **Diffview**        | 현재 변경 사항을 시각적으로 리뷰    |
| `<leader>gh`  | **History**         | 파일의 수정 이력(History) 확인      |
| `<leader>gl`  | **Blame**           | 현재 줄을 누가 수정했는지 확인      |
| `[x` / `]x`   | **Conflict Move**   | 이전/다음 Git 충돌 위치로 이동      |
| `<leader>gco` | **Conflict Ours**   | 충돌 해결: 우리 쪽(Ours) 코드 선택  |
| `<leader>gct` | **Conflict Theirs** | 충돌 해결: 그쪽(Theirs) 코드 선택   |
| `<leader>gcb` | **Conflict Both**   | 충돌 해결: 양쪽 코드 모두 유지      |
| `<C-2>`       | **Terminal**        | 하단에 작은 터미널 토글             |
| `to`          | **ToggleTerm**      | 중앙 플로팅 터미널 토글             |

---

## ✨ 비주얼 및 특수 효과

- **Smear Cursor**: 커서 이동 시 부드러운 잉크 번짐 효과 적용
- **Colorful Winsep**: 현재 활성화된 창의 경계선 강조
- **Snacks Scroll**: 현대적인 스무스 스크롤 애니메이션 (neoscroll 대체)
- **Flash Jump (`s`)**: 화면 내 어디든 초고속 점프
- **Undotree (`<leader>u`)**: 수정 이력 트리 시각화

---

_이 가이드는 `lua/config/keymaps.lua` 및 관련 플러그인 설정을 바탕으로 작성되었습니다._
