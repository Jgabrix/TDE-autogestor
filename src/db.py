import os
from contextlib import contextmanager

import mysql.connector
from dotenv import load_dotenv
from mysql.connector import Error

load_dotenv()

# Mensagens amigáveis para os erros de integridade mais comuns do MySQL.
MENSAGENS = {
    1062: "Já existe um registro com esse valor único (CPF, placa, e-mail ou outro campo).",
    1451: "Não é possível excluir: existem registros que dependem deste.",
    1452: "Referência inválida: o cliente, veículo ou mecânico informado não existe.",
    3819: "Valor recusado por uma regra de integridade (verifique ano, quantidade, valor etc.).",
    1265: "Valor inválido para o campo (por exemplo, um status que não existe).",
    1406: "Texto longo demais para o campo.",
    1644: None,  # mensagem vem do trigger/procedure e já é compreensível
    1045: "Usuário ou senha do banco incorretos. Confira o arquivo .env.",
    1049: "Banco de dados não encontrado. Execute os scripts da pasta sql/.",
    2003: "Não foi possível conectar ao servidor MySQL. Confira host, porta e se o serviço está ligado.",
}


def _mensagem(e: Error) -> str:
    amigavel = MENSAGENS.get(e.errno)
    return amigavel if amigavel else (e.msg or str(e))


def get_connection():
    usuario = os.getenv("DB_USER")
    senha = os.getenv("DB_PASSWORD")
    if not usuario or not senha:
        raise RuntimeError("Configure DB_USER e DB_PASSWORD no arquivo .env (use a conta da aplicação, nunca root).")
    try:
        return mysql.connector.connect(
            host=os.getenv("DB_HOST", "localhost"),
            port=int(os.getenv("DB_PORT", 3306)),
            database=os.getenv("DB_NAME", "autogestor_db"),
            user=usuario,
            password=senha,
            charset="utf8mb4",
        )
    except Error as e:
        raise RuntimeError(_mensagem(e)) from e


@contextmanager
def get_cursor(dictionary=True, commit=False):
    """Abre conexão e cursor; faz commit se pedido, rollback em erro e sempre fecha tudo.

    Para cursor.callproc use dictionary=False: com dicionário o driver devolve um dict
    em vez de uma tupla com os parâmetros OUT.
    """
    conn = None
    cursor = None
    try:
        conn = get_connection()
        cursor = conn.cursor(dictionary=dictionary)
        yield cursor
        if commit:
            conn.commit()
    except Error as e:
        if conn and conn.is_connected():
            conn.rollback()
        raise RuntimeError(_mensagem(e)) from e
    finally:
        if cursor:
            cursor.close()
        if conn and conn.is_connected():
            conn.close()
