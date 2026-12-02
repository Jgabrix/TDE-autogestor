from src.repositorios import cliente_repo, os_repo, veiculo_repo


def ler_int(rotulo: str) -> int:
    return int(input(rotulo).strip())


def listar_registros(registros: list[dict]) -> None:
    if not registros:
        print("Nenhum registro encontrado.")
        return
    for registro in registros:
        print(registro)


def menu_clientes() -> None:
    print("\nClientes: 1 listar | 2 criar | 3 atualizar | 4 excluir")
    opcao = input("> ").strip()
    if opcao == "1":
        listar_registros(cliente_repo.listar_clientes())
    elif opcao == "2":
        id_novo = cliente_repo.criar_cliente(
            input("Nome: ").strip(), input("CPF (11 dígitos): ").strip(),
            input("Telefone: ").strip(), input("E-mail (opcional): ").strip() or None,
        )
        print(f"Cliente criado com id {id_novo}.")
    elif opcao == "3":
        id_cliente = ler_int("ID: ")
        afetados = cliente_repo.atualizar_cliente(
            id_cliente, input("Nome: ").strip(), input("CPF: ").strip(),
            input("Telefone: ").strip(), input("E-mail (opcional): ").strip() or None,
        )
        print("Cliente atualizado." if afetados else "Nenhuma linha alterada.")
    elif opcao == "4":
        afetados = cliente_repo.excluir_cliente(ler_int("ID: "))
        print("Cliente excluído." if afetados else "Cliente não encontrado.")


def menu_veiculos() -> None:
    print("\nVeículos: 1 listar | 2 criar | 3 atualizar | 4 excluir")
    opcao = input("> ").strip()
    if opcao == "1":
        listar_registros(veiculo_repo.listar_veiculos())
    elif opcao == "2":
        novo_id = veiculo_repo.criar_veiculo(
            ler_int("ID do cliente: "), input("Placa: ").strip().upper(),
            input("Marca: ").strip(), input("Modelo: ").strip(),
            ler_int("Ano: "), ler_int("Quilometragem: "),
        )
        print(f"Veículo criado com id {novo_id}.")
    elif opcao == "3":
        id_veiculo = ler_int("ID do veículo: ")
        afetados = veiculo_repo.atualizar_veiculo(
            id_veiculo, ler_int("ID do cliente: "),
            input("Placa: ").strip().upper(), input("Marca: ").strip(),
            input("Modelo: ").strip(), ler_int("Ano: "), ler_int("Quilometragem: "),
        )
        print("Veículo atualizado." if afetados else "Nenhuma linha alterada.")
    elif opcao == "4":
        afetados = veiculo_repo.excluir_veiculo(ler_int("ID do veículo: "))
        print("Veículo excluído." if afetados else "Veículo não encontrado.")


def menu_os() -> None:
    print("\nOrdens de serviço: 1 listar | 2 criar | 3 atualizar | 4 excluir")
    opcao = input("> ").strip()
    if opcao == "1":
        listar_registros(os_repo.listar_os())
    elif opcao == "2":
        novo_id = os_repo.criar_os(
            ler_int("ID do veículo: "), ler_int("ID do mecânico: "),
            input("Observações (opcional): ").strip() or None,
        )
        print(f"OS criada com id {novo_id}.")
    elif opcao == "3":
        id_os = ler_int("ID da OS: ")
        status = input("Status (ABERTA, EM_ANDAMENTO, CONCLUIDA, CANCELADA): ").strip().upper()
        afetados = os_repo.atualizar_os(
            id_os, ler_int("ID do mecânico: "), status,
            input("Observações (opcional): ").strip() or None,
        )
        print("OS atualizada." if afetados else "Nenhuma linha alterada.")
    elif opcao == "4":
        afetados = os_repo.excluir_os(ler_int("ID da OS: "))
        print("OS excluída." if afetados else "OS não encontrada.")


def main() -> None:
    while True:
        print("\nAutoGestor | 1 clientes | 2 veículos | 3 ordens de serviço | 0 sair")
        opcao = input("> ").strip()
        if opcao == "0":
            break
        try:
            if opcao == "1":
                menu_clientes()
            elif opcao == "2":
                menu_veiculos()
            elif opcao == "3":
                menu_os()
            else:
                print("Opção inválida.")
        except ValueError:
            print("Entrada inválida: digite um número inteiro onde for pedido um número.")
        except RuntimeError as erro:
            print(f"Não foi possível concluir a operação: {erro}")


if __name__ == "__main__":
    main()
