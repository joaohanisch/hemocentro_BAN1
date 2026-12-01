# Rede de hemocentros

Projeto final de **Banco de Dados I**, UDESC CCT, 2026/2.

Sistema para controlar o ciclo do sangue numa rede de hemocentros: cadastro de doadores, triagem, coleta, exames, fracionamento em bolsas, estoque e envio para hospitais.

## Banco de dados (PostgreSQL)

```bash
createdb hemocentro
psql -d hemocentro -f sql/schema.sql    # 14 tabelas
psql -d hemocentro -f sql/seed.sql      # dados de teste fictícios
psql -d hemocentro -f sql/consultas.sql # consultas do app e extras
```

| Arquivo | Conteúdo |
|---|---|
| `sql/schema.sql` | DDL gerada do dicionário de dados |
| `sql/seed.sql` | Dados de teste (data de referência: 23/11/2026) |
| `sql/consultas.sql` | Q1 junção e Q2 subconsulta + agregação (exigidas), Q3–Q6 extras |
| `sql/hemocentro_backup.sql` | Backup completo do banco (`pg_dump --inserts`: esquema + dados em SQL puro). Restaure com `createdb hemocentro && psql -d hemocentro -f sql/hemocentro_backup.sql` ou abrindo o arquivo no Query Tool do pgAdmin num banco vazio |

## Aplicação (Java + JDBC, sem ORM)

App de console que acessa o banco só pela API JDBC (`java.sql`) com o driver oficial do PostgreSQL (`lib/postgresql-42.7.4.jar`). Todo comando é SQL escrito à mão e executado com `PreparedStatement`, e o app mostra cada SQL antes de rodar.

| Opção do menu | Requisito do enunciado |
|---|---|
| 1. Listar as tuplas de uma tabela · 2. Listar TODAS as tabelas | Listar todas as tuplas de todas as tabelas |
| 3. Inserir tupla (qualquer uma das 14 tabelas) | Inserir tuplas em todas as tabelas |
| 4. Remover tupla (pela chave primária, inclusive composta) | Remover tuplas de todas as tabelas |
| 5. Q1: bolsa ⋈ unidade | Consulta com junção entre duas tabelas |
| 6. Q2: tipos sanguíneos com estoque abaixo da média | Consulta com subconsulta e função de agregação |
| 7. Q3 a Q6 | Outras perguntas do sumário executivo |
| 8. Recriar o banco | Roda `schema.sql` + `seed.sql` |

As colunas, chaves e valores permitidos de cada tabela são lidos do catálogo com `DatabaseMetaData` (e `pg_constraint` para os `CHECK ... IN`). Assim, inserir e remover funcionam nas 14 tabelas sem uma classe por tabela. Os erros do banco (PK duplicada, FK, CHECK, NOT NULL) aparecem com a regra violada.

### Como rodar

Requisitos: JDK 8 ou mais novo e PostgreSQL com o banco `hemocentro` criado (pelos scripts acima ou pelo backup). O driver JDBC já está em `lib/`.

1. Copie `db.properties.example` para `db.properties` e ajuste o usuário e a senha do PostgreSQL.
2. Na pasta do projeto:

```bash
./run.sh        # macOS/Linux
run.bat         # Windows
```

Sem o script:

```bash
javac -encoding UTF-8 -d out -cp "lib/*" src/hemocentro/*.java
java -cp "out:lib/*" hemocentro.App      # no Windows: "out;lib/*"
```

| Arquivo | Papel |
|---|---|
| `App.java` | Menu |
| `Conexao.java` | `DriverManager.getConnection` com os dados de `db.properties` |
| `Crud.java` | INSERT / DELETE / SELECT com `PreparedStatement` |
| `Consultas.java` | Q1 a Q6 |
| `Tabela.java` | Leitura do catálogo (`DatabaseMetaData`) |
| `Entrada.java` / `Saida.java` | Teclado, conversão de tipos, impressão das tabelas e dos erros |
