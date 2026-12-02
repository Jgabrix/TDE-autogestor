# Otimização de consultas: EXPLAIN antes e depois

Ambiente de medição: MySQL 8.0.46, carga de `sql/02_carga_dados.sql` (10.000 clientes, 3.010 veículos,
12.012 ordens de serviço, ~10.800 itens de peças, ~10.800 itens de serviços, ~8.400 pagamentos).
Tempo = tempo total de `EXPLAIN ANALYZE`, melhor de 9 execuções. Os tempos variam por máquina; o que
importa é o tipo de acesso e a quantidade de linhas lidas. Para reproduzir: rode `07_consultas.sql`
(antes), depois `08_indices.sql` (depois, a saída aparece no final do arquivo).

| Consulta | Índice criado | Tipo de acesso (antes → depois) | Linhas lidas, estimativa (antes → depois) | Tempo (antes → depois) |
|---|---|---|---|---|
| 1. Histórico de ordens do mês | `ix_os_data_status (data_abertura, status)` — composto | `ALL` + filesort → `range` com leitura invertida | 12.249 → 240 | 5,14 ms → 2,01 ms |
| 2. Faturamento por mecânico | `ix_os_status_mec_valor (status, id_mecanico, valor_total)` — cobertura | `ALL` + tabela temporária → `ref` com `Using index` | 12.249 → 30 mecânicos × ~349 | 17,7 ms → 8,68 ms |
| 7. Recebido por mês e forma | `ix_pagamentos_cobertura (data_pagamento, forma_pagamento, id_os, valor_pago)` — cobertura | `ALL` → `range` com `Using index` | 8.450 → 1.745 | 6,03 ms → 4,06 ms |
| 10. Clientes com mais de uma ordem | `ix_os_veiculo_cobertura (id_veiculo, data_abertura, valor_total)` — cobertura | `ALL` → `index` com `Using index` | 12.249 → 12.249 (sem ir à tabela) | 32,8 ms → 19,7 ms |
| 11. Busca de cliente por prefixo do nome | `ix_clientes_nome (nome)` — simples | `ALL` + filesort → `range` | 9.909 → 10 | 3,32 ms → 0,03 ms |
| 12. Produtividade de um mecânico no período | `ix_os_mecanico_data (id_mecanico, data_abertura)` — composto | `ref` por FK → `range` | 405 → 85 | 0,37 ms → 0,12 ms |

## Por que cada coluna está no índice

- **Composto (igualdade antes, faixa depois):** na consulta 12, `id_mecanico` é filtrado por igualdade e
  `data_abertura` por faixa; nessa ordem o índice encolhe a busca ao máximo. Na consulta 1 só há faixa
  em `data_abertura`, que também entrega o `ORDER BY ... DESC` sem ordenar de novo.
- **Cobertura:** as colunas filtradas, agrupadas e somadas estão todas no índice, então o MySQL não lê a
  tabela (`Using index`). Foi o que reduziu o tempo das consultas 2, 7 e 10.
- **Simples:** na consulta 11, `LIKE 'Cliente 0091%'` (prefixo fixo) usa o índice como faixa e já devolve
  ordenado por `nome`.

## Índices com ganho pequeno

`ix_os_servicos_cobertura` (consulta 5: 31,7 ms → 24,0 ms) e `ix_os_pecas_cobertura` (consulta 8:
37,2 ms → 32,6 ms) substituem o índice que o MySQL já criaria para a chave estrangeira e acrescentam as
colunas somadas. O ganho é de 12 a 24 por cento.

## Observação sobre `ix_pecas_estoque`

Foi removido. A condição `estoque_atual <= estoque_minimo` compara duas colunas da mesma linha, e um
índice B-tree não consegue usar isso como faixa; o `EXPLAIN` continuava em `ALL`.
