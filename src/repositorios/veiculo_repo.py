from src.db import get_cursor


def criar_veiculo(
    id_cliente: int, placa: str, marca: str, modelo: str, ano: int, km_atual: int
) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_veiculo_criar",
            (id_cliente, placa, marca, modelo, ano, km_atual, 0),
        )
        return int(resultado[-1])


def listar_veiculos() -> list[dict]:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT v.id_veiculo, v.placa, v.marca, v.modelo, v.ano, "
            "v.km_atual, v.id_cliente, c.nome AS cliente "
            "FROM veiculos v JOIN clientes c ON c.id_cliente = v.id_cliente "
            "ORDER BY v.placa LIMIT 500"
        )
        return cursor.fetchall()


def obter_veiculo(id_veiculo: int) -> dict | None:
    with get_cursor() as cursor:
        cursor.execute(
            "SELECT id_veiculo, id_cliente, placa, marca, modelo, ano, km_atual "
            "FROM veiculos WHERE id_veiculo = %s",
            (id_veiculo,),
        )
        return cursor.fetchone()


def atualizar_veiculo(
    id_veiculo: int, id_cliente: int, placa: str, marca: str,
    modelo: str, ano: int, km_atual: int
) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc(
            "sp_veiculo_atualizar",
            (id_veiculo, id_cliente, placa, marca, modelo, ano, km_atual, 0),
        )
        return int(resultado[-1])


def excluir_veiculo(id_veiculo: int) -> int:
    with get_cursor(dictionary=False, commit=True) as cursor:
        resultado = cursor.callproc("sp_veiculo_excluir", (id_veiculo, 0))
        return int(resultado[-1])
