# Banco de dados de uma rede de hemocentros

Projeto final de Banco de Dados I (UDESC CCT, 2026/2).
Autor: João Pedro Hanisch.

O banco controla o ciclo do sangue numa rede de hemocentros: cadastro de doadores e
profissionais, triagem, doação, exames sorológicos, fracionamento em bolsas, estoque
por unidade e envio de bolsas para os hospitais. A aplicação é um programa de console
em Java que acessa o PostgreSQL só pela API JDBC, sem nenhum framework de BD.

## Onde está cada parte do trabalho

| Item do enunciado | Onde encontrar |
|---|---|
| 1. Sumário executivo | [`docs/documento-final.pdf`](docs/documento-final.pdf), seção 1 |
| 2. Esquema conceitual EER (com RIs) | [`docs/eer.png`](docs/eer.png), fonte do brModelo em [`docs/eer.brM3`](docs/eer.brM3) e seção 2 do documento |
| 3. Esquema lógico (dicionário de dados) | [`docs/documento-final.pdf`](docs/documento-final.pdf), seção 3, e a DDL em [`sql/schema.sql`](sql/schema.sql) |
| 4. Fontes da aplicação e banco de dados | [`src/main/java`](src/main/java) e [`sql/`](sql) |
| 5. Vídeo de demonstração | link na seção 5 do documento |

| Requisito da aplicação | Opção do menu | Código |
|---|---|---|
| Inserir tuplas em todas as tabelas | 3 | [`Crud.inserir`](src/main/java/br/udesc/hemocentro/banco/Crud.java) |
| Remover tuplas de todas as tabelas | 4 | [`Crud.remover`](src/main/java/br/udesc/hemocentro/banco/Crud.java) |
| Listar todas as tuplas de todas as tabelas | 1 (uma tabela) e 2 (todas) | [`Crud.listar`](src/main/java/br/udesc/hemocentro/banco/Crud.java) |
| Consulta com junção entre duas tabelas | 5 (Q1: bolsa ⋈ unidade) | [`Consultas`](src/main/java/br/udesc/hemocentro/banco/Consultas.java) e [`sql/consultas.sql`](sql/consultas.sql) |
| Consulta com subconsulta e função de agregação | 6 (Q2: tipos com estoque abaixo da média) | [`Consultas`](src/main/java/br/udesc/hemocentro/banco/Consultas.java) e [`sql/consultas.sql`](sql/consultas.sql) |

O app usa as 14 tabelas do banco. A opção 7 traz outras quatro consultas (Q3 a Q6) e a
opção 8 recria o banco com os dados de teste.

## Como rodar

Precisa do **JDK 17**, do **Maven** e do **PostgreSQL**.

1. Crie o banco, pelos scripts:

   ```bash
   createdb hemocentro
   psql -d hemocentro -f sql/schema.sql
   psql -d hemocentro -f sql/seed.sql
   ```

   ou pelo backup: `createdb hemocentro && psql -d hemocentro -f sql/hemocentro_backup.sql`
   (o backup também abre no Query Tool do pgAdmin, num banco vazio).

2. Copie `db.properties.example` para `db.properties` e ajuste o usuário e a senha do PostgreSQL.

3. Rode o app na pasta do projeto:

   ```bash
   mvn compile exec:java
   ```

Em uma IDE (IntelliJ, VS Code, Eclipse), basta abrir a pasta como projeto Maven e rodar
a classe `br.udesc.hemocentro.App`. O Maven baixa sozinho o driver JDBC do PostgreSQL,
que é a única dependência.

## Estrutura do código

```
src/main/java/br/udesc/hemocentro/
    App                     menu da aplicação
    banco/
        Conexao             DriverManager.getConnection com os dados de db.properties
        Crud                INSERT, DELETE e SELECT com PreparedStatement
        Consultas           Q1 a Q6
        Tabela              colunas, chaves e CHECKs lidos do catálogo (DatabaseMetaData)
    console/
        Entrada, Saida      teclado, conversão de tipos, tabelas e mensagens de erro
sql/
    schema.sql              DDL das 14 tabelas, com PK, FK, UNIQUE e CHECK
    seed.sql                dados de teste fictícios (data de referência: 23/11/2026)
    consultas.sql           as consultas do app, para rodar direto no psql ou no pgAdmin
    hemocentro_backup.sql   backup completo do banco (pg_dump --inserts)
docs/                       documento final e EER
```

Todo comando é SQL escrito à mão. Os valores sempre vão como parâmetro (`?`) do
`PreparedStatement`, e o app mostra cada SQL antes de executar. Como as colunas e as
chaves vêm do catálogo do banco, inserir e remover funcionam nas 14 tabelas sem uma
classe por tabela. Os erros do banco (PK duplicada, FK, CHECK, NOT NULL) aparecem com
a regra violada.
