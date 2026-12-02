USE autogestor_db;
DELIMITER $$

CREATE FUNCTION fn_total_os(p_id_os INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_pecas DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_servicos DECIMAL(12,2) DEFAULT 0.00;
    SELECT COALESCE(SUM(quantidade * preco_unitario_aplicado), 0.00)
      INTO v_pecas FROM os_pecas WHERE id_os = p_id_os;
    SELECT COALESCE(SUM(valor_cobrado), 0.00)
      INTO v_servicos FROM os_servicos WHERE id_os = p_id_os;
    RETURN v_pecas + v_servicos;
END$$

CREATE FUNCTION fn_saldo_os(p_id_os INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_pago DECIMAL(12,2) DEFAULT 0.00;
    SELECT valor_total INTO v_total
      FROM ordens_servico WHERE id_os = p_id_os;
    SELECT COALESCE(SUM(valor_pago), 0.00) INTO v_pago
      FROM pagamentos WHERE id_os = p_id_os;
    RETURN COALESCE(v_total, 0.00) - v_pago;
END$$

-- As duas rotinas seguintes são operações atômicas com efeitos em múltiplas tabelas.
-- Os triggers atualizam estoque e total da OS dentro da mesma transação.
CREATE PROCEDURE sp_adicionar_peca_os(
    IN p_id_os INT, IN p_id_peca INT, IN p_quantidade INT,
    IN p_preco DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT status INTO v_status FROM ordens_servico
     WHERE id_os = p_id_os FOR UPDATE;
    IF v_status IS NULL OR v_status IN ('CONCLUIDA', 'CANCELADA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OS inexistente ou encerrada';
    END IF;
    INSERT INTO os_pecas (id_os, id_peca, quantidade, preco_unitario_aplicado)
    VALUES (p_id_os, p_id_peca, p_quantidade, p_preco);
    COMMIT;
END$$

CREATE PROCEDURE sp_adicionar_servico_os(
    IN p_id_os INT, IN p_id_servico INT,
    IN p_valor DECIMAL(10,2), IN p_tempo INT
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT status INTO v_status FROM ordens_servico
     WHERE id_os = p_id_os FOR UPDATE;
    IF v_status IS NULL OR v_status IN ('CONCLUIDA', 'CANCELADA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OS inexistente ou encerrada';
    END IF;
    INSERT INTO os_servicos (id_os, id_servico, valor_cobrado, tempo_minutos)
    VALUES (p_id_os, p_id_servico, p_valor, p_tempo);
    COMMIT;
END$$

CREATE PROCEDURE sp_registrar_pagamento(
    IN p_id_os INT, IN p_forma VARCHAR(30), IN p_valor DECIMAL(12,2)
)
BEGIN
    DECLARE v_os INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT id_os INTO v_os FROM ordens_servico
     WHERE id_os = p_id_os FOR UPDATE;
    INSERT INTO pagamentos (id_os, forma_pagamento, valor_pago)
    VALUES (p_id_os, p_forma, p_valor);
    COMMIT;
END$$

CREATE PROCEDURE sp_concluir_os(IN p_id_os INT)
BEGIN
    UPDATE ordens_servico
       SET status = 'CONCLUIDA', data_fechamento = CURRENT_TIMESTAMP
     WHERE id_os = p_id_os AND status IN ('ABERTA', 'EM_ANDAMENTO');
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OS inexistente ou já encerrada';
    END IF;
END$$

-- CRUD de clientes: o usuário da aplicação precisa apenas de SELECT e EXECUTE.
CREATE PROCEDURE sp_cliente_criar(
    IN p_nome VARCHAR(120), IN p_cpf CHAR(11), IN p_telefone VARCHAR(20),
    IN p_email VARCHAR(120), OUT p_id INT
)
BEGIN
    INSERT INTO clientes (nome, cpf, telefone, email)
    VALUES (p_nome, p_cpf, p_telefone, p_email);
    SET p_id = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_cliente_atualizar(
    IN p_id INT, IN p_nome VARCHAR(120), IN p_cpf CHAR(11),
    IN p_telefone VARCHAR(20), IN p_email VARCHAR(120), OUT p_afetados INT
)
BEGIN
    UPDATE clientes SET nome = p_nome, cpf = p_cpf,
        telefone = p_telefone, email = p_email WHERE id_cliente = p_id;
    SET p_afetados = ROW_COUNT();
END$$

CREATE PROCEDURE sp_cliente_excluir(IN p_id INT, OUT p_afetados INT)
BEGIN
    DELETE FROM clientes WHERE id_cliente = p_id;
    SET p_afetados = ROW_COUNT();
END$$

-- CRUD de veículos.
CREATE PROCEDURE sp_veiculo_criar(
    IN p_id_cliente INT, IN p_placa CHAR(7), IN p_marca VARCHAR(50),
    IN p_modelo VARCHAR(60), IN p_ano SMALLINT, IN p_km INT, OUT p_id INT
)
BEGIN
    INSERT INTO veiculos (id_cliente, placa, marca, modelo, ano, km_atual)
    VALUES (p_id_cliente, p_placa, p_marca, p_modelo, p_ano, p_km);
    SET p_id = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_veiculo_atualizar(
    IN p_id INT, IN p_id_cliente INT, IN p_placa CHAR(7),
    IN p_marca VARCHAR(50), IN p_modelo VARCHAR(60),
    IN p_ano SMALLINT, IN p_km INT, OUT p_afetados INT
)
BEGIN
    UPDATE veiculos SET id_cliente = p_id_cliente, placa = p_placa,
        marca = p_marca, modelo = p_modelo, ano = p_ano, km_atual = p_km
     WHERE id_veiculo = p_id;
    SET p_afetados = ROW_COUNT();
END$$

CREATE PROCEDURE sp_veiculo_excluir(IN p_id INT, OUT p_afetados INT)
BEGIN
    DELETE FROM veiculos WHERE id_veiculo = p_id;
    SET p_afetados = ROW_COUNT();
END$$

-- CRUD do cabeçalho das ordens de serviço.
CREATE PROCEDURE sp_os_criar(
    IN p_id_veiculo INT, IN p_id_mecanico INT,
    IN p_observacoes TEXT, OUT p_id INT
)
BEGIN
    INSERT INTO ordens_servico (id_veiculo, id_mecanico, observacoes)
    VALUES (p_id_veiculo, p_id_mecanico, p_observacoes);
    SET p_id = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_os_atualizar(
    IN p_id INT, IN p_id_mecanico INT, IN p_status VARCHAR(20),
    IN p_observacoes TEXT, OUT p_afetados INT
)
BEGIN
    UPDATE ordens_servico SET id_mecanico = p_id_mecanico,
        status = p_status, observacoes = p_observacoes
     WHERE id_os = p_id;
    SET p_afetados = ROW_COUNT();
END$$

-- Exclui itens explicitamente: ações de cascata do MySQL não disparam triggers,
-- e sem isso o estoque das peças não seria reposto.
CREATE PROCEDURE sp_os_excluir(IN p_id INT, OUT p_afetados INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    DELETE FROM os_pecas WHERE id_os = p_id;
    DELETE FROM os_servicos WHERE id_os = p_id;
    DELETE FROM ordens_servico WHERE id_os = p_id;
    SET p_afetados = ROW_COUNT();
    COMMIT;
END$$

DELIMITER ;
