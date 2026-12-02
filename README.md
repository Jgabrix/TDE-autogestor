# AutoGestor — Banco de dados e backend Python

Projeto integrador de oficina mecânica com MySQL 8 e Python 3.10+. O esquema tem 10 tabelas em InnoDB, duas associativas N:N com atributos próprios, três views, funções, procedures, triggers e consultas de negócio.

## Requisitos

- MySQL 8.0.18+ (CHECK, roles e CTE exigem MySQL 8; `EXPLAIN ANALYZE`, usado nas consultas 1, 2, 7, 10, 11 e 12, exige a 8.0.18).
- Python 3.10 ou superior.
- Git.

## Preparação

1. Crie e ative um ambiente virtual na raiz do repositório.
2. Instale dependências: `pip install -r requirements.txt`.
3. Copie `.env.example` para `.env` e ajuste host, porta, base, usuário e senha. Não versione `.env`.
4. O script `01_esquema.sql` apaga e recria `autogestor_db`; use-o somente quando quiser reconstruir do zero.
5. Execute os scripts em ordem, com uma conta administrativa do MySQL:

```sh
mysql -u root -p < sql/01_esquema.sql
mysql -u root -p < sql/02_carga_dados.sql
mysql -u root -p < sql/03_views.sql
mysql -u root -p < sql/04_rotinas.sql
mysql -u root -p < sql/05_triggers.sql
```

Antes de executar `sql/06_seguranca.sql`, substitua os dois valores de senha de exemplo no arquivo. Execute-o como administrador do MySQL. Configure o mesmo usuário/senha da aplicação em `.env`. O usuário `app_autogestor` recebe apenas SELECT e EXECUTE; as escritas do backend passam por procedures.

Para registrar a linha de base de planos, execute `sql/07_consultas.sql` e guarde a saída; depois crie os índices com `sql/08_indices.sql`, que repete os EXPLAIN no final. `docs/otimizacao.md` traz a comparação medida pela equipe (os tempos mudam de máquina para máquina; atualize a tabela com os seus).

`sql/09_demo_restricoes.sql` é opcional e contém comandos deliberadamente inválidos. Execute cada comando separadamente como `autogestor_admin` para observar a rejeição por CHECK, UNIQUE e FOREIGN KEY e guardar a saída como evidência; não use `app_autogestor`, pois a aplicação não tem privilégios de escrita direta.

## Executar o backend

Na raiz do projeto:

```sh
python -m src.main
```

O menu CLI oferece operações CRUD de clientes, veículos e ordens de serviço. A camada de conexão centraliza o carregamento do `.env`, fecha cursor/conexão e transforma erros do Connector em mensagens compreensíveis.

## Conteúdo

- `sql/01_esquema.sql`: esquema, chaves, checks e restrições.
- `sql/02_carga_dados.sql`: dados fictícios coerentes: 10.000 clientes, 3.010 veículos, 12.012 ordens de serviço com itens e pagamentos (volume necessário para os planos EXPLAIN).
- `sql/03_views.sql`: resumo de OS, estoque baixo e saldos.
- `sql/04_rotinas.sql`: functions de total/saldo, rotinas transacionais e procedures de CRUD.
- `sql/05_triggers.sql`: consistência de estoque, total, pagamentos e fechamento.
- `sql/06_seguranca.sql`: contas, role e privilégios mínimos da aplicação.
- `sql/07_consultas.sql`: doze consultas comentadas, com JOINs, agregações, HAVING, funções próprias, e EXPLAIN/EXPLAIN ANALYZE de linha de base nas consultas alvo de otimização.
- `sql/08_indices.sql`: oito índices secundários em cinco tabelas, cada um justificado, e EXPLAIN posterior.
- `sql/09_demo_restricoes.sql`: demonstrações opcionais de cinco rejeições de integridade (CHECK, UNIQUE e FOREIGN KEY).
- `docs/DER.svg`: diagrama entidade-relacionamento em formato de imagem vetorial.
- `docs/dicionario_dados.md`: dicionário (descrição, colunas, tipos, chaves, regras e ON DELETE) e justificativas de 3FN.
- `docs/otimizacao.md`: EXPLAIN antes e depois, tabela comparativa e justificativa de cada índice.

## Equipe e entrega

Preencha a tabela abaixo (nome, matrícula e e-mail de cada integrante) e o endereço do repositório GitHub antes de entregar.

| Integrante | Matrícula | E-mail |
| --- | --- | --- |
| | | |
| | | |
| | | |
| | | |
| | | |

Repositório: _(link do GitHub)_ Mantenha commits descritivos e integre mudanças por branches/PRs. O repositório local não contém credenciais; convide o professor como colaborador no GitHub e cada integrante deve publicar o link do repositório e o comprovante exigido pela disciplina no canal de entrega individual.

### Divisão sugerida do trabalho

Cada integrante trabalha em uma branch própria e fica responsável pelo grupo de arquivos abaixo. Assim, os commits ficam separados por assunto e as alterações entram em `main` por Pull Request.

| Responsável | Parte | Arquivos principais | Branch sugerida |
| --- | --- | --- | --- |
| João Gabriel Da Silva Gonçalves | Modelagem, chaves, restrições e documentação do modelo | `sql/01_esquema.sql`, `docs/DER.svg`, `docs/DER.md`, `docs/dicionario_dados.md` | `feat/modelagem` |
| Gabriel Philipe Moreira de Oliveira | Carga de dados, views, rotinas, triggers e privilégios | `sql/02_carga_dados.sql` a `sql/06_seguranca.sql` | `feat/rotinas-seguranca` |
| Andre Phillip Costa Serra | Consultas, demonstrações de integridade, índices e análise de desempenho | `sql/07_consultas.sql` a `sql/09_demo_restricoes.sql`, `docs/otimizacao.md` | `feat/consultas-indices` |
| Daniel Elias Castro Aguiar | Conexão Python, menu e repositórios CRUD | `src/`, `requirements.txt`, `.env.example` | `feat/backend-python` |
| João Gabriel da Silva Gonçalves | Integração, revisão do README, evidências e organização da entrega | `README.md`, revisão dos scripts e instruções de execução | `docs/integracao-entrega` |

Se a equipe tiver menos de cinco pessoas, combinem as partes 2 e 3 ou as partes 1 e 5. Evitem que duas pessoas alterem o mesmo arquivo ao mesmo tempo; mudanças que cruzem responsabilidades devem ser combinadas antes.

### Fluxo de branch, commit e Pull Request

Depois de clonar o repositório, cada pessoa atualiza `main`, cria a branch da sua parte e trabalha nela:

```sh
git switch main
git pull origin main
git switch -c feat/backend-python
```

Adicione somente os arquivos da sua parte e crie commits pequenos, com mensagens que expliquem a mudança:

```sh
git add src/
git add requirements.txt .env.example
git commit -m "feat(backend): implementar repositorios CRUD"
git push -u origin feat/backend-python
```

Depois, abra um Pull Request dessa branch para `main`. Exemplos de mensagens: `feat(db): criar esquema e restricoes`, `feat(sql): adicionar rotinas e triggers` e `perf(sql): incluir indices e planos EXPLAIN`. Nunca adicionem `.env`, senhas ou a pasta `.venv` ao Git.
