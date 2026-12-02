-- sql/01_esquema.sql
DROP DATABASE IF EXISTS autogestor_db;
CREATE DATABASE autogestor_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE autogestor_db;

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    email VARCHAR(120) UNIQUE,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE veiculos (
    id_veiculo INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    placa CHAR(7) NOT NULL UNIQUE,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(60) NOT NULL,
    ano SMALLINT NOT NULL CHECK (ano >= 1950 AND ano <= 2030),
    km_atual INT NOT NULL DEFAULT 0 CHECK (km_atual >= 0),
    CONSTRAINT fk_veiculo_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE mecanicos (
    id_mecanico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    especialidade VARCHAR(80) NOT NULL,
    comissao_percentual DECIMAL(5,2) NOT NULL DEFAULT 10.00
        CHECK (comissao_percentual >= 0 AND comissao_percentual <= 50),
    ativo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE fornecedores (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    email VARCHAR(120)
) ENGINE=InnoDB;

CREATE TABLE pecas (
    id_peca INT AUTO_INCREMENT PRIMARY KEY,
    id_fornecedor INT NOT NULL,
    codigo_sku VARCHAR(30) NOT NULL UNIQUE,
    nome VARCHAR(120) NOT NULL,
    preco_custo DECIMAL(10,2) NOT NULL CHECK (preco_custo > 0),
    preco_venda DECIMAL(10,2) NOT NULL CHECK (preco_venda > 0),
    estoque_atual INT NOT NULL DEFAULT 0 CHECK (estoque_atual >= 0),
    estoque_minimo INT NOT NULL DEFAULT 5 CHECK (estoque_minimo >= 0),
    CONSTRAINT fk_peca_fornecedor
        FOREIGN KEY (id_fornecedor) REFERENCES fornecedores(id_fornecedor)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE servicos (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(150) NOT NULL UNIQUE,
    valor_base DECIMAL(10,2) NOT NULL CHECK (valor_base > 0),
    tempo_estimado_min INT NOT NULL CHECK (tempo_estimado_min > 0)
) ENGINE=InnoDB;

CREATE TABLE ordens_servico (
    id_os INT AUTO_INCREMENT PRIMARY KEY,
    id_veiculo INT NOT NULL,
    id_mecanico INT NOT NULL,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_fechamento DATETIME NULL,
    status ENUM('ABERTA', 'EM_ANDAMENTO', 'CONCLUIDA', 'CANCELADA') NOT NULL DEFAULT 'ABERTA',
    observacoes TEXT,
    valor_total DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (valor_total >= 0),
    CONSTRAINT fk_os_veiculo
        FOREIGN KEY (id_veiculo) REFERENCES veiculos(id_veiculo)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_os_mecanico
        FOREIGN KEY (id_mecanico) REFERENCES mecanicos(id_mecanico)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE os_pecas (
    id_os INT NOT NULL,
    id_peca INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario_aplicado DECIMAL(10,2) NOT NULL CHECK (preco_unitario_aplicado > 0),
    PRIMARY KEY (id_os, id_peca),
    CONSTRAINT fk_os_pecas_os
        FOREIGN KEY (id_os) REFERENCES ordens_servico(id_os)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_os_pecas_peca
        FOREIGN KEY (id_peca) REFERENCES pecas(id_peca)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE os_servicos (
    id_os INT NOT NULL,
    id_servico INT NOT NULL,
    valor_cobrado DECIMAL(10,2) NOT NULL CHECK (valor_cobrado > 0),
    tempo_minutos INT NOT NULL CHECK (tempo_minutos > 0),
    PRIMARY KEY (id_os, id_servico),
    CONSTRAINT fk_os_servicos_os
        FOREIGN KEY (id_os) REFERENCES ordens_servico(id_os)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_os_servicos_servico
        FOREIGN KEY (id_servico) REFERENCES servicos(id_servico)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_os INT NOT NULL,
    data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    forma_pagamento ENUM('PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'DINHEIRO', 'BOLETO') NOT NULL,
    valor_pago DECIMAL(12,2) NOT NULL CHECK (valor_pago > 0),
    CONSTRAINT fk_pagamento_os
        FOREIGN KEY (id_os) REFERENCES ordens_servico(id_os)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
