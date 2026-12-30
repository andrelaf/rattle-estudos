# Montando o ambiente

A Rattle não tem binário pronto: o compilador é escrito em Rattle e se compila a partir do AnTT (o bootstrap). O repositório oficial entra aqui como submódulo, em `third_party/rattle`, fixado no commit que estes exercícios usam.

## Requisitos (do README oficial)

- Linux x86-64 com AVX2. É a única plataforma suportada.
- Para o bootstrap: 32 GiB de memória, cerca de 10 GB de disco, de 4 a 6 horas em 12 núcleos.
- Para só o AnTT (demo e módulo 1): cerca de 9 GiB de memória e 15 minutos.
- `rustup`, `gcc`, Bash 4.4+, coreutils 8.31+ e o [Bazelisk](https://bazel.build/install/bazelisk) instalado como `bazel`.

No Windows, use uma VM ou WSL2 com memória suficiente.

## 1. Clonar com o submódulo

```sh
git clone https://github.com/andrelaf/rattle-estudos
cd rattle-estudos
git submodule update --init --depth 1
```

## 2. Só o AnTT (basta para a demo e o módulo 1)

```sh
cd third_party/rattle/antt
cargo build --release -p antt
cd ../../..
./scripts/demo.sh             # a demo da busca binária
./scripts/verificar-antt.sh   # o módulo 1
```

Os dois scripts acham o `antt` montado aqui sozinhos. Numa máquina de 4 núcleos e 15 GiB, a montagem levou 16 minutos e a memória da máquina ficou abaixo de 8 GiB. Depois disso, cada verificação leva cerca de um segundo.

## 3. O compilador da Rattle (módulos 2 em diante)

```sh
cd third_party/rattle/rattle
(cd ../antt && rustup target add x86_64-unknown-linux-musl)
./bootstrap.sh        # horas; pode ficar em silêncio por uma hora
ls build/rattle       # o compilador
```

O bootstrap também deixa o `antt` em `build/cargo/release/antt`, que é o que `scripts/verificar-antt.sh` usa por padrão.

## 4. Verificar um exercício

Da raiz deste repositório:

```sh
bazel build //exercicios/m3_contratos:contratos     # compila e prova
bazel run //exercicios/m3_contratos:contratos.dev   # só o que mudou, com as metas abertas
bazel run //exercicios/m2_dialeto_rust:extrato      # roda o binário
```

O build só termina com sucesso se todas as provas forem aceitas. A primeira vez verifica a lógica e a biblioteca padrão, o que leva vários minutos.

## Rede bloqueada

Se a sua rede não alcança `releases.bazel.build` ou `bcr.bazel.build`, os mesmos arquivos estão no GitHub:

```sh
echo 'BAZELISK_BASE_URL=https://github.com/bazelbuild/bazel/releases/download' >> ~/.bazeliskrc
echo 'common --registry=https://raw.githubusercontent.com/bazelbuild/bazel-central-registry/main' >> user.bazelrc
cp user.bazelrc third_party/rattle/rattle/user.bazelrc
```
