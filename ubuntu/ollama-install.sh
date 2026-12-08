#!/bin/bash

# =========================================================================
# =  Ollama 설치 스크립트 (systemd 서비스, Meshnet 원격 접속용)            =
# =  실행: sudo bash ollama-install.sh                                     =
# =  참고: https://docs.ollama.com/linux                                   =
# =                                                                        =
# =  공식 install.sh 로 설치하면 AMD GPU를 감지해 Ollama 전용 ROCm         =
# =  라이브러리를 함께 받는다 (시스템 ROCm 설치는 필요 없음).              =
# =  Mac 에서 Meshnet 으로 접속할 수 있도록 systemd override 로            =
# =  OLLAMA_HOST 를 외부 바인딩하고, Claude Code 가 요구하는 큰 컨텍스트   =
# =  길이를 기본값으로 지정한다.                                           =
# =                                                                        =
# =  주의: Ollama API 에는 인증이 없다. 그래서 부팅 자동 시작은 끄고,      =
# =  서빙은 ollama-up(ufw 로 11434 를 Meshnet 에서만 허용 후 시작) /       =
# =  ollama-down(중지 + 규칙 해제) 으로만 한다 (ubuntu/.zshrc.ubuntu).     =
# =                                                                        =
# =  환경변수로 조정 가능:                                                 =
# =    OLLAMA_BIND=<ip>:<port>   (기본 0.0.0.0:11434)                      =
# =    OLLAMA_CTX=<tokens>       (기본 65536)                              =
# =========================================================================

set -e

# 반드시 sudo 로 실행할 것: sudo bash ollama-install.sh
if [ "$(id -u)" -ne 0 ]; then
    echo "Error: sudo bash ollama-install.sh 로 실행해주세요."
    exit 1
fi

OLLAMA_BIND="${OLLAMA_BIND:-0.0.0.0:11434}"
OLLAMA_CTX="${OLLAMA_CTX:-65536}"
OVERRIDE_DIR="/etc/systemd/system/ollama.service.d"
OVERRIDE_FILE="$OVERRIDE_DIR/override.conf"
HEALTH_URL="http://localhost:${OLLAMA_BIND##*:}/api/version"
HEALTH_RETRIES=15

echo ""
echo "=========================================="
echo "  Ollama 설치 시작"
echo "=========================================="
echo ""

# 1. Ollama 설치 (공식 스크립트: 바이너리 + ollama 유저 + systemd 서비스)
echo "[1/3] Ollama 설치..."
if command -v ollama &>/dev/null; then
    echo "  이미 설치되어 있습니다: $(ollama --version 2>/dev/null | head -1)"
    echo "  (업데이트하려면 curl -fsSL https://ollama.com/install.sh | sh 재실행)"
else
    curl -fsSL https://ollama.com/install.sh | sh
fi
echo "[1/3] 완료"

# 2. systemd override: 원격 바인딩 + 컨텍스트 길이
echo "[2/3] systemd 설정 ($OVERRIDE_FILE)..."
mkdir -p "$OVERRIDE_DIR"
cat > "$OVERRIDE_FILE" <<EOF
[Service]
Environment="OLLAMA_HOST=$OLLAMA_BIND"
Environment="OLLAMA_CONTEXT_LENGTH=$OLLAMA_CTX"
EOF
systemctl daemon-reload
# 부팅 시 자동 시작하지 않음: 방화벽 없이 외부 바인딩으로 뜨는 것을 막고,
# 서빙은 ollama-up / ollama-down (ubuntu/.zshrc.ubuntu) 으로만 켜고 끈다.
systemctl disable ollama >/dev/null 2>&1 || true
echo "  OLLAMA_HOST=$OLLAMA_BIND, OLLAMA_CONTEXT_LENGTH=$OLLAMA_CTX, 부팅 자동 시작 해제"
echo "[2/3] 완료"

# 3. 서버 응답 확인 (localhost 에서만 확인 후 다시 중지)
echo "[3/3] 서버 응답 확인..."
systemctl restart ollama
for _ in $(seq 1 "$HEALTH_RETRIES"); do
    if curl -fsS "$HEALTH_URL" >/dev/null 2>&1; then
        echo "  응답 OK: $(curl -fsS "$HEALTH_URL")"
        break
    fi
    sleep 1
done
if ! curl -fsS "$HEALTH_URL" >/dev/null 2>&1; then
    echo "  Warning: $HEALTH_URL 응답 없음. journalctl -u ollama 로 로그를 확인하세요."
fi
systemctl stop ollama
echo "[3/3] 완료"

echo ""
echo "=========================================="
echo "  Ollama 설치 완료!"
echo "=========================================="
echo "- 서빙 시작/종료: ollama-up / ollama-down  (ufw 로 11434 를 Meshnet 에서만 허용, 종료 시 해제)"
echo "- 모델 받기: ollama-up 후 ollama pull gpt-oss:20b   (다른 모델은 ~/.zshrc.local 의 LLM_MODEL 로 지정)"
echo "- GPU 사용 확인: ollama ps  (PROCESSOR 열이 GPU 인지 확인)"
echo "- Mac 에서 접속: Mac ~/.zshrc.local 에 export OLLAMA_URL=http://<이 기기 Meshnet 호스트>:11434"
echo ""
