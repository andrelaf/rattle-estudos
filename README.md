# rattle-estudos

Exercícios resolvidos e comentados para aprender a [Rattle](https://github.com/anthropics/rattle), a linguagem parecida com Rust que a Anthropic publicou em dezembro de 2026. Na Rattle, cada função pode ter um contrato, escrito em AnTT (o assistente de provas da Anthropic), e o build só passa se o contrato for provado.

O objetivo é entender, com código que compila e verifica de verdade, três coisas:

1. Como se escreve um contrato e o que ele garante.
2. Como se prova um contrato: táticas, invariantes de laço e lemas por indução.
3. Como a prova substitui checagens em tempo de execução, como a de limites de um vetor.

## A linguagem em poucas linhas

- **Sintaxe e tipos:** os do Rust, com dono único, `&` e `&mut`, traits, genéricos, `async`.
- **Contratos:** `requires { P }` é o que quem chama prova; `ensures { Q }` é o que a função garante. `P` e `Q` são proposições do AnTT.
- **Operadores viram provas:** `a + b`, `v[i]` e `x as u8` não têm checagem em tempo de execução. O build exige provar que não há overflow nem índice fora dos limites.
- **Do código ao executável:** as provas são sobre a MIR do compilador, e o backend verificado leva a garantia até o executável x86-64 Linux.
- **Saída de emergência:** `rattle build --unproved` pula as provas. Aí a Rattle não garante nada, nem para código seguro.

```rattle
#[total]
pub fn maior(x: u8, y: u8) -> u8
    ensures { result ≡ specs.maior x y }
{
    if x < y { y } else { x }
}
```

## Demo rápida, sem o compilador

A pasta `demo/` tem uma busca binária escrita e provada só em AnTT. Para rodar, basta montar o AnTT: cerca de 9 GiB de memória e 15 minutos, sem os 32 GiB do compilador da Rattle.

```sh
git submodule update --init --depth 1
(cd third_party/rattle/antt && cargo build --release -p antt)
./scripts/demo.sh
```

O que a demo mostra:

- **O algoritmo:** o mesmo laço de `binary_search_by` da biblioteca padrão da Rattle, com `lo`, `hi` e `meio = lo + (hi - lo) / 2`.
- **O contrato provado:** se a lista está ordenada, um `achou i` aponta uma posição dentro da lista que guarda o alvo, um `falta i` garante que o alvo não está na lista, e se o alvo está na lista a busca acha.
- **Sem índice fora da lista:** o meio sempre fica abaixo do tamanho, que é a prova que a Rattle exige para `xs[meio]` sem checagem.
- **Terminação:** o laço sempre termina, provado por uma medida (`hi - lo`) que encolhe a cada volta.
- **Um erro recusado:** o script troca `lo = meio + 1` por `lo = meio`, o erro clássico que trava o laço, e o AnTT recusa a prova mostrando o caso que falha (`lo = 0`, `hi = 1`).

A demo **não gera executável**. O AnTT calcula a função dentro das provas (por exemplo, `busca [1, 3, 5, 7, 9, 11] 7 ≡ achou 3`), mas transformar o código num binário é trabalho do compilador da Rattle, que é o que pede os 32 GiB.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `demo/` | Demo: busca binária com contrato provado, só em AnTT |
| `antt/` | Módulo 1: exercícios só de AnTT, a linguagem dos contratos e das provas |
| `exercicios/m2_dialeto_rust/` | Rust comum provado seguro, sem contratos |
| `exercicios/m3_contratos/` | Os primeiros contratos e o overflow como obrigação de prova |
| `exercicios/m4_lacos/` | Invariantes e medidas de laços |
| `exercicios/m5_limites/` | Acesso a vetor sem checagem de limites |
| `third_party/rattle/` | O repositório oficial, como submódulo |
| `scripts/` | `demo.sh` e `verificar-antt.sh` |

Cada crate Rattle segue o padrão oficial: `src/` tem o código e os contratos, `specs/` o vocabulário dos contratos em AnTT, `proofs/` as provas.

## Como rodar

O passo a passo está em [AMBIENTE.md](AMBIENTE.md). Em resumo:

```sh
git submodule update --init --depth 1
./scripts/demo.sh                                # demo
./scripts/verificar-antt.sh                      # módulo 1
bazel build //exercicios/...                     # módulos 2 a 5, depois do bootstrap
```

## Trilha

A trilha completa, com o que vem nas próximas rodadas, está em [TRILHA.md](TRILHA.md).

## O que foi verificado

| Módulo | Situação |
|---|---|
| Demo (busca binária) | Verificado: `antt check --no-cache` aceita as 17 declarações, e a versão com `lo = meio` é recusada |
| 1. AnTT puro | Verificado: `antt check --no-cache` aceita as 18 declarações, e uma prova errada de propósito é recusada |
| 2 a 5. Rattle | Escritos a partir dos exemplos oficiais (`docs/GUIDE.md`, `skills/rattle/SKILL.md`, `tests/`), mas **ainda não passaram pelo compilador** |

Os módulos 2 a 5 ficaram sem verificar porque o bootstrap do compilador não coube na máquina onde o repositório foi montado (4 núcleos e 15 GiB, contra os 12 núcleos e 32 GiB recomendados). Espere ajustes de nomes de metas e de lemas na primeira rodada de `bazel build`. Este é o primeiro passo da próxima rodada.

## Limitações da Rattle

Do README e do modelo de ameaças oficiais:

- **Prévia de pesquisa:** sem auditoria de segurança, sem manutenção e sem aceitar contribuições. Não serve para produção.
- **Uma plataforma:** só x86-64 Linux, sem glibc, um processo de usuário.
- **Compilador pesado:** não há binário pronto. O bootstrap leva horas e pede 32 GiB de memória.
- **Front end confiável, não provado:** a tradução do código-fonte para a MIR não é verificada e pode, em tese, compilar errado sem aviso.
- **O que a prova não cobre:** falta de pilha ou de memória, tempo de execução e canais laterais, e código estrangeiro (C), cujo contrato vira axioma.
- **Modelo da máquina:** as provas terminam num modelo de x86 e Linux, testado mas não provado igual ao real.
- **Cache:** cache do AnTT ou do Bazel vindo de fonte não confiável pode fazer uma prova falsa passar.
- **Contrato fraco ainda prova:** um contrato pode ser fraco demais e passar. Enfraquecer um contrato não pode virar atalho para corrigir um bug.
- **Biblioteca incompleta:** a maior parte da biblioteca padrão é provada segura, mas ainda não tem contratos funcionais.

## Licença

Os exercícios estão sob a licença Apache 2.0, a mesma da Rattle. O repositório oficial entra como submódulo, com a própria licença e os próprios avisos.
