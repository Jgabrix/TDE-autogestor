from src.db import get_cursor


def criar_cliente(nome: str, cpf: str, telefone: str, email: str | None = None) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_cliente_criar", (nome, cpf, telefone, email, 0)
        )
        return int(resultado[-1])


def listar_clientes() -> list[dict]:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT id_cliente, nome, cpf, telefone, email, data_cadastro "
            "FROM clientes ORDER BY nome LIMIT 500"
        )
        return cursor.fetchall()


def obter_cliente(id_cliente: int) -> dict | None:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT id_cliente, nome, cpf, telefone, email, data_cadastro "
            "FROM clientes WHERE id_cliente = %s",
            (id_cliente,),
        )
        return cursor.fetchone()


def atualizar_cliente(
    id_cliente: int, nome: str, cpf: str, telefone: str, email: str | None
) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_cliente_atualizar",
            (id_cliente, nome, cpf, telefone, email, 0),
        )
        return int(resultado[-1])


def excluir_cliente(id_cliente: int) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc("sp_cliente_excluir", (id_cliente, 0))
        return int(resultado[-1])
