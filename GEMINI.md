# 🧠 SettingSave: AI Command & Context Center

이 문서는 AI 어시스턴트(Gemini CLI, CodeCompanion 등)가 이 프로젝트의 특수한 환경을 완벽하게 이해하고 최적의 제안을 하기 위한 **마스터 가이드**입니다.

---

# 🏗️ 1. 일반 주의사항

1. 모든 응답은 한국어로 할 것
2. 특정 설정을 변경 할 시에 요구사항과 관련이 없는 다른 기능은 건드리지 않도록 할 것
3. neovim 종료시 모든 관련 리소스 정리가 잘 되어야 할것
4. 모든 설정을 변경 혹은 이슈 확인/해결 시에 initial_settings.sh 랑 GEMINI.md 업데이트 할 것
5. 단축키 변경 사항이 있을 경우 README.md 에 설명 업데이트 할 것

## 🏗️ 1. 개발 환경 아키텍처 (Environment Models)

### **[Model A: Editor Strategy]**

- **Core**: Neovim (LazyVim 기반 커스텀 설정)
- **LSP/Completion**: `coc.nvim` (Primary) - Java, Kotlin, Python 등 모든 언어 통합.
- **Plugin Manager**: `lazy.nvim`
- **Formatting**: `conform.nvim` (Auto-format on save 활성화)
- **Key Binding Logic**:
  - `Q` 또는 `<leader>bd`는 레이아웃을 유지하며 버퍼를 삭제(`Snacks.bufdelete`).
  - `c`와 `d`는 Vim 기본 동작(Change/Delete)을 따름.
  - `<C-t>`는 `nvim-tree` 전용.
  - `<C-2>`는 하단 터미널 토글.
  - `gd`, `gi`, `gr` 등은 `coc.nvim` 기반 전역 매핑 사용.

### **[Model B: Java/Kotlin Development Strategy]**

- **Language**: Modern Java (JDK 17, 21 권장) & Kotlin (jsDB)
- **Tooling Strategy**:
  - **Neovim**: Java 21 기반의 가벼운 프로젝트 및 `jsDB` 개발 전용.
  - **IntelliJ**: Java 25+ 또는 거대 Spring Boot/Framework 프로젝트 전용.
- **Build Tool**: Gradle (우선순위) 또는 Maven
- **Testing**:
  - Java: `coc-java` 명령 사용.
  - Kotlin: Gradle Wrapper (`./gradlew test`) 기반 통합 런너 사용.
  - 단축키: `<leader>tr` (현재 테스트), `<leader>tf` (파일 전체)로 자동 분기 처리.
- **Debugging**: `nvim-dap` (Java 위주), Kotlin은 IntelliJ 권장.

---

## 🚫 2. 엄격한 금지 사항 (Hard Constraints)

1. **TagBar 사용 금지**: 심볼 탐색은 반드시 `Telescope lsp_document_symbols`, `Trouble`, 또는 `Outline`을 제안할 것.
2. **<C-t> 매핑 수정 금지**: 해당 키는 `nvim-tree`를 위해 예약됨.
3. **Vimscript 지양**: 모든 설정 제안은 `Lua`로 작성하며, `lua/plugins/*.lua` 구조를 따를 것.
4. **c/d 매핑 주의**: 과거 `c`를 `d`로 매핑했으나 현재는 표준 Vim 동작을 사용하므로, 관련 가이드 시 표준 동작(Change/Delete)을 전제로 할 것.

---

## 🛠️ 4. 워크플로우 레시피 (Common Workflow Recipes)

### **테스트 실행 통합 (Global)**

- `<leader>tr`: 현재 커서의 테스트 실행 (Java: `coc-java`, Kotlin: `gradlew`)
- `<leader>tf`: 현재 파일 전체 테스트 실행
- Java 디버깅: `<leader>td`

### **코드 포맷팅**

`conform.nvim`이 설정되어 있으므로, 저장 시(`:w`) 자동 실행됨을 전제로 하되 수동 실행은 `require("conform").format()` 제안.

---

## 📝 5. 프로젝트 특이사항 (Project Quirks)

- **jsDB**: Kotlin/Kotest 프로젝트이며 Neovim에서 `coc.nvim`을 통해 주력 개발함.
- **nvim-tree**: 마지막 창일 때 자동으로 Neovim을 종료하도록 설정되어 있음.

---

## 🚀 6. 최근 개선 사항 및 완료된 이슈 (Status: Completed)

### **[Resolved] Java 25 호환성 및 서버 멈춤 현상**

- **조치**: Neovim `jdtls` 구동 엔진을 **Java 21 (21.0.10-tem)**로 고정하여 안정성 확보. Java 25 이상은 IntelliJ로 이원화.

### **[Resolved] Kotlin/Java 테스트 인터페이스 통합**

- **조치**: `lua/config/keymaps.lua`에 언어별 자동 분기 기능을 가진 테스트 런너 구현. Kotlin 프로젝트(`jsDB`)에서 별도 플러그인 없이 Kotest 실행 가능.

### **[Resolved] nvim-tree 종료 편의성 및 스택 문제**

- **조치**: `smart_tree_toggle` 커스텀 함수를 도입하여 트리를 닫을 때 `NvimTree` 버퍼를 강제 삭제(`bwipeout`)함으로써 `:q`를 여러 번 해야 했던 스택 문제 해결. 또한 트리를 열 때 커서가 편집기에 유지되도록 개선.
### **[Resolved] 자동완성(coc.nvim) 편의성 개선**

- **조치**: `suggest.noselect: false` 및 `recentlyUsed` 설정을 통해 자동완성 목록이 뜨면 첫 번째 항목이 즉시 선택되어 `<Enter>`만으로 바로 입력 가능하도록 개선.

### **[Resolved] 버퍼 관리 편의성 및 편집 표준화**

- **조치**: `Snacks.bufdelete`를 도입하여 `Q` 또는 `<leader>bd`로 창 레이아웃 깨짐 없이 버퍼를 닫을 수 있도록 개선. `<leader>bo`를 통해 현재 버퍼 외 모두 닫기 기능 추가.
- **조치**: `c`를 `d`로 강제 매핑했던 설정을 삭제하여 Vim 표준 동작(Change 후 입력 모드 전환)으로 복구.

### **[Known Issue] Kotlin 'JAVA_MODULE_DOES_NOT_EXPORT_PACKAGE' 에러**

- **현상**: Neovim에서 Kotlin 개발 시 JDK 17+ 모듈 시스템 캡슐화로 인해 `java.base`가 `kotlin.collections`를 내보내지 않는다는 에러 발생.
- **원인 분석**: KLS(Kotlin Language Server)와 JDK 21 간의 내부 매핑 버그로 판단됨. 설정(`vmargs`, `java.home` 등)으로는 해결에 한계가 있음.
- **권장 조치**: 
    - 파일 상단에 `@file:Suppress("JAVA_MODULE_DOES_NOT_EXPORT_PACKAGE")` 추가.
    - `coc-settings.json`에는 최소한의 핵심 `--add-opens` 설정 유지.
    - 향후 KLS 또는 `coc-kotlin` 업데이트 시 재검증 필요.
- **현재 상태**: [In Progress] (사용자 확인 전까지 유지)

### [Update] 사용자 가이드(README.md) 보강

- **조치**: 화면 분할(Windows), 버퍼 및 탭 관리 단축키 섹션을 추가하여 실무 활용도를 높임.
- **조치**: Neovim 단어 일괄 수정 가이드 추가. Vim 기본 명령어(`:%s`), LSP 기반 Rename(`<leader>rn`), 프로젝트 전체 변경(`Grug-far`) 설명을 추가하고 `<C-r><C-w>`를 활용한 팁 포함.

---

### **[Resolved] 커서 설정 최적화 및 플러그인 정리**

- **조치**: 커서 애니메이션 플러그인(`smear-cursor`, `smoothcursor`)을 테스트 후, 사용자 요청에 따라 모두 제거하여 순정 커서 상태 유지 및 불필요한 리소스 사용 방지.

### **[Resolved] Kotlin 빌드 및 Quickfix 연동**

- **조치**: `ftplugin/kotlin.lua`를 생성하여 Kotlin 파일에서 `:make` 실행 시 Gradle 빌드(`assemble`)가 수행되도록 설정.
- **조치**: 빌드 에러를 파싱할 수 있도록 `errorformat`을 설정하여, 빌드 실패 시 `<leader>xQ` (Trouble Quickfix)를 통해 즉시 에러 위치로 이동 가능하게 개선.

### **[Resolved] Obsidian 설치 및 폰트 설정 자동화**

- **조치**: `initial-config.sh`에 Obsidian 설치(`brew cask`) 및 `obsidian-font-setting.css` 심볼릭 링크 설정을 추가하여 초기 환경 구축 자동화.

### **[Resolved] Kotlin 테스트 실행(Kotest) 신뢰성 및 시인성 개선**

- **현상**: `<leader>tr`, `<leader>tf` 실행 시 Kotlin 테스트를 찾지 못하거나, 결과가 터미널에 명확히 표시되지 않음. 시스템 기본 Java 버전(25)과 프로젝트 버전(21) 충돌 발생.
- **원인**: 
    - `--tests` 인자에 따옴표가 없어 쉘 오동작.
    - Gradle 기본 테스트 로그 수준이 낮아 성공/실패 상세 내용이 표시되지 않음.
    - 프로젝트별 Java 버전(SDKMAN)이 Neovim 실행 환경에 반영되지 않음.
- **조치**: 
    - `lua/config/keymaps.lua`의 `run_test` 함수 개선:
        - `--tests` 인자를 따옴표(`" "`)로 감싸고, 위로 올라가며 테스트 이름을 찾는 로직 추가 (Kotest 중첩 구조 대응).
        - Gradle 실행 시 `-i` (info) 옵션을 추가하여 상세 테스트 결과 출력.
        - 실행 전 `sdk use java 21.0.10-tem` 명령을 강제하여 프로젝트에 맞는 Java 버전 보장.

---

### **[Resolved] MDX 파일 지원 추가**

- **조치**: `.mdx` 파일타입 감지(`vim.filetype.add`), Treesitter `mdx` 파서 추가, conform.nvim prettierd 포맷터 추가, render-markdown.nvim에 `mdx` ft 등록, coc.nvim custom languageserver로 `mdx-language-server` 연결.
- **필수 설치**: `npm install -g @mdx-js/language-server` (initial-config.sh에 반영됨)

---

_이 가이드는 프로젝트의 발전과 함께 지속적으로 업데이트됩니다._
