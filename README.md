# Banco de dados de uma rede de hemocentros

Projeto final de Banco de Dados I (UDESC CCT, 2026/2).
Autor: João Pedro Hanisch.

O banco controla o ciclo do sangue numa rede de hemocentros, do cadastro do doador ao envio
das bolsas para os hospitais. A aplicação é um programa de console em Java que acessa o
PostgreSQL pela API JDBC, sem framework de banco de dados.

O banco tem 14 tabelas. A aplicação usa 7, relacionadas entre si: `unidade`, `pessoa`,
`doador`, `profissional`, `triagem`, `doacao` e `bolsa`.

| Requisito | Opção do menu | Código |
|---|---|---|
| Inserir em todas as tabelas | 1 | `inserir`, em cada classe de `tabelas/` |
| Remover de todas as tabelas | 2 | `remover`, em cada classe de `tabelas/` |
| Listar todas as tabelas | 3 | `listar`, em cada classe de `tabelas/` |
| Junção entre duas tabelas | 4 | `Consultas.juncao` |
| Subconsulta e agregação | 5 | `Consultas.subconsulta` |

## Como rodar

Precisa de JDK 17, Maven e PostgreSQL.

1. Crie o banco:

   ```bash
   createdb hemocentro
   psql -d hemocentro -f sql/schema.sql
   psql -d hemocentro -f sql/seed.sql
   ```

   Ou restaure o backup num banco vazio: `psql -d hemocentro -f sql/hemocentro_backup.sql`.

2. Copie `db.properties.example` para `db.properties` e ajuste usuário e senha.
3. Na pasta do projeto: `mvn compile exec:java`

## Estrutura

```
src/main/java/br/udesc/hemocentro/
    App          menu
    Conexao      conexão JDBC
    Console      leitura do teclado e impressão dos resultados
    Consultas    as duas consultas
    tabelas/     uma classe por tabela, com o INSERT, o SELECT e o DELETE dela
sql/
    schema.sql              criação das tabelas
    seed.sql                dados de teste fictícios
    consultas.sql           as duas consultas
    hemocentro_backup.sql   backup do banco (pg_dump)
```
