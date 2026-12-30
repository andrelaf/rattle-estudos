# Trilha de estudo

Cada módulo usa só o que os anteriores ensinaram. A coluna "Situação" diz o que já está resolvido e verificado neste repositório.

| Módulo | Tema | O que se aprende | Situação |
|---|---|---|---|
| 1 | AnTT puro | Definições, `abbrev`, `refl`, `omega`, `grind`, indução por recursão, proposições como tipos | Resolvido e verificado |
| 2 | Dialeto Rust | Rust comum que a Rattle prova seguro quanto à memória, sem contratos | Escrito, falta verificar com o compilador |
| 3 | Contratos | `requires`, `ensures` com nome, `#[total]`, specs em AnTT, overflow como obrigação de prova, `prove!` | Escrito, falta verificar com o compilador |
| 4 | Laços | Invariantes, medidas de terminação, lemas por indução na tática padrão | Escrito, falta verificar com o compilador |
| 5 | Limites | Eliminar checagem de limites: a prova sai da função e vai para quem chama | Escrito, falta verificar com o compilador |
| 6 | Tipos com invariante | Campos `ghost`, `Model`, tipos lineares e `Drop` | Próxima rodada |
| 7 | Metas abertas | Ler a saída de `.dev`, responder uma meta à mão, quebrar o código de propósito | Próxima rodada |
| 8 | IO e claims | O contrato de `main`, `requires io`, o exemplo `cat` | Próxima rodada |
| 9 | Threads | `Mutex` com níveis e ausência de deadlock (exemplo `counter`) | Próxima rodada |
| 10 | `unsafe` e ponteiros | Provas à mão em lógica de separação (`docs/BY_HAND.md`) | Próxima rodada |
| 11 | Projeto final | Uma estrutura pequena com especificação própria, por exemplo uma fila circular ou busca binária | Próxima rodada. A busca binária já existe só em AnTT, em `demo/` |


## Como estudar cada módulo

1. Leia o código e os comentários do exercício resolvido.
2. Rode a verificação e veja passar.
3. Quebre de propósito: troque um `<` por `≤`, tire um caso do invariante, enfraqueça um `ensures`. Veja a meta que fica aberta e a mensagem.
4. Refaça o exercício do zero numa pasta nova, sem olhar a solução.

## Leituras, na ordem

1. `third_party/rattle/rattle/docs/GUIDE.md`: o guia da linguagem, curto.
2. `third_party/rattle/skills/rattle/SKILL.md`: o que o guia deixa você descobrir sozinho. Vale para pessoas, não só para agentes.
3. `third_party/rattle/antt/docs/primer.md`: o AnTT em profundidade, para o módulo 1 e para provas mais longas.
4. `third_party/rattle/rattle/docs/THREAT_MODEL.md`: o que uma prova garante e o que fica de fora.
