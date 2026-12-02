USE autogestor_db;

-- Demonstração intencional: cada comando abaixo deve falhar por uma restrição
-- (CHECK, UNIQUE e FOREIGN KEY). Execute um por vez como autogestor_admin e guarde a saída do MySQL.

-- CHECK: ano fora do intervalo permitido.
INSERT INTO veiculos (id_cliente, placa, marca, modelo, ano, km_atual)
VALUES (1, 'ERR1A01', 'Teste', 'Ano inválido', 1940, 0);

-- CHECK: estoque não pode ficar negativo.
UPDATE pecas SET estoque_atual = -1 WHERE id_peca = 1;

-- UNIQUE: CPF de cliente duplicado.
INSERT INTO clientes (nome, cpf, telefone)
VALUES ('Cliente Duplicado', '00000000001', '11999990000');

-- FOREIGN KEY: veículo de um cliente que não existe.
INSERT INTO veiculos (id_cliente, placa, marca, modelo, ano, km_atual)
VALUES (999999, 'ERR2B02', 'Teste', 'Cliente inexistente', 2020, 0);

-- CHECK: comissão deve estar entre zero e cinquenta por cento.
UPDATE mecanicos SET comissao_percentual = 55.00 WHERE id_mecanico = 1;
