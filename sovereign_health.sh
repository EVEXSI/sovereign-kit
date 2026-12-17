#!/usr/bin/env bash
# sovereign_health.sh — print which rungs of the intelligence ladder answer RIGHT NOW
# © 2026 Steven V. Crawford-Maggard / EvezArt (CC-BY-4.0)
set -uo pipefail
say() { printf '%-28s %s\n' "$1" "$2"; }

# rung 1+3: NVIDIA (one key, two models)
if [ -f /opt/data/.env ]; then K=$(grep -E '^NVIDIA_API_KEY=' /opt/data/.env | head -1 | cut -d= -f2); fi
if [ -n "${K:-}" ]; then
  R=$(curl -sS -m 30 https://integrate.api.nvidia.com/v1/chat/completions -H "Authorization: Bearer $K" -H "Content-Type: application/json" \
    -d '{"model":"z-ai/glm-5.3-flash","messages":[{"role":"user","content":"say OK"}],"max_tokens":512}' 2>/dev/null)
  echo "$R" | grep -q choices && say "rung1 nvidia/glm-5.3-flash" "UP" || say "rung1 nvidia/glm-5.3-flash" "DOWN"
  R2=$(curl -sS -m 40 https://integrate.api.nvidia.com/v1/chat/completions -H "Authorization: Bearer $K" -H "Content-Type: application/json" \
    -d '{"model":"nvidia/nemotron-3.5-super-vl-120b-a12b","messages":[{"role":"user","content":"say OK"}],"max_tokens":512}' 2>/dev/null)
  echo "$R2" | grep -q choices && say "rung3 nvidia/nemotron-120b" "UP" || say "rung3 nvidia/nemotron-120b" "DOWN"
else say "nvidia key" "ABSENT"; fi

# rung 2: nous (credential-pool / portal; healthy if no fresh 402 in errors.log)
T=$(grep -h 'code.: .402\|status.: 402' /opt/data/logs/errors.log 2>/dev/null | tail -1 | grep -oE '^2026-12-[0-9]+ [0-9:]+' | head -1)
NOW=$(date '+%Y-12-%d %H'); [ "${T:0:9}" = "$(date '+%Y-12-%d')" ] && say "rung2 nous/glm-5.3" "CHECK (402 today at ${T#* })" || say "rung2 nous/glm-5.3" "likely UP (no fresh 402)"

# rung 4: local ollama
if curl -sS -m 5 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
  R4=$(curl -sS -m 60 http://127.0.0.1:11434/v1/chat/completions -H "Content-Type: application/json" \
    -d '{"model":"qwen2.5:0.5b-instruct","messages":[{"role":"user","content":"say OK"}],"max_tokens":512}' 2>/dev/null)
  echo "$R4" | grep -q choices && say "rung4 LOCAL (tokenless)" "UP — sovereign" || say "rung4 LOCAL (tokenless)" "serving but model failed"
else say "rung4 LOCAL (tokenless)" "down — start: OLLAMA_MODELS=/opt/data/ollama/models /opt/data/ollama/bin/ollama serve &"
fi
free -m | awk 'NR==2{printf "RAM: %sMB available\n",$7}'
