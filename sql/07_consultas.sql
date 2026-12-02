USE autogestor_db;

-- Consultas 1, 2, 7, 10, 11 e 12 são alvos de otimização: execute o EXPLAIN / EXPLAIN ANALYZE
-- que antecede cada uma ANTES de 08_indices.sql e guarde a saída (linha de base).
-- O mesmo conjunto é repetido no final de 08_indices.sql, já com os índices.

-- 1. Histórico detalhado das ordens do mês mais recente, com cliente, veículo, mecânico, peças e serviços.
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

-- 2. Faturamento concluído por mecânico; HAVING remove mecânicos sem faturamento.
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

SELECT m.id_mecanico, m.nome,
       COUNT(os.id_os) AS ordens_concluidas,
       SUM(os.valor_total) AS faturamento
FROM mecanicos m
JOIN ordens_servico os ON os.id_mecanico = m.id_mecanico
WHERE os.status = 'CONCLUIDA'
GROUP BY m.id_mecanico, m.nome
HAVING SUM(os.valor_total) > 0
ORDER BY faturamento DESC;

-- 3. Histórico e valor de cada ordem de um cliente.
SELECT c.id_cliente, c.nome, v.placa, os.id_os, os.data_abertura,
       os.status, fn_total_os(os.id_os) AS total_calculado
FROM clientes c
JOIN veiculos v ON v.id_cliente = c.id_cliente
JOIN ordens_servico os ON os.id_veiculo = v.id_veiculo
WHERE c.id_cliente = 1
ORDER BY os.data_abertura DESC;

-- 4. Peças no ponto de reposição e seus fornecedores.
SELECT p.codigo_sku, p.nome, p.estoque_atual, p.estoque_minimo,
       f.razao_social
FROM pecas p
JOIN fornecedores f ON f.id_fornecedor = p.id_fornecedor
WHERE p.estoque_atual <= p.estoque_minimo
ORDER BY p.estoque_atual, p.nome;

-- 5. Serviços mais executados, com faturamento agregado.
SELECT s.id_servico, s.descricao, COUNT(*) AS execucoes,
       SUM(oss.valor_cobrado) AS faturamento_servico,
       AVG(oss.tempo_minutos) AS tempo_medio_min
FROM servicos s
JOIN os_servicos oss ON oss.id_servico = s.id_servico
JOIN ordens_servico os ON os.id_os = oss.id_os
WHERE os.status <> 'CANCELADA'
GROUP BY s.id_servico, s.descricao
HAVING COUNT(*) >= 1
ORDER BY execucoes DESC, faturamento_servico DESC;

-- 6. Ordens com saldo em aberto calculado pela função armazenada.
SELECT os.id_os, c.nome AS cliente, v.placa, os.valor_total,
       fn_saldo_os(os.id_os) AS saldo_devedor
FROM ordens_servico os
JOIN veiculos v ON v.id_veiculo = os.id_veiculo
JOIN clientes c ON c.id_cliente = v.id_cliente
WHERE fn_saldo_os(os.id_os) > 0
ORDER BY saldo_devedor DESC;

-- 7. Total recebido em 2026 por mês e forma de pagamento.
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

SELECT DATE_FORMAT(p.data_pagamento, '%Y-%m') AS mes,
       p.forma_pagamento, COUNT(*) AS quantidade,
       SUM(p.valor_pago) AS total_recebido
FROM pagamentos p
JOIN ordens_servico os ON os.id_os = p.id_os
WHERE p.data_pagamento >= '2026-01-01'
GROUP BY DATE_FORMAT(p.data_pagamento, '%Y-%m'), p.forma_pagamento
HAVING SUM(p.valor_pago) > 0
ORDER BY mes, total_recebido DESC;

-- 8. Peças consumidas por fornecedor.
SELECT f.razao_social, p.codigo_sku, p.nome,
       SUM(op.quantidade) AS unidades,
       SUM(op.quantidade * op.preco_unitario_aplicado) AS valor_vendido
FROM fornecedores f
JOIN pecas p ON p.id_fornecedor = f.id_fornecedor
JOIN os_pecas op ON op.id_peca = p.id_peca
JOIN ordens_servico os ON os.id_os = op.id_os
WHERE os.status <> 'CANCELADA'
GROUP BY f.id_fornecedor, f.razao_social, p.id_peca, p.codigo_sku, p.nome
HAVING SUM(op.quantidade) > 0
ORDER BY valor_vendido DESC;

-- 9. Produtividade por mecânico e especialidade.
SELECT m.nome, m.especialidade, COUNT(os.id_os) AS total_os,
       SUM(os.status = 'CONCLUIDA') AS concluidas,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, os.data_abertura,
             COALESCE(os.data_fechamento, CURRENT_TIMESTAMP))), 1) AS duracao_media_min
FROM mecanicos m
LEFT JOIN ordens_servico os ON os.id_mecanico = m.id_mecanico
GROUP BY m.id_mecanico, m.nome, m.especialidade
HAVING COUNT(os.id_os) >= 0
ORDER BY concluidas DESC, m.nome;

-- 10. Clientes com mais de uma ordem, total gasto e último atendimento.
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

SELECT c.id_cliente, c.nome, COUNT(os.id_os) AS quantidade_os,
       SUM(os.valor_total) AS valor_total_historico,
       MAX(os.data_abertura) AS ultima_visita
FROM clientes c
JOIN veiculos v ON v.id_cliente = c.id_cliente
JOIN ordens_servico os ON os.id_veiculo = v.id_veiculo
GROUP BY c.id_cliente, c.nome
HAVING COUNT(os.id_os) > 1
ORDER BY quantidade_os DESC, ultima_visita DESC;

-- 11. Busca de clientes pelo início do nome (balcão de atendimento).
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

SELECT id_cliente, nome, telefone
FROM clientes
WHERE nome LIKE 'Cliente 0091%'
ORDER BY nome;

-- 12. Produtividade de um mecânico em um período.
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

SELECT os.id_mecanico, COUNT(*) AS total_os,
       SUM(os.status = 'CONCLUIDA') AS concluidas
FROM ordens_servico os
WHERE os.id_mecanico = 1 AND os.data_abertura >= '2026-01-01'
GROUP BY os.id_mecanico;
