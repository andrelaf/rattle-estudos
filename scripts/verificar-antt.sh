#!/usr/bin/env bash
# Verifica o módulo 1 (AnTT puro). Sai com 0 só se todas as provas forem aceitas.
# Usa o antt que o bootstrap da Rattle compila. Para usar outro, defina ANTT.
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
antt=${ANTT:-$raiz/third_party/rattle/rattle/build/cargo/release/antt}
[ -x "$antt" ] || { echo "antt não encontrado em $antt. Veja AMBIENTE.md." >&2; exit 2; }
cd "$raiz/antt"
exec "$antt" check --no-cache src
