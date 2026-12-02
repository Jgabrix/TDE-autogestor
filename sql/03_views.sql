USE autogestor_db;

CREATE OR REPLACE VIEW vw_os_resumo AS
SELECT os.id_os, os.data_abertura, os.data_fechamento, os.status,
       os.valor_total, c.id_cliente, c.nome AS cliente,
       v.id_veiculo, v.placa, v.marca, v.modelo,
       m.id_mecanico, m.nome AS mecanico
FROM ordens_servico os
JOIN veiculos v ON v.id_veiculo = os.id_veiculo
JOIN clientes c ON c.id_cliente = v.id_cliente
JOIN mecanicos m ON m.id_mecanico = os.id_mecanico;

CREATE OR REPLACE VIEW vw_estoque_baixo AS
SELECT p.id_peca, p.codigo_sku, p.nome AS peca, p.estoque_atual,
       p.estoque_minimo, f.razao_social AS fornecedor
FROM pecas p
JOIN fornecedores f ON f.id_fornecedor = p.id_fornecedor
WHERE p.estoque_atual <= p.estoque_minimo;

CREATE OR REPLACE VIEW vw_saldo_os AS
SELECT os.id_os, c.nome AS cliente, v.placa, os.status, os.valor_total,
       COALESCE(pg.total_pago, 0.00) AS total_pago,
       os.valor_total - COALESCE(pg.total_pago, 0.00) AS saldo_devedor
FROM ordens_servico os
JOIN veiculos v ON v.id_veiculo = os.id_veiculo
JOIN clientes c ON c.id_cliente = v.id_cliente
LEFT JOIN (
    SELECT id_os, SUM(valor_pago) AS total_pago
    FROM pagamentos GROUP BY id_os
) pg ON pg.id_os = os.id_os;
