USE autogestor_db;

-- Execute uma vez, depois de salvar o EXPLAIN "antes" (consultas alvo de 07_consultas.sql).
-- Para repetir o experimento, recrie o banco com 01_esquema.sql e a carga.
-- Cada índice abaixo foi medido com EXPLAIN ANALYZE; os resultados estão em docs/otimizacao.md.

-- ordens_servico
-- Consulta 1: faixa de data_abertura + ORDER BY data_abertura (a coluna de range vem primeiro;
-- status acompanha para filtros futuros). Evita varrer todas as ordens.
CREATE INDEX ix_os_data_status ON ordens_servico (data_abertura, status);
-- Consulta 12: igualdade em id_mecanico (seletiva: 30 mecânicos) e depois range em data_abertura.
CREATE INDEX ix_os_mecanico_data ON ordens_servico (id_mecanico, data_abertura);
-- Consulta 2 (cobertura): filtra status, agrupa por id_mecanico e soma valor_total,
-- tudo dentro do índice, sem ler a tabela.
CREATE INDEX ix_os_status_mec_valor ON ordens_servico (status, id_mecanico, valor_total);
-- Consulta 10 (cobertura): junção por id_veiculo; data_abertura e valor_total completam
-- as colunas agregadas, então a ordem não precisa ser lida na tabela.
CREATE INDEX ix_os_veiculo_cobertura ON ordens_servico (id_veiculo, data_abertura, valor_total);

-- clientes
-- Consulta 11: LIKE por prefixo usa o índice como range e já entrega o ORDER BY nome.
CREATE INDEX ix_clientes_nome ON clientes (nome);

-- pagamentos
-- Consulta 7 (cobertura): range em data_pagamento; forma_pagamento, id_os (junção) e
-- valor_pago evitam a leitura da tabela.
CREATE INDEX ix_pagamentos_cobertura ON pagamentos (data_pagamento, forma_pagamento, id_os, valor_pago);

-- os_servicos e os_pecas
-- Consultas 5 e 8 (cobertura): a FK por id_servico / id_peca já é indexada; incluir id_os e as
-- colunas somadas evita voltar à tabela. Ganho medido é pequeno (cerca de 10 a 25 por cento);
-- o índice substitui o que o MySQL criaria automaticamente para a FK.
CREATE INDEX ix_os_servicos_cobertura ON os_servicos (id_servico, id_os, valor_cobrado, tempo_minutos);
CREATE INDEX ix_os_pecas_cobertura ON os_pecas (id_peca, id_os, quantidade, preco_unitario_aplicado);

ANALYZE TABLE ordens_servico, clientes, pagamentos, os_servicos, os_pecas;

-- EXPLAIN "depois": compare com a saída guardada antes e registre em docs/otimizacao.md.

-- Consulta 1
EXPLAIN
SELECT os.id_os, c.nome AS cliente, v.placa, m.nome AS mecanico,
       p.nome AS peca, op.quantidade, s.descricao AS servico,
       oss.valor_cobrado, os.status, os.valor_total
FROM ordens_servico os
JOIN veiculos v ON v.id_veiculo = os.id_veiculo
JOIN clientes c ON c.id_cliente = v.id_cliente
JOIN mecanicos m ON m.id_mecanico = os.id_mecanico
LEFT JOIN os_pecas op ON op.id_os = os.id_os
LEFT JOIN pecas p ON p.id_peca = op.id_peca
LEFT JOIN os_servicos oss ON oss.id_os = os.id_os
LEFT JOIN servicos s ON s.id_servico = oss.id_servico
WHERE os.data_abertura >= '2026-10-01'
ORDER BY os.data_abertura DESC;
EXPLAIN ANALYZE
SELECT os.id_os, c.nome AS cliente, v.placa, m.nome AS mecanico,
       p.nome AS peca, op.quantidade, s.descricao AS servico,
       oss.valor_cobrado, os.status, os.valor_total
FROM ordens_servico os
JOIN veiculos v ON v.id_veiculo = os.id_veiculo
JOIN clientes c ON c.id_cliente = v.id_cliente
JOIN mecanicos m ON m.id_mecanico = os.id_mecanico
LEFT JOIN os_pecas op ON op.id_os = os.id_os
LEFT JOIN pecas p ON p.id_peca = op.id_peca
LEFT JOIN os_servicos oss ON oss.id_os = os.id_os
LEFT JOIN servicos s ON s.id_servico = oss.id_servico
WHERE os.data_abertura >= '2026-10-01'
ORDER BY os.data_abertura DESC;

-- Consulta 2
EXPLAIN
SELECT m.id_mecanico, m.nome,
       COUNT(os.id_os) AS ordens_concluidas,
       SUM(os.valor_total) AS faturamento
FROM mecanicos m
JOIN ordens_servico os ON os.id_mecanico = m.id_mecanico
WHERE os.status = 'CONCLUIDA'
GROUP BY m.id_mecanico, m.nome
HAVING SUM(os.valor_total) > 0
ORDER BY faturamento DESC;
EXPLAIN ANALYZE
SELECT m.id_mecanico, m.nome,
       COUNT(os.id_os) AS ordens_concluidas,
       SUM(os.valor_total) AS faturamento
FROM mecanicos m
JOIN ordens_servico os ON os.id_mecanico = m.id_mecanico
WHERE os.status = 'CONCLUIDA'
GROUP BY m.id_mecanico, m.nome
HAVING SUM(os.valor_total) > 0
ORDER BY faturamento DESC;

-- Consulta 7
EXPLAIN
SELECT DATE_FORMAT(p.data_pagamento, '%Y-%m') AS mes,
       p.forma_pagamento, COUNT(*) AS quantidade,
       SUM(p.valor_pago) AS total_recebido
FROM pagamentos p
JOIN ordens_servico os ON os.id_os = p.id_os
WHERE p.data_pagamento >= '2026-01-01'
GROUP BY DATE_FORMAT(p.data_pagamento, '%Y-%m'), p.forma_pagamento
HAVING SUM(p.valor_pago) > 0
ORDER BY mes, total_recebido DESC;
EXPLAIN ANALYZE
SELECT DATE_FORMAT(p.data_pagamento, '%Y-%m') AS mes,
       p.forma_pagamento, COUNT(*) AS quantidade,
       SUM(p.valor_pago) AS total_recebido
FROM pagamentos p
JOIN ordens_servico os ON os.id_os = p.id_os
WHERE p.data_pagamento >= '2026-01-01'
GROUP BY DATE_FORMAT(p.data_pagamento, '%Y-%m'), p.forma_pagamento
HAVING SUM(p.valor_pago) > 0
ORDER BY mes, total_recebido DESC;

-- Consulta 10
EXPLAIN
SELECT c.id_cliente, c.nome, COUNT(os.id_os) AS quantidade_os,
       SUM(os.valor_total) AS valor_total_historico,
       MAX(os.data_abertura) AS ultima_visita
FROM clientes c
JOIN veiculos v ON v.id_cliente = c.id_cliente
JOIN ordens_servico os ON os.id_veiculo = v.id_veiculo
GROUP BY c.id_cliente, c.nome
HAVING COUNT(os.id_os) > 1
ORDER BY quantidade_os DESC, ultima_visita DESC;
EXPLAIN ANALYZE
SELECT c.id_cliente, c.nome, COUNT(os.id_os) AS quantidade_os,
       SUM(os.valor_total) AS valor_total_historico,
       MAX(os.data_abertura) AS ultima_visita
FROM clientes c
JOIN veiculos v ON v.id_cliente = c.id_cliente
JOIN ordens_servico os ON os.id_veiculo = v.id_veiculo
GROUP BY c.id_cliente, c.nome
HAVING COUNT(os.id_os) > 1
ORDER BY quantidade_os DESC, ultima_visita DESC;

-- Consulta 11
EXPLAIN
SELECT id_cliente, nome, telefone
FROM clientes
WHERE nome LIKE 'Cliente 0091%'
ORDER BY nome;
EXPLAIN ANALYZE
SELECT id_cliente, nome, telefone
FROM clientes
WHERE nome LIKE 'Cliente 0091%'
ORDER BY nome;

-- Consulta 12
EXPLAIN
SELECT os.id_mecanico, COUNT(*) AS total_os,
       SUM(os.status = 'CONCLUIDA') AS concluidas
FROM ordens_servico os
WHERE os.id_mecanico = 1 AND os.data_abertura >= '2026-01-01'
GROUP BY os.id_mecanico;
EXPLAIN ANALYZE
SELECT os.id_mecanico, COUNT(*) AS total_os,
       SUM(os.status = 'CONCLUIDA') AS concluidas
FROM ordens_servico os
WHERE os.id_mecanico = 1 AND os.data_abertura >= '2026-01-01'
GROUP BY os.id_mecanico;
