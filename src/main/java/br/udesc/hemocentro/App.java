package br.udesc.hemocentro;

import br.udesc.hemocentro.tabelas.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;

/** Menu da aplicação. */
public class App {

    private static final Tabela[] TABELAS = {
        new Unidade(), new Pessoa(), new Doador(), new Profissional(),
        new Triagem(), new Doacao(), new Bolsa()
    };

    public static void main(String[] args) throws SQLException, IOException {
        try (Connection con = Conexao.abrir()) {
            int opcao;
            do {
                opcao = menu();
                try {
                    switch (opcao) {
                        case 1 -> escolherTabela().inserir(con);
                        case 2 -> escolherTabela().remover(con);
                        case 3 -> listarTodas(con);
                        case 4 -> Consultas.juncao(con);
                        case 5 -> Consultas.subconsulta(con);
                        default -> { }
                    }
                } catch (SQLException e) {
                    // PK repetida, FK inexistente, CHECK violado: o banco explica na mensagem
                    System.out.println("O banco recusou: " + e.getMessage());
                }
            } while (opcao != 0);
        }
    }

    private static int menu() {
        System.out.println();
        System.out.println("===== Rede de hemocentros =====");
        System.out.println("1 - Inserir tupla");
        System.out.println("2 - Remover tupla");
        System.out.println("3 - Listar todas as tabelas");
        System.out.println("4 - Consulta com junção: bolsas liberadas e suas unidades");
        System.out.println("5 - Consulta com subconsulta e agregação: unidades com estoque abaixo da média");
        System.out.println("0 - Sair");
        return Console.inteiro("opção");
    }

    private static Tabela escolherTabela() {
        for (int i = 0; i < TABELAS.length; i++) {
            System.out.println("  " + (i + 1) + " - " + TABELAS[i].nome());
        }
        int n = Console.inteiro("tabela");
        while (n < 1 || n > TABELAS.length) {
            n = Console.inteiro("tabela (1 a " + TABELAS.length + ")");
        }
        return TABELAS[n - 1];
    }

    private static void listarTodas(Connection con) throws SQLException {
        for (Tabela t : TABELAS) {
            System.out.println();
            System.out.println("--- " + t.nome() + " ---");
            t.listar(con);
        }
    }
}
