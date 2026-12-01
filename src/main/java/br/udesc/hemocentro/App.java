package br.udesc.hemocentro;

import br.udesc.hemocentro.banco.Conexao;
import br.udesc.hemocentro.banco.Consultas;
import br.udesc.hemocentro.banco.Crud;
import br.udesc.hemocentro.banco.Tabela;
import br.udesc.hemocentro.console.Entrada;
import br.udesc.hemocentro.console.Saida;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Rede VidaSangue: aplicação de console sobre o banco "hemocentro".
 * Java + JDBC (driver do PostgreSQL), sem ORM.
 */
public final class App {

    /** As 14 tabelas, na ordem em que podem ser preenchidas (as referenciadas antes). */
    static final String[] TABELAS = {
        "unidade", "pessoa", "telefone_pessoa", "doador", "profissional",
        "triagem", "doacao", "tipo_exame", "resultado_exame", "bolsa",
        "hospital", "solicitacao", "item_solicitacao", "envio"
    };

    private final Connection conn;
    private final Crud crud;
    private final Consultas consultas;

    private App(Connection conn) {
        this.conn = conn;
        this.crud = new Crud(conn);
        this.consultas = new Consultas(conn);
    }

    public static void main(String[] args) {
        try (Connection conn = Conexao.abrir()) {
            System.out.println("Conectado: " + conn.getMetaData().getURL()
                    + " (" + conn.getMetaData().getDatabaseProductName() + " "
                    + conn.getMetaData().getDatabaseProductVersion() + ")");
            new App(conn).menu();
        } catch (SQLException e) {
            System.out.println("Não foi possível conectar ao banco.");
            Saida.erro(e);
            System.out.println("Confira db.properties (veja o README).");
            System.exit(1);
        }
    }

    private void menu() {
        while (true) {
            System.out.println();
            System.out.println("===== Rede VidaSangue: hemocentros =====");
            System.out.println(" 1. Listar as tuplas de uma tabela");
            System.out.println(" 2. Listar as tuplas de TODAS as tabelas");
            System.out.println(" 3. Inserir tupla");
            System.out.println(" 4. Remover tupla");
            System.out.println(" 5. Consulta com junção (Q1)");
            System.out.println(" 6. Consulta com subconsulta e agregação (Q2)");
            System.out.println(" 7. Outras consultas (Q3 a Q6)");
            System.out.println(" 8. Recriar o banco com os dados de teste");
            System.out.println(" 0. Sair");
            int op = Entrada.inteiro("Opção: ", 0, 8);
            if (op == 0) {
                return;
            }
            try {
                switch (op) {
                    case 1: crud.listar(escolherTabela()); break;
                    case 2: listarTodas(); break;
                    case 3: crud.inserir(escolherTabela()); break;
                    case 4: crud.remover(escolherTabela()); break;
                    case 5: consultas.q1(); break;
                    case 6: consultas.q2(); break;
                    case 7: outrasConsultas(); break;
                    case 8: recriar(); break;
                    default: break;
                }
            } catch (SQLException e) {
                Saida.erro(e);
            }
        }
    }

    private Tabela escolherTabela() throws SQLException {
        System.out.println();
        for (int i = 0; i < TABELAS.length; i++) {
            System.out.printf(" %2d. %-18s (%d tuplas)%n", i + 1, TABELAS[i], crud.contar(TABELAS[i]));
        }
        int i = Entrada.inteiro("Tabela: ", 1, TABELAS.length);
        return Tabela.carregar(conn, TABELAS[i - 1]);
    }

    private void listarTodas() throws SQLException {
        for (String nome : TABELAS) {
            System.out.println();
            System.out.println("### " + nome.toUpperCase());
            crud.listar(Tabela.carregar(conn, nome));
        }
    }

    private void outrasConsultas() throws SQLException {
        System.out.println();
        System.out.println(" 3. Estoque liberado por unidade, componente e tipo");
        System.out.println(" 4. Bolsas que vencem nos próximos 3 dias");
        System.out.println(" 5. Doadores aptos a doar numa data");
        System.out.println(" 6. Solicitações em aberto: pedido × enviado");
        int q = Entrada.inteiro("Consulta: ", 3, 6);
        switch (q) {
            case 3: consultas.q3(); break;
            case 4: consultas.q4(pedirData()); break;
            case 5: consultas.q5(pedirData()); break;
            default: consultas.q6(); break;
        }
    }

    private static Date pedirData() {
        String s = Entrada.linha("Data de referência dd/mm/aaaa [Enter = 23/11/2026, a dos dados de teste]: ");
        if (s.isEmpty()) {
            return Consultas.DATA_REFERENCIA;
        }
        try {
            String[] p = s.split("/");
            return Date.valueOf(p[2] + "-" + p[1] + "-" + p[0]);
        } catch (RuntimeException e) {
            System.out.println("  Data inválida; usando 23/11/2026.");
            return Consultas.DATA_REFERENCIA;
        }
    }

    /** Roda sql/schema.sql e sql/seed.sql: apaga tudo e recarrega os dados de teste. */
    private void recriar() throws SQLException {
        if (!Entrada.confirma("Isso APAGA todas as tabelas e recarrega os dados de teste. Continuar?")) {
            return;
        }
        for (String arq : new String[] {"sql/schema.sql", "sql/seed.sql"}) {
            String script;
            try {
                script = new String(Files.readAllBytes(Paths.get(arq)), StandardCharsets.UTF_8);
            } catch (IOException e) {
                System.out.println("  Não achei " + arq + ". Rode o app a partir da pasta do projeto.");
                return;
            }
            try (Statement st = conn.createStatement()) {
                st.execute(script);
            }
            System.out.println("  OK: " + arq);
        }
    }
}
