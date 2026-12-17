#!/usr/bin/env bash
# sovereign_install.sh — rootless Ollama install + tiny-model pull for the last-resort rung
# Idempotent. RAM-guarded. No systemd required. © 2026 Steven V. Crawford-Maggard / EvezArt (CC-BY-4.0)
set -euo pipefail
BASE=/opt/data/ollama
AVAIL=$(free -m | awk 'NR==2{print $7}')
echo "[sovereign] RAM avail: ${AVAIL}MB"
if [ "$AVAIL" -lt 1200 ]; then echo "[sovereign] ABORT: need >=1200MB headroom"; exit 1; fi

if [ ! -x "$BASE/bin/ollama" ]; then
  mkdir -p "$BASE" && cd "$BASE"
  TAG=$(curl -sS -m 30 https://api.github.com/repos/ollama/ollama/releases/latest | python3 -c "import json,sys;print(json.load(sys.stdin)['tag_name'])")
  curl -sSL -C - -o ollama.tar.zst "https://github.com/ollama/ollama/releases/download/${TAG}/ollama-linux-amd64.tar.zst"
  # decompress: prefer system zstd, else build it once from source
  if ! command -v zstd >/dev/null 2>&1; then
    if [ ! -x "$BASE/zstd-1.5.7/programs/zstd" ]; then
      curl -sSL -m 120 -o zstd.tar.gz https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz
      tar xzf zstd.tar.gz && rm zstd.tar.gz
      make -C zstd-1.5.7/programs -j4 >/dev/null 2>&1
    fi
    ZSTD="$BASE/zstd-1.5.7/programs/zstd"
  else ZSTD=zstd; fi
  "$ZSTD" -dc ollama.tar.zst | tar xf - && rm -f ollama.tar.zst
fi
echo "[sovereign] ollama: $("$BASE/bin/ollama" --version 2>&1 | tail -1)"

mkdir -p /opt/data/ollama/models
export OLLAMA_MODELS=/opt/data/ollama/models
"$BASE/bin/ollama serve" >/tmp/ollama_serve.log 2>&1 &
SPID=$!; sleep 5
"$BASE/bin/ollama" pull qwen2.5:0.5b-instruct
R=$(curl -sS -m 120 http://127.0.0.1:11434/v1/chat/completions -H "Content-Type: application/json" \
  -d '{"model":"qwen2.5:0.5b-instruct","messages":[{"role":"user","content":"Reply with exactly: SOVEREIGN_RUNG_OK"}],"max_tokens":20}')
echo "$R" | python3 -c "import json,sys;d=json.load(sys.stdin);print('[sovereign] local rung says:',d['choices'][0]['message']['content'].strip())"
echo "[sovereign] leaving serve RUNNING (pid $SPID). Kill switch: pkill -x ollama"
