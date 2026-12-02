USE autogestor_db;

-- Troque as duas senhas de exemplo antes de executar este arquivo.
-- Execute com uma conta administrativa do MySQL, nunca pela aplicação.
CREATE ROLE IF NOT EXISTS 'autogestor_app_role';

CREATE USER IF NOT EXISTS 'app_autogestor'@'localhost'
    IDENTIFIED BY 'troque_esta_senha';
CREATE USER IF NOT EXISTS 'autogestor_admin'@'localhost'
    IDENTIFIED BY 'troque_a_senha_admin';

GRANT ALL PRIVILEGES ON autogestor_db.* TO 'autogestor_admin'@'localhost';

-- A aplicação só lê dados e chama rotinas. Escritas passam por procedures.
GRANT SELECT ON autogestor_db.* TO 'autogestor_app_role';
GRANT EXECUTE ON autogestor_db.* TO 'autogestor_app_role';
GRANT 'autogestor_app_role' TO 'app_autogestor'@'localhost';
SET DEFAULT ROLE 'autogestor_app_role' TO 'app_autogestor'@'localhost';

-- Confirme a concessão com SHOW GRANTS FOR 'app_autogestor'@'localhost';
