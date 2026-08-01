#!/bin/bash

# =========================================================================
# =  AMD ROCm 설치 스크립트 (Ubuntu 26.04 apt 네이티브 패키지)             =
# =  실행: sudo bash rocm-install.sh                                       =
# =  참고: https://rocm.docs.amd.com/en/latest/install/rocm.html           =
# =                                                                        =
# =  주의: AMD GPU(RDNA3/RDNA4, RX 7000/9000 시리즈)가 있는 머신에서만     =
# =  의미가 있는 하드웨어 종속 스크립트입니다.                             =
# =                                                                        =
# =  Ubuntu 26.04부터 표준 저장소에 rocm 메타패키지가 포함되어             =
# =  amdgpu-install 스크립트 없이 apt만으로 설치 가능하다 (ROCm 7.1.0).    =
# =  커널 내장 amdgpu 드라이버(KFD 포함)를 그대로 사용하므로 DKMS/커널     =
# =  모듈 빌드가 불필요하다. RX 9070 XT(gfx1201)는 ROCm 7.0+에서 공식      =
# =  지원된다.                                                             =
# =========================================================================

set -e

# 반드시 sudo 로 실행할 것: sudo bash rocm-install.sh
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: sudo bash rocm-install.sh 로 실행해주세요."
    exit 1
fi

if [ -z "$SUDO_USER" ]; then
    echo "Error: sudo 로 실행해주세요."
    exit 1
fi
HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
export HOME

echo ""
echo "=========================================="
echo "  ROCm 설치 시작"
echo "=========================================="
echo ""

# 1. rocm 메타패키지 설치 (런타임, 라이브러리, 도구 일체)
# rocm-smi 는 rocm 메타패키지에 포함되지 않아 별도로 명시한다.
echo "[1/3] rocm 패키지 설치..."
sudo apt update
sudo apt install -y rocm rocm-dev rocm-smi
echo "[1/3] 완료"

# 2. 실제 유저를 render/video 그룹에 추가 (GPU 장치(/dev/kfd, /dev/dri) 접근 권한)
echo "[2/3] $SUDO_USER 유저를 render/video 그룹에 추가..."
sudo usermod -aG render,video "$SUDO_USER"
echo "[2/3] 완료 (그룹 반영을 위해 재로그인 필요)"

# 3. 설치 확인
echo "[3/3] 설치 확인..."
if command -v rocminfo &>/dev/null; then
    echo "  rocminfo, rocm-smi 설치됨"
else
    echo "  Warning: rocminfo 를 찾을 수 없습니다. PATH 재설정 후 확인 필요 (/opt/rocm/bin)"
fi
echo "[3/3] 완료"

echo ""
echo "=========================================="
echo "  ROCm 설치 완료!"
echo "=========================================="
echo "- 로그아웃 후 재로그인해야 render/video 그룹 권한이 적용됩니다."
echo "- 확인: rocminfo 로 GPU 인식 확인, rocm-smi 로 상태 확인"
echo "- 참고: Ubuntu 26.04 apt 패키지는 ROCm 7.1.0으로 최신(7.2.x)보다 약간 뒤처져 있습니다."
echo "  최신 기능이 필요하면 AMD 공식 amdgpu-install 스크립트를 사용하세요."
echo ""
