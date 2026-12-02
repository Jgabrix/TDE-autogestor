from src.db import get_cursor


def criar_os(id_veiculo: int, id_mecanico: int, observacoes: str | None = None) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_os_criar", (id_veiculo, id_mecanico, observacoes, 0)
        )
        return int(resultado[-1])


def listar_os() -> list[dict]:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT id_os, data_abertura, data_fechamento, status, valor_total, "
            "id_cliente, cliente, id_veiculo, placa, marca, modelo, "
            "id_mecanico, mecanico FROM vw_os_resumo "
            "ORDER BY data_abertura DESC LIMIT 500"
        )
        return cursor.fetchall()


def obter_os(id_os: int) -> dict | None:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT id_os, data_abertura, data_fechamento, status, valor_total, "
            "id_veiculo, id_mecanico, observacoes "
            "FROM ordens_servico WHERE id_os = %s",
            (id_os,),
        )
        return cursor.fetchone()


def atualizar_os(
    id_os: int, id_mecanico: int, status: str, observacoes: str | None
) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_os_atualizar", (id_os, id_mecanico, status, observacoes, 0)
        )
        return int(resultado[-1])


def excluir_os(id_os: int) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc("sp_os_excluir", (id_os, 0))
        return int(resultado[-1])
