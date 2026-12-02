-- sql/02_carga_dados.sql
-- Carga fictícia: 10.000 clientes e ~12.000 ordens de serviço (+ itens e pagamentos).
-- Execute depois de 01_esquema.sql e ANTES de 05_triggers.sql (os saldos são
-- reconstruídos manualmente no fim, como se os triggers já tivessem rodado).
USE autogestor_db;

-- Auxiliar de numeração (1..12000). Cada comando abaixo referencia seq uma única vez,
-- pois o MySQL não permite reabrir uma tabela TEMPORARY na mesma consulta.
SET SESSION cte_max_recursion_depth = 20000;
CREATE TEMPORARY TABLE seq (n INT PRIMARY KEY);
INSERT INTO seq
WITH RECURSIVE s(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM s WHERE n < 12000)
SELECT n FROM s;

INSERT INTO clientes (nome, cpf, telefone, email)
SELECT CONCAT('Cliente ', LPAD(n, 5, '0')),
       LPAD(n, 11, '0'),
       CONCAT('119', LPAD(n % 10000000, 8, '0')),
       CONCAT('cliente', n, '@example.test')
FROM seq
WHERE n <= 10000
ORDER BY n;

INSERT INTO mecanicos (nome, cpf, especialidade, comissao_percentual) VALUES
('Ana Souza', '10000000001', 'Motor', 10.00),
('Bruno Lima', '10000000002', 'Freios', 12.50),
('Carla Alves', '10000000003', 'Elétrica', 8.00);

-- Mais 27 mecânicos (ids 4 a 30) para que o filtro por mecânico seja seletivo.
INSERT INTO mecanicos (id_mecanico, nome, cpf, especialidade, comissao_percentual)
SELECT 3 + n, CONCAT('Mecânico ', LPAD(n + 3, 2, '0')), LPAD(10000000003 + n, 11, '0'),
       ELT(1 + MOD(n, 5), 'Motor', 'Freios', 'Elétrica', 'Suspensão', 'Câmbio'),
       8.00 + MOD(n, 5)
FROM seq
WHERE n <= 27
ORDER BY n;

INSERT INTO fornecedores (razao_social, cnpj, telefone, email) VALUES
('Auto Peças Central Ltda.', '20000000000001', '1130001000', 'vendas@central.example.test'),
('Distribuidora Motor Mais Ltda.', '20000000000002', '1130002000', 'contato@motormais.example.test'),
('Freios e Cia. Ltda.', '20000000000003', '1130003000', 'pedidos@freios.example.test');

-- Estoque inicial alto: o consumo da carga é descontado mais abaixo.
INSERT INTO pecas (id_fornecedor, codigo_sku, nome, preco_custo, preco_venda, estoque_atual, estoque_minimo) VALUES
(1, 'OLEO-5W30', 'Óleo sintético 5W30 (litro)', 25.00, 39.90, 100000, 10),
(1, 'FILTRO-OLEO', 'Filtro de óleo', 18.00, 32.50, 100000, 8),
(2, 'VELA-IRIDIUM', 'Vela de ignição iridium', 35.00, 59.90, 100000, 6),
(3, 'PAST-FREIO', 'Jogo de pastilhas de freio', 95.00, 159.90, 100000, 5),
(2, 'CORREIA-ALT', 'Correia do alternador', 42.00, 74.90, 100000, 4);

INSERT INTO servicos (descricao, valor_base, tempo_estimado_min) VALUES
('Troca de óleo e filtro', 120.00, 45),
('Revisão do sistema de freios', 180.00, 90),
('Diagnóstico elétrico', 150.00, 60),
('Substituição de velas', 100.00, 50),
('Revisão preventiva completa', 350.00, 180);

INSERT INTO veiculos (id_cliente, placa, marca, modelo, ano, km_atual) VALUES
(1, 'ABC1D23', 'Toyota', 'Corolla', 2020, 48500),
(2, 'DEF4G56', 'Honda', 'Civic', 2019, 62000),
(3, 'GHI7J89', 'Chevrolet', 'Onix', 2022, 23000),
(4, 'KLM1N23', 'Volkswagen', 'Polo', 2021, 31000),
(5, 'OPQ4R56', 'Fiat', 'Argo', 2018, 79000),
(6, 'STU7V89', 'Hyundai', 'HB20', 2023, 12000),
(7, 'WXY1Z23', 'Renault', 'Duster', 2017, 91000),
(8, 'BCD4E56', 'Nissan', 'Kicks', 2022, 27000),
(9, 'FGH7I89', 'Jeep', 'Renegade', 2020, 54000),
(10, 'JKL1M23', 'Ford', 'Ka', 2019, 68000);

-- Mais 3.000 veículos (ids 11 a 3010), para os clientes 11 a 3010.
INSERT INTO veiculos (id_veiculo, id_cliente, placa, marca, modelo, ano, km_atual)
SELECT 10 + n, 10 + n,
       CONCAT(CHAR(65 + MOD(n, 26)), CHAR(65 + MOD(FLOOR(n / 26), 26)), 'Q',
              MOD(FLOOR(n / 676), 10), 'A', LPAD(MOD(n, 100), 2, '0')),
       ELT(1 + MOD(n, 6), 'Toyota', 'Honda', 'Chevrolet', 'Volkswagen', 'Fiat', 'Hyundai'),
       ELT(1 + MOD(n, 6), 'Corolla', 'Civic', 'Onix', 'Polo', 'Argo', 'HB20'),
       2005 + MOD(n, 20),
       MOD(n * 137, 200000)
FROM seq
WHERE n <= 3000
ORDER BY n;

INSERT INTO ordens_servico (id_veiculo, id_mecanico, data_abertura, status, observacoes) VALUES
(1, 1, '2026-01-05 09:00:00', 'CONCLUIDA', 'Revisão e troca de óleo.'),
(2, 2, '2026-01-07 10:30:00', 'CONCLUIDA', 'Ruído na frenagem.'),
(3, 3, '2026-01-09 08:15:00', 'EM_ANDAMENTO', 'Luz de injeção acesa.'),
(4, 1, '2026-01-12 13:00:00', 'ABERTA', 'Revisão preventiva.'),
(5, 2, '2026-01-14 11:20:00', 'CONCLUIDA', 'Troca de pastilhas.'),
(6, 3, '2026-01-16 14:45:00', 'EM_ANDAMENTO', 'Falha no sistema elétrico.'),
(7, 1, '2026-01-19 09:10:00', 'CONCLUIDA', 'Substituição de correia.'),
(8, 2, '2026-01-21 15:30:00', 'ABERTA', 'Inspeção dos freios.'),
(9, 3, '2026-01-23 08:40:00', 'CANCELADA', 'Cliente cancelou o serviço.'),
(10, 1, '2026-01-26 10:00:00', 'CONCLUIDA', 'Troca de óleo e revisão.');

INSERT INTO ordens_servico (id_veiculo, id_mecanico, data_abertura, status, observacoes) VALUES
(1, 2, '2026-02-02 09:00:00', 'CONCLUIDA', 'Retorno para inspeção dos freios.'),
(1, 1, '2026-02-10 10:00:00', 'EM_ANDAMENTO', 'Revisão complementar.');

-- Mais 12.000 ordens (ids 13 a 12012), espalhadas de 2023 a 2026.
INSERT INTO ordens_servico (id_os, id_veiculo, id_mecanico, data_abertura, status, observacoes)
SELECT 12 + n,
       1 + MOD(n * 7, 3010),
       1 + MOD(n, 30),
       TIMESTAMP(DATE_ADD('2023-01-01', INTERVAL MOD(n * 7, 1400) DAY),
                 MAKETIME(8 + MOD(n, 9), MOD(n * 13, 60), 0)),
       ELT(1 + MOD(n, 10), 'CONCLUIDA', 'CONCLUIDA', 'CONCLUIDA', 'CONCLUIDA', 'CONCLUIDA',
           'CONCLUIDA', 'EM_ANDAMENTO', 'ABERTA', 'CANCELADA', 'CONCLUIDA'),
       CONCAT('Carga fictícia ', n)
FROM seq
ORDER BY n;

INSERT INTO os_pecas (id_os, id_peca, quantidade, preco_unitario_aplicado) VALUES
(1, 1, 4, 39.90), (1, 2, 1, 32.50),
(2, 4, 1, 159.90), (3, 3, 4, 59.90),
(5, 4, 1, 159.90), (6, 5, 1, 74.90),
(7, 5, 1, 74.90), (10, 1, 4, 39.90), (10, 2, 1, 32.50),
(11, 2, 1, 32.50);

-- Uma peça por ordem não cancelada na carga em massa.
INSERT INTO os_pecas (id_os, id_peca, quantidade, preco_unitario_aplicado)
SELECT o.id_os, 1 + MOD(o.id_os, 5), 1 + MOD(o.id_os, 3), p.preco_venda
FROM ordens_servico o
JOIN pecas p ON p.id_peca = 1 + MOD(o.id_os, 5)
WHERE o.id_os > 12 AND o.status <> 'CANCELADA';

-- A carga ocorre antes dos triggers; desconta o estoque consumido.
UPDATE pecas p
SET estoque_atual = estoque_atual - (
    SELECT COALESCE(SUM(op.quantidade), 0)
    FROM os_pecas op WHERE op.id_peca = p.id_peca
);

-- Contagem de inventário: duas peças ficam no ponto de reposição (consultas 4 e vw_estoque_baixo).
UPDATE pecas SET estoque_atual = 3 WHERE codigo_sku = 'VELA-IRIDIUM';
UPDATE pecas SET estoque_atual = 5 WHERE codigo_sku = 'PAST-FREIO';

INSERT INTO os_servicos (id_os, id_servico, valor_cobrado, tempo_minutos) VALUES
(1, 1, 120.00, 45), (1, 5, 330.00, 170),
(2, 2, 180.00, 90), (3, 3, 150.00, 60),
(4, 5, 350.00, 180), (5, 2, 180.00, 90),
(6, 3, 150.00, 60), (7, 5, 350.00, 180),
(8, 2, 180.00, 90), (10, 1, 120.00, 45),
(11, 2, 180.00, 90), (12, 5, 350.00, 180);

-- Um serviço por ordem não cancelada na carga em massa.
INSERT INTO os_servicos (id_os, id_servico, valor_cobrado, tempo_minutos)
SELECT o.id_os, s.id_servico, s.valor_base, s.tempo_estimado_min
FROM ordens_servico o
JOIN servicos s ON s.id_servico = 1 + MOD(o.id_os, 5)
WHERE o.id_os > 12 AND o.status <> 'CANCELADA';

UPDATE ordens_servico os
SET valor_total =
    COALESCE((SELECT SUM(op.quantidade * op.preco_unitario_aplicado)
              FROM os_pecas op WHERE op.id_os = os.id_os), 0)
  + COALESCE((SELECT SUM(oss.valor_cobrado)
              FROM os_servicos oss WHERE oss.id_os = os.id_os), 0);

UPDATE ordens_servico
SET data_fechamento = TIMESTAMPADD(HOUR, 3, data_abertura)
WHERE status = 'CONCLUIDA';

INSERT INTO pagamentos (id_os, data_pagamento, forma_pagamento, valor_pago) VALUES
(1, '2026-01-05 12:00:00', 'PIX', 512.10),
(2, '2026-01-07 15:00:00', 'CARTAO_CREDITO', 339.90),
(5, '2026-01-14 17:00:00', 'DINHEIRO', 339.90),
(7, '2026-01-19 16:00:00', 'PIX', 424.90),
(10, '2026-01-26 15:00:00', 'CARTAO_DEBITO', 312.10);

-- Pagamento integral das ordens concluídas da carga em massa.
INSERT INTO pagamentos (id_os, data_pagamento, forma_pagamento, valor_pago)
SELECT id_os, data_fechamento,
       ELT(1 + MOD(id_os, 5), 'PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'DINHEIRO', 'BOLETO'),
       valor_total
FROM ordens_servico
WHERE id_os > 12 AND status = 'CONCLUIDA';

DROP TEMPORARY TABLE seq;

-- Atualiza as estatísticas do otimizador para que o EXPLAIN "antes" seja confiável.
ANALYZE TABLE clientes, mecanicos, veiculos, pecas, servicos, ordens_servico,
              os_pecas, os_servicos, pagamentos;
