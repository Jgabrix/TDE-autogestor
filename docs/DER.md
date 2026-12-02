# Diagrama entidade-relacionamento

```mermaid
erDiagram
    CLIENTES ||--o{ VEICULOS : possui
    VEICULOS ||--o{ ORDENS_SERVICO : recebe
    MECANICOS ||--o{ ORDENS_SERVICO : responsavel
    FORNECEDORES ||--o{ PECAS : fornece
    ORDENS_SERVICO ||--o{ OS_PECAS : contem
    PECAS ||--o{ OS_PECAS : utilizada
    ORDENS_SERVICO ||--o{ OS_SERVICOS : contem
    SERVICOS ||--o{ OS_SERVICOS : executado
    ORDENS_SERVICO ||--o{ PAGAMENTOS : recebe

    CLIENTES {
        int id_cliente PK
        varchar nome
        char cpf UK
        varchar telefone
        varchar email UK
        datetime data_cadastro
    }
    VEICULOS {
        int id_veiculo PK
        int id_cliente FK
        char placa UK
        varchar marca
        varchar modelo
        smallint ano
        int km_atual
    }
    MECANICOS {
        int id_mecanico PK
        char cpf UK
        varchar nome
        varchar especialidade
        decimal comissao_percentual
        boolean ativo
    }
    FORNECEDORES {
        int id_fornecedor PK
        char cnpj UK
        varchar razao_social
        varchar telefone
        varchar email
    }
    PECAS {
        int id_peca PK
        int id_fornecedor FK
        varchar codigo_sku UK
        varchar nome
        decimal preco_custo
        decimal preco_venda
        int estoque_atual
        int estoque_minimo
    }
    SERVICOS {
        int id_servico PK
        varchar descricao UK
        decimal valor_base
        int tempo_estimado_min
    }
    ORDENS_SERVICO {
        int id_os PK
        int id_veiculo FK
        int id_mecanico FK
        datetime data_abertura
        datetime data_fechamento
        varchar status
        text observacoes
        decimal valor_total
    }
    OS_PECAS {
        int id_os PK, FK
        int id_peca PK, FK
        int quantidade
        decimal preco_unitario_aplicado
    }
    OS_SERVICOS {
        int id_os PK, FK
        int id_servico PK, FK
        decimal valor_cobrado
        int tempo_minutos
    }
    PAGAMENTOS {
        int id_pagamento PK
        int id_os FK
        datetime data_pagamento
        varchar forma_pagamento
        decimal valor_pago
    }
```
