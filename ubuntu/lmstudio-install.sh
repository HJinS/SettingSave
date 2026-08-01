#!/bin/bash

# =========================================================================
# =  LM Studio 설치 스크립트 (Linux AppImage, user-level)                  =
# =  실행: bash lmstudio-install.sh   (sudo 사용 금지, 일반 유저로 실행)   =
# =  참고: https://lmstudio.ai/download                                    =
# =                                                                        =
# =  AppImage는 시스템 설치가 필요 없어 root 권한 없이 유저 홈             =
# =  디렉토리(~/Applications)에만 파일을 두는 방식으로 설치한다.           =
# =  AMD GPU에서 ROCm 가속을 쓰려면 rocm-install.sh 로 ROCm을 먼저         =
# =  설치하고, render/video 그룹 적용을 위해 재로그인한 뒤 실행할 것.      =
# =========================================================================

set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "Error: sudo 없이 일반 유저로 실행해주세요: bash lmstudio-install.sh"
    exit 1
fi

APP_DIR="$HOME/Applications"
APPIMAGE_PATH="$APP_DIR/LM-Studio.AppImage"
DESKTOP_FILE="$HOME/.local/share/applications/lmstudio.desktop"

echo ""
echo "=========================================="
echo "  LM Studio 설치 시작"
echo "=========================================="
echo ""

# 1. FUSE 의존성 설치 (AppImage 마운트에 필요, sudo 필요)
echo "[1/4] libfuse2 의존성 확인..."
if ldconfig -p | grep -q "libfuse.so.2"; then
    echo "  이미 설치되어 있습니다."
else
    echo "  libfuse2t64 설치 (sudo 필요)..."
    sudo apt update
    sudo apt install -y libfuse2t64
fi
echo "[1/4] 완료"

# 2. AppImage 다운로드
echo "[2/4] LM Studio AppImage 다운로드..."
mkdir -p "$APP_DIR"
if [ -f "$APPIMAGE_PATH" ]; then
    echo "  이미 설치되어 있습니다: $APPIMAGE_PATH (재설치하려면 파일 삭제 후 재실행)"
else
    curl -fL -o "$APPIMAGE_PATH" "https://lmstudio.ai/download/latest/linux/x64?format=AppImage"
    chmod +x "$APPIMAGE_PATH"
    echo "[2/4] 완료"
fi

# 3. 데스크톱 엔트리 생성 (애플리케이션 메뉴에 노출)
echo "[3/4] 데스크톱 엔트리 생성..."
mkdir -p "$HOME/.local/share/applications"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=LM Studio
Comment=Run local LLMs on your computer
Exec=$APPIMAGE_PATH --no-sandbox %U
Terminal=false
Categories=Development;Utility;
EOF
echo "[3/4] 완료"

# 4. 설치 확인
echo "[4/4] 설치 확인..."
if [ -x "$APPIMAGE_PATH" ]; then
    echo "  $APPIMAGE_PATH 실행 가능"
else
    echo "  Warning: 실행 권한이 없습니다."
fi
echo "[4/4] 완료"

echo ""
echo "=========================================="
echo "  LM Studio 설치 완료!"
echo "=========================================="
echo "- 실행: 애플리케이션 메뉴에서 'LM Studio' 검색, 또는 $APPIMAGE_PATH 직접 실행"
echo "- AMD GPU 가속(ROCm): 설정 > Runtime 에서 ROCm 런타임이 자동 감지됩니다"
echo "  (rocm-install.sh 실행 및 재로그인이 선행되어야 GPU를 인식합니다)"
echo ""
