#!/bin/bash

# =========================================================================
# =  Docker Desktop for Linux (Ubuntu) 설치 스크립트                      =
# =  run script using sudo -E option                                      =
# =  참고: https://docs.docker.com/desktop/setup/install/linux/ubuntu/    =
# =========================================================================

set -e

# 반드시 sudo 로 실행할 것: sudo bash docker-desktop-install.sh
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: sudo bash docker-desktop-install.sh 로 실행해주세요."
    exit 1
fi

# 실제 유저의 HOME 경로로 재설정 (sudo 실행 시 HOME=/root 방지)
if [ -z "$SUDO_USER" ]; then
    echo "Error: sudo 로 실행해주세요."
    exit 1
fi
HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
export HOME

echo ""
echo "=========================================="
echo "  Docker Desktop 설치 시작"
echo "=========================================="
echo ""

# 1. Docker apt 저장소 등록 (Desktop .deb 패키지의 의존성 해결에 필요, docker-ce 자체는 설치하지 않음)
echo "[1/4] Docker apt 저장소 등록..."
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt-get update
echo "[1/4] 완료"

# 2. GNOME 미사용 환경일 경우 gnome-terminal 설치 (Docker Desktop 터미널 접근에 필요)
echo "[2/4] gnome-terminal 확인..."
if ! command -v gnome-terminal &>/dev/null; then
    sudo apt-get install -y gnome-terminal
fi
echo "[2/4] 완료"

# 3. Docker Desktop .deb 패키지 다운로드
echo "[3/4] Docker Desktop 패키지 다운로드..."
ARCH=$(dpkg --print-architecture)
DEB_URL="https://desktop.docker.com/linux/main/${ARCH}/docker-desktop-${ARCH}.deb"
DEB_PATH="/tmp/docker-desktop-${ARCH}.deb"
curl -fL -o "$DEB_PATH" "$DEB_URL"
echo "[3/4] 완료"

# 4. Docker Desktop 설치
echo "[4/4] Docker Desktop 설치..."
sudo apt-get update
if ! sudo apt install -y "$DEB_PATH"; then
    echo "  참고: 설치 마지막에 apt 오류가 표시될 수 있습니다 (공식 문서에서 안내하는 정상 동작, 무시 가능)"
fi
if dpkg -s docker-desktop &>/dev/null; then
    echo "[4/4] 완료"
else
    echo "[4/4] 실패: docker-desktop 패키지가 설치되지 않았습니다"
    exit 1
fi

echo ""
echo "=========================================="
echo "  Docker Desktop 설치 완료!"
echo "=========================================="
echo "- 실행: 애플리케이션 메뉴에서 'Docker Desktop' 검색 후 실행 (최초 실행 시 구독 약관 동의 필요)"
echo "- CLI로 실행: systemctl --user start docker-desktop"
echo "- 로그인 시 자동 시작: systemctl --user enable docker-desktop"
echo "- 종료: systemctl --user stop docker-desktop"
echo "- 버전 확인: docker --version / docker compose version"
echo ""
