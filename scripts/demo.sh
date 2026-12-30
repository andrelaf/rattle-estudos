#!/usr/bin/env bash
# Demo: verifica a busca binária provada em AnTT (demo/) e depois mostra o AnTT
# recusando uma versão com um erro clássico, `lo = meio` no lugar de `lo = meio + 1`.
# Precisa só do antt (cerca de 9 GiB para montar), não do compilador da Rattle.
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "${ANTT:-}" ]; then
  antt=$ANTT
elif [ -x "$raiz/third_party/rattle/antt/target/release/antt" ]; then
  antt=$raiz/third_party/rattle/antt/target/release/antt
else
  antt=$raiz/third_party/rattle/rattle/build/cargo/release/antt
fi
[ -x "$antt" ] || { echo "antt não encontrado em $antt. Veja AMBIENTE.md, passo 2." >&2; exit 2; }

echo "== 1. A demo como está: todas as provas devem passar"
(cd "$raiz/demo" && "$antt" check --no-cache src)

echo
echo "== 2. A mesma demo com lo = meio no lugar de lo = meio + 1: o AnTT deve recusar"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/src"
cp "$raiz/demo/src/"*.antt "$tmp/src/"
sed "s#\.\./third_party#$raiz/third_party#g" "$raiz/demo/antt-project.json" > "$tmp/antt-project.json"
sed -i 's#(hi - lo) / 2 + 1#(hi - lo) / 2#g' "$tmp/src/BuscaBinaria.antt"
if (cd "$tmp" && "$antt" check --no-cache src) > "$tmp/saida.txt" 2>&1; then
  echo "ERRO: a versão quebrada passou, e não devia." >&2
  exit 1
fi
grep -E 'TacticRefused|TypeMismatch' "$tmp/saida.txt" | cut -c1-400
echo
echo "Recusada, como esperado. Com hi = 1 e lo = 0, o meio é 0 e o intervalo não encolhe:"
echo "o laço nunca terminaria. A prova de terminação (hi - lo ≤ k) é a que falha."
