#!/bin/bash

# =========================================================================
# =  Docker Engine (dockerd) 설치 스크립트                                =
# =  실행: sudo bash docker-engine-install.sh                             =
# =  참고: https://docs.docker.com/engine/install/ubuntu/                 =
# =                                                                        =
# =  Docker Desktop 은 데스크톱 세션에 종속된 유저 서비스라서              =
# =  self-hosted GitHub Actions runner 같은 systemd 시스템 서비스에서는    =
# =  /var/run/docker.sock 에 접근하지 못한다 (Desktop 소켓은               =
# =  ~/.docker/desktop/docker.sock, context: desktop-linux).               =
# =  이 스크립트는 표준 Docker Engine 을 설치해 /var/run/docker.sock 을    =
# =  항상 띄워두고, 로그인 세션 유무와 무관하게 CI 러너가 docker 를        =
# =  찾을 수 있도록 한다. Docker Desktop 은 그대로 두되 기본 context 만    =
# =  "default"(엔진)로 전환한다.                                          =
# =========================================================================

set -e

# 반드시 sudo 로 실행할 것: sudo bash docker-engine-install.sh
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: sudo bash docker-engine-install.sh 로 실행해주세요."
    exit 1
fi

# 실제 유저의 HOME 경로로 재설정
# 주의: sudo -E 로 실행해도 Ubuntu 기본 sudoers(always_set_home)가 HOME 을
# 강제로 /root 로 덮어쓰므로 -E 는 신뢰할 수 없다. 항상 getent 로 직접 계산한다.
if [ -z "$SUDO_USER" ]; then
    echo "Error: sudo 로 실행해주세요."
    exit 1
fi
HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
export HOME

echo ""
echo "=========================================="
echo "  Docker Engine 설치 시작"
echo "=========================================="
echo ""

# 1. Docker apt 저장소 등록 (docker-desktop-install.sh 와 동일 소스 재사용/생성)
echo "[1/5] Docker apt 저장소 확인..."
if [ ! -f /etc/apt/sources.list.d/docker.sources ]; then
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
fi
sudo apt-get update
echo "[1/5] 완료"

# 2. Docker Engine 설치 (dockerd, cli, containerd, buildx, compose 플러그인)
echo "[2/5] Docker Engine 패키지 설치..."
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
echo "[2/5] 완료"

# 3. dockerd 서비스 활성화 (로그인 세션과 무관하게 부팅 시 자동 기동)
echo "[3/5] docker.service 활성화..."
sudo systemctl enable --now docker.service containerd.service
echo "[3/5] 완료"

# 4. 실제 유저를 docker 그룹에 추가 (root/sudo 없이 docker 명령 사용 가능하도록)
echo "[4/5] $SUDO_USER 유저를 docker 그룹에 추가..."
sudo usermod -aG docker "$SUDO_USER"
echo "[4/5] 완료 (그룹 반영을 위해 재로그인 또는 관련 서비스 재시작 필요)"

# 5. 기본 docker context 를 엔진(default, /var/run/docker.sock) 으로 전환
#    Docker Desktop 이 설치돼 있으면 currentContext 가 desktop-linux 로 잡혀 있어
#    시스템 서비스(예: GitHub Actions self-hosted runner)가 데스크톱 소켓을 찾다 실패한다.
echo "[5/5] 기본 docker context 를 'default' 로 전환..."
sudo -u "$SUDO_USER" HOME="$HOME" docker context use default
echo "[5/5] 완료"

echo ""
echo "=========================================="
echo "  Docker Engine 설치 완료!"
echo "=========================================="
echo "- 그룹 반영 확인: sg docker -c 'docker run --rm hello-world' (재로그인 전 임시 확인용)"
echo "- 완전히 반영하려면 로그아웃 후 재로그인 (또는 재부팅) 하세요."
echo "- self-hosted GitHub Actions runner 를 systemd 서비스로 쓰고 있다면,"
echo "  그룹/컨텍스트 변경을 반영하도록 해당 서비스도 재시작하세요:"
echo "    sudo systemctl restart actions.runner.<...>.service"
echo "- 소켓 확인: docker context ls  (default * 가 /var/run/docker.sock 을 가리켜야 함)"
echo ""
