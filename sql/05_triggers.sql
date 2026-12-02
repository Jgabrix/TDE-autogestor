USE autogestor_db;
DELIMITER $$

CREATE TRIGGER bi_os_pecas_validar_estoque
BEFORE INSERT ON os_pecas
FOR EACH ROW
BEGIN
    DECLARE v_estoque INT;
    SELECT estoque_atual INTO v_estoque
      FROM pecas WHERE id_peca = NEW.id_peca FOR UPDATE;
    IF NEW.quantidade <= 0 OR v_estoque < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estoque insuficiente para a peça';
    END IF;
END$$

CREATE TRIGGER ai_os_pecas_atualizar_estoque_total
AFTER INSERT ON os_pecas
FOR EACH ROW
BEGIN
    UPDATE pecas SET estoque_atual = estoque_atual - NEW.quantidade
     WHERE id_peca = NEW.id_peca;
    UPDATE ordens_servico
       SET valor_total = valor_total + (NEW.quantidade * NEW.preco_unitario_aplicado)
     WHERE id_os = NEW.id_os;
END$$

CREATE TRIGGER bu_os_pecas_validar_estoque
BEFORE UPDATE ON os_pecas
FOR EACH ROW
BEGIN
    DECLARE v_estoque INT;
    IF NEW.id_os <> OLD.id_os THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não altere a OS da peça; remova e adicione na outra OS';
    END IF;
    IF NEW.id_peca <> OLD.id_peca THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não altere a peça; remova e adicione outra';
    END IF;
    SELECT estoque_atual INTO v_estoque
      FROM pecas WHERE id_peca = NEW.id_peca FOR UPDATE;
    IF NEW.quantidade <= 0 OR v_estoque + OLD.quantidade < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Estoque insuficiente para atualizar a peça';
    END IF;
END$$

CREATE TRIGGER au_os_pecas_atualizar_estoque_total
AFTER UPDATE ON os_pecas
FOR EACH ROW
BEGIN
    UPDATE pecas SET estoque_atual = estoque_atual + OLD.quantidade - NEW.quantidade
     WHERE id_peca = NEW.id_peca;
    UPDATE ordens_servico
       SET valor_total = valor_total
         - (OLD.quantidade * OLD.preco_unitario_aplicado)
         + (NEW.quantidade * NEW.preco_unitario_aplicado)
     WHERE id_os = NEW.id_os;
END$$

CREATE TRIGGER ad_os_pecas_repor_estoque_total
AFTER DELETE ON os_pecas
FOR EACH ROW
BEGIN
    UPDATE pecas SET estoque_atual = estoque_atual + OLD.quantidade
     WHERE id_peca = OLD.id_peca;
    UPDATE ordens_servico
       SET valor_total = GREATEST(0, valor_total - (OLD.quantidade * OLD.preco_unitario_aplicado))
     WHERE id_os = OLD.id_os;
END$$

CREATE TRIGGER ai_os_servicos_atualizar_total
AFTER INSERT ON os_servicos
FOR EACH ROW
BEGIN
    UPDATE ordens_servico SET valor_total = valor_total + NEW.valor_cobrado
     WHERE id_os = NEW.id_os;
END$$

CREATE TRIGGER bu_os_servicos_validar
BEFORE UPDATE ON os_servicos
FOR EACH ROW
BEGIN
    IF NEW.id_os <> OLD.id_os THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não altere a OS do serviço; remova e adicione na outra OS';
    END IF;
    IF NEW.id_servico <> OLD.id_servico THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não altere o serviço; remova e adicione outro';
    END IF;
END$$

CREATE TRIGGER au_os_servicos_atualizar_total
AFTER UPDATE ON os_servicos
FOR EACH ROW
BEGIN
    UPDATE ordens_servico
       SET valor_total = valor_total - OLD.valor_cobrado + NEW.valor_cobrado
     WHERE id_os = NEW.id_os;
END$$

CREATE TRIGGER ad_os_servicos_atualizar_total
AFTER DELETE ON os_servicos
FOR EACH ROW
BEGIN
    UPDATE ordens_servico
       SET valor_total = GREATEST(0, valor_total - OLD.valor_cobrado)
     WHERE id_os = OLD.id_os;
END$$

CREATE TRIGGER bi_pagamento_validar_saldo
BEFORE INSERT ON pagamentos
FOR EACH ROW
BEGIN
    DECLARE v_pago DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_total DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    SELECT valor_total, status INTO v_total, v_status
      FROM ordens_servico WHERE id_os = NEW.id_os;
    IF v_status IS NULL OR v_status = 'CANCELADA' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'OS inexistente ou cancelada';
    END IF;
    SELECT COALESCE(SUM(valor_pago), 0.00) INTO v_pago
      FROM pagamentos WHERE id_os = NEW.id_os;
    IF NEW.valor_pago <= 0 OR v_pago + NEW.valor_pago > v_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pagamento excede o saldo da ordem de serviço';
    END IF;
END$$

CREATE TRIGGER bu_pagamento_validar_saldo
BEFORE UPDATE ON pagamentos
FOR EACH ROW
BEGIN
    DECLARE v_pago DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_total DECIMAL(12,2) DEFAULT NULL;
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    IF NEW.id_os <> OLD.id_os THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não altere a OS do pagamento; estorne e registre novamente';
    END IF;
    SELECT valor_total, status INTO v_total, v_status
      FROM ordens_servico WHERE id_os = NEW.id_os;
    IF v_status IS NULL OR v_status = 'CANCELADA' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'OS inexistente ou cancelada';
    END IF;
    SELECT COALESCE(SUM(valor_pago), 0.00) INTO v_pago
      FROM pagamentos
     WHERE id_os = NEW.id_os AND id_pagamento <> OLD.id_pagamento;
    IF NEW.valor_pago <= 0 OR v_pago + NEW.valor_pago > v_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pagamento excede o saldo da ordem de serviço';
    END IF;
END$$

CREATE TRIGGER bu_os_preencher_data_fechamento
BEFORE UPDATE ON ordens_servico
FOR EACH ROW
BEGIN
    IF NEW.status IN ('CONCLUIDA', 'CANCELADA') AND NEW.data_fechamento IS NULL THEN
        SET NEW.data_fechamento = CURRENT_TIMESTAMP;
    END IF;
    IF NEW.status IN ('ABERTA', 'EM_ANDAMENTO') THEN
        SET NEW.data_fechamento = NULL;
    END IF;
END$$

DELIMITER ;
