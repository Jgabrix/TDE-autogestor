# Dicionário de dados e normalização

O esquema usa InnoDB, chaves primárias inteiras e chaves estrangeiras explícitas. As tabelas mantêm fatos de uma entidade ou relacionamento; valores históricos cobrados nas OS são preservados mesmo se o catálogo mudar.

## Tabelas

| Tabela | Descrição e regras principais |
| --- | --- |
| `clientes` | Proprietários. `id_cliente` é PK; `nome`, `cpf` e `telefone` são obrigatórios; CPF é único; e-mail é opcional e único; `data_cadastro` é automático. |
| `veiculos` | Veículos de clientes. `id_veiculo` é PK; `id_cliente` é FK; `placa` é única; ano deve estar entre 1950 e 2030 e quilometragem não pode ser negativa. |
| `mecanicos` | Técnicos responsáveis por OS. CPF é único; comissão é DECIMAL entre 0 e 50%; `ativo` indica disponibilidade. |
| `fornecedores` | Empresas fornecedoras. CNPJ é único; razão social e telefone são obrigatórios. |
| `pecas` | Catálogo e saldo de estoque. SKU é único; fornecedor é FK; custo e venda usam DECIMAL; preços devem ser positivos e saldos não negativos. |
| `servicos` | Catálogo de mão de obra. Descrição é única; valor e tempo estimado devem ser positivos. |
| `ordens_servico` | Cabeçalho de cada OS. Liga um veículo e um mecânico; status segue o ENUM; datas registram abertura e fechamento; total usa DECIMAL. |
| `os_pecas` | Associativa N:N entre OS e peças. PK composta `(id_os, id_peca)`; registra quantidade e preço unitário aplicado na data do serviço. Triggers controlam estoque e total. |
| `os_servicos` | Associativa N:N entre OS e serviços. PK composta `(id_os, id_servico)`; preserva valor cobrado e tempo executado. Triggers atualizam o total da OS. |
| `pagamentos` | Parcelas/pagamentos de OS. Cada linha é um pagamento, com data, forma e valor DECIMAL; trigger rejeita valor maior que o saldo. |

## Colunas por tabela

Gerado a partir do banco criado por `sql/01_esquema.sql`. Coluna `Chave / regra`: PK = chave primária, FK = chave estrangeira, UK = única, CHECK = regra validada pelo MySQL.

### `clientes`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_cliente` | `int` | não | — | PK; AUTO_INCREMENT |
| `nome` | `varchar(120)` | não | — | — |
| `cpf` | `char(11)` | não | — | UK |
| `telefone` | `varchar(20)` | não | — | — |
| `email` | `varchar(120)` | sim | — | UK |
| `data_cadastro` | `datetime` | não | CURRENT_TIMESTAMP | — |

### `veiculos`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_veiculo` | `int` | não | — | PK; AUTO_INCREMENT |
| `id_cliente` | `int` | não | — | FK → `clientes.id_cliente` |
| `placa` | `char(7)` | não | — | UK |
| `marca` | `varchar(50)` | não | — | — |
| `modelo` | `varchar(60)` | não | — | — |
| `ano` | `smallint` | não | — | CHECK ano >= 1950 and ano <= 2030 |
| `km_atual` | `int` | não | 0 | CHECK km_atual >= 0 |

### `mecanicos`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_mecanico` | `int` | não | — | PK; AUTO_INCREMENT |
| `nome` | `varchar(120)` | não | — | — |
| `cpf` | `char(11)` | não | — | UK |
| `especialidade` | `varchar(80)` | não | — | — |
| `comissao_percentual` | `decimal(5,2)` | não | 10.00 | CHECK comissao_percentual >= 0 and comissao_percentual <= 50 |
| `ativo` | `tinyint(1)` | não | 1 | — |

### `fornecedores`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_fornecedor` | `int` | não | — | PK; AUTO_INCREMENT |
| `razao_social` | `varchar(150)` | não | — | — |
| `cnpj` | `char(14)` | não | — | UK |
| `telefone` | `varchar(20)` | não | — | — |
| `email` | `varchar(120)` | sim | — | — |

### `pecas`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_peca` | `int` | não | — | PK; AUTO_INCREMENT |
| `id_fornecedor` | `int` | não | — | FK → `fornecedores.id_fornecedor` |
| `codigo_sku` | `varchar(30)` | não | — | UK |
| `nome` | `varchar(120)` | não | — | — |
| `preco_custo` | `decimal(10,2)` | não | — | CHECK preco_custo > 0 |
| `preco_venda` | `decimal(10,2)` | não | — | CHECK preco_venda > 0 |
| `estoque_atual` | `int` | não | 0 | CHECK estoque_atual >= 0 |
| `estoque_minimo` | `int` | não | 5 | CHECK estoque_minimo >= 0 |

### `servicos`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_servico` | `int` | não | — | PK; AUTO_INCREMENT |
| `descricao` | `varchar(150)` | não | — | UK |
| `valor_base` | `decimal(10,2)` | não | — | CHECK valor_base > 0 |
| `tempo_estimado_min` | `int` | não | — | CHECK tempo_estimado_min > 0 |

### `ordens_servico`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_os` | `int` | não | — | PK; AUTO_INCREMENT |
| `id_veiculo` | `int` | não | — | FK → `veiculos.id_veiculo` |
| `id_mecanico` | `int` | não | — | FK → `mecanicos.id_mecanico` |
| `data_abertura` | `datetime` | não | CURRENT_TIMESTAMP | — |
| `data_fechamento` | `datetime` | sim | — | — |
| `status` | `enum('ABERTA','EM_ANDAMENTO','CONCLUIDA','CANCELADA')` | não | ABERTA | — |
| `observacoes` | `text` | sim | — | — |
| `valor_total` | `decimal(12,2)` | não | 0.00 | CHECK valor_total >= 0 |

### `os_pecas`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_os` | `int` | não | — | PK; FK → `ordens_servico.id_os` |
| `id_peca` | `int` | não | — | PK; FK → `pecas.id_peca` |
| `quantidade` | `int` | não | — | CHECK quantidade > 0 |
| `preco_unitario_aplicado` | `decimal(10,2)` | não | — | CHECK preco_unitario_aplicado > 0 |

### `os_servicos`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_os` | `int` | não | — | PK; FK → `ordens_servico.id_os` |
| `id_servico` | `int` | não | — | PK; FK → `servicos.id_servico` |
| `valor_cobrado` | `decimal(10,2)` | não | — | CHECK valor_cobrado > 0 |
| `tempo_minutos` | `int` | não | — | CHECK tempo_minutos > 0 |

### `pagamentos`

| Coluna | Tipo | Nulo | Padrão | Chave / regra |
| --- | --- | --- | --- | --- |
| `id_pagamento` | `int` | não | — | PK; AUTO_INCREMENT |
| `id_os` | `int` | não | — | FK → `ordens_servico.id_os` |
| `data_pagamento` | `datetime` | não | CURRENT_TIMESTAMP | — |
| `forma_pagamento` | `enum('PIX','CARTAO_CREDITO','CARTAO_DEBITO','DINHEIRO','BOLETO')` | não | — | — |
| `valor_pago` | `decimal(12,2)` | não | — | CHECK valor_pago > 0 |

## Chaves estrangeiras e ON DELETE

Todas as FKs usam `ON UPDATE CASCADE`. O `ON DELETE` de cada uma e o motivo:

| Tabela | Coluna | Referencia | ON DELETE | Justificativa |
| --- | --- | --- | --- | --- |
| `ordens_servico` | `id_mecanico` | `mecanicos.id_mecanico` | RESTRICT | Um mecânico que atendeu ordens não pode ser apagado; use `ativo = FALSE` para desligá-lo. |
| `ordens_servico` | `id_veiculo` | `veiculos.id_veiculo` | RESTRICT | Um veículo com ordens de serviço não pode ser apagado; a OS é registro histórico. |
| `os_pecas` | `id_os` | `ordens_servico.id_os` | CASCADE | Os itens de peça só existem dentro da OS; ao excluir a OS eles saem junto. O cascata do MySQL não dispara triggers, por isso `sp_os_excluir` apaga os itens explicitamente antes, para o trigger repor o estoque. |
| `os_pecas` | `id_peca` | `pecas.id_peca` | RESTRICT | Uma peça já usada em alguma OS não pode ser apagada; preserva o histórico e o preço aplicado. |
| `os_servicos` | `id_os` | `ordens_servico.id_os` | CASCADE | Os itens de serviço só existem dentro da OS; ao excluir a OS eles saem junto (via `sp_os_excluir`, que também remove os itens antes para disparar o trigger do total). |
| `os_servicos` | `id_servico` | `servicos.id_servico` | RESTRICT | Um serviço já executado em alguma OS não pode ser apagado do catálogo. |
| `pagamentos` | `id_os` | `ordens_servico.id_os` | RESTRICT | Pagamento é registro financeiro: uma OS com pagamentos não pode ser excluída. |
| `pecas` | `id_fornecedor` | `fornecedores.id_fornecedor` | RESTRICT | Um fornecedor com peças no catálogo não pode ser apagado. |
| `veiculos` | `id_cliente` | `clientes.id_cliente` | RESTRICT | Um cliente com veículos cadastrados não pode ser apagado, para não perder o histórico de atendimento. |

## Relacionamentos

- Um cliente pode possuir vários veículos; cada veículo pertence a um cliente.
- Um veículo e um mecânico podem aparecer em várias ordens; cada ordem referencia exatamente um veículo e um mecânico.
- Fornecedores fornecem várias peças; cada peça tem um fornecedor cadastrado.
- OS e peças, e OS e serviços, são relações N:N resolvidas pelas associativas `os_pecas` e `os_servicos`.
- Uma OS pode ter vários pagamentos. A soma paga não pode exceder o total da ordem.

## Justificativa de 3FN

| Tabela | Justificativa resumida |
| --- | --- |
| `clientes` | Cada coluna descreve somente o cliente e depende da chave `id_cliente`; contatos não são repetidos em colunas numeradas. |
| `veiculos` | Marca, modelo, placa e quilometragem descrevem o veículo; dados do proprietário ficam em `clientes`, evitando dependência transitiva via `id_cliente`. |
| `mecanicos` | Nome, CPF, especialidade e comissão dependem apenas de `id_mecanico`; dados do mecânico não são replicados nas OS. |
| `fornecedores` | Razão social e contatos dependem apenas de `id_fornecedor`; não são copiados para cada peça. |
| `pecas` | Dados de catálogo/estoque dependem de `id_peca`; os dados da empresa fornecedora são mantidos na tabela própria. |
| `servicos` | Descrição, valor de referência e duração dependem apenas de `id_servico`. |
| `ordens_servico` | Datas, status e observações descrevem a OS; veículo e mecânico são referenciados por chaves, sem duplicar seus atributos. `valor_total` é um total derivado, mantido por triggers para leitura eficiente e auditado pelas linhas associativas. |
| `os_pecas` | Quantidade e preço aplicado dependem da chave completa `(id_os, id_peca)`; o preço histórico é intencional para preservar a cobrança se o preço de catálogo mudar. |
| `os_servicos` | Valor cobrado e tempo executado dependem da chave completa `(id_os, id_servico)` e preservam o histórico da OS. |
| `pagamentos` | Data, forma e valor dependem de `id_pagamento`; pagamentos em linhas distintas representam parcelas sem grupos repetidos na OS. |

Não há desnormalização de atributos de cadastro. `valor_total` em `ordens_servico` é uma redundância controlada, derivada dos itens e atualizada por triggers, para permitir leitura direta do cabeçalho; `fn_total_os` permite conferir o valor calculado pelas linhas.
