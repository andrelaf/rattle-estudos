#!/usr/bin/env bash
# Verifica o módulo 1 (AnTT puro). Sai com 0 só se todas as provas forem aceitas.
# Usa o antt montado só com cargo (AMBIENTE.md, passo 2) ou o do bootstrap da Rattle.
# Para usar outro, defina ANTT.
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "${ANTT:-}" ]; then
  antt=$ANTT
elif [ -x "$raiz/third_party/rattle/antt/target/release/antt" ]; then
  antt=$raiz/third_party/rattle/antt/target/release/antt
else
  antt=$raiz/third_party/rattle/rattle/build/cargo/release/antt
fi
[ -x "$antt" ] || { echo "antt não encontrado em $antt. Veja AMBIENTE.md." >&2; exit 2; }
cd "$raiz/antt"
exec "$antt" check --no-cache src
