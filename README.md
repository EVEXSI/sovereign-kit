# SOVEREIGN KIT
### Agent stack that runs with or without providers being tokened in

*Built December 17, 2026. Proven live: the local rung answered `SOVEREIGN_RUNG_OK` through the
same OpenAI-compatible endpoint Hermes's fallback chain targets.*

## The ladder (highest intelligence → last breath)

| Rung | Provider | Needs a token? | Status on this box |
|---|---|---|---|
| 1 | NVIDIA NIM — `z-ai/glm-5.3-flash` | NVIDIA_API_KEY | ✅ primary, verified |
| 2 | Nous — `z-ai/glm-5.3` | Portal OAuth + credits | ✅ wired (402 self-heals on credit reset) |
| 3 | NVIDIA — `nemotron-3.5-super-vl-120b-a12b` | same NVIDIA key | ✅ smoke-tested |
| 4 | **Local Ollama — `qwen2.5:0.5b-instruct`** | **none** | ✅ **live-proven on 4 vCPU / 3 GB, no GPU** |

Design law: **maximum intelligence when tokens exist, minimal life when they don't.**
No local model on this hardware is a genius. It doesn't have to be — it only has to keep the
agent alive (log, ledger, triage, compose) until any tokened provider returns. The intelligence
lives in the scaffold (Hermes + skills + tools + hash-chained memory); the weights are just
oxygen tanks.

## What's wired into Hermes here (already done, config-verified, 0 errors)
- `custom_providers`: `local-ollama` → `http://127.0.0.1:11434/v1`, model `qwen2.5:0.5b-instruct`
- `fallback_model`: nous → nvidia/nemotron → **custom:local-ollama** (dormant until rungs 1-3 fail)
- Timeouts: 600s on nvidia + nous (stream-stale kills cured)

## Deploy elsewhere (Vultr / any box)
```bash
bash sovereign_install.sh          # rootless install to /opt/data/ollama, RAM-guarded
bash sovereign_health.sh           # prints the ladder: which rungs answer right now
```

## RAM ledger (measured on this box)
- Idle serve + 0.5B model: ~0.5 GB · Peak inference: ~0.7 GB · Box avail: ~1.9 GB → headroom stays ~1.4 GB
- Kill switch: `pkill -x ollama` · Models live on durable disk (`/opt/data/ollama/models`)

---
© 2026 Steven V. Crawford-Maggard / EvezArt · CC-BY-4.0
