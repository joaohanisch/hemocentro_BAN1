package br.udesc.hemocentro.console;

import java.sql.Date;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

/** Impressão de um ResultSet como tabela de texto e mensagens de erro do banco. */
public final class Saida {

    private static final int LARGURA_MAX = 40;

    private Saida() {
    }

    /** Imprime todas as linhas do ResultSet e devolve quantas foram. */
    public static int imprimir(ResultSet rs) throws SQLException {
        ResultSetMetaData md = rs.getMetaData();
        int n = md.getColumnCount();
        String[] cab = new String[n];
        int[] larg = new int[n];
        for (int i = 0; i < n; i++) {
            cab[i] = md.getColumnLabel(i + 1);
            larg[i] = cab[i].length();
        }
        List<String[]> linhas = new ArrayList<>();
        while (rs.next()) {
            String[] l = new String[n];
            for (int i = 0; i < n; i++) {
                l[i] = formatar(rs.getObject(i + 1));
                larg[i] = Math.max(larg[i], l[i].length());
            }
            linhas.add(l);
        }

        StringBuilder sep = new StringBuilder("+");
        for (int w : larg) {
            sep.append(repetir('-', w + 2)).append('+');
        }
        System.out.println(sep);
        System.out.println(linha(cab, larg));
        System.out.println(sep);
        for (String[] l : linhas) {
            System.out.println(linha(l, larg));
        }
        System.out.println(sep);
        System.out.println("(" + linhas.size() + (linhas.size() == 1 ? " tupla)" : " tuplas)"));
        return linhas.size();
    }

    private static String linha(String[] v, int[] larg) {
        StringBuilder sb = new StringBuilder("|");
        for (int i = 0; i < v.length; i++) {
            sb.append(' ').append(v[i]).append(repetir(' ', larg[i] - v[i].length())).append(" |");
        }
        return sb.toString();
    }

    private static String formatar(Object o) {
        String s;
        if (o == null) {
            s = "-";
        } else if (o instanceof Timestamp) {
            s = new SimpleDateFormat("dd/MM/yyyy HH:mm").format(o);
        } else if (o instanceof Date) {
            s = new SimpleDateFormat("dd/MM/yyyy").format(o);
        } else if (o instanceof Boolean) {
            s = ((Boolean) o) ? "sim" : "não";
        } else {
            s = o.toString();
        }
        if (s.length() > LARGURA_MAX) {
            s = s.substring(0, LARGURA_MAX - 1) + "…";
        }
        return s;
    }

    private static String repetir(char c, int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append(c);
        }
        return sb.toString();
    }

    public static void sql(String sql) {
        System.out.println("  SQL> " + sql);
    }

    /** Traduz o SQLSTATE do PostgreSQL para uma mensagem que explica a regra violada. */
    public static void erro(SQLException e) {
        String estado = e.getSQLState() == null ? "" : e.getSQLState();
        String motivo;
        switch (estado) {
            case "23505": motivo = "Já existe uma tupla com essa chave (PRIMARY KEY ou UNIQUE)."; break;
            case "23503": motivo = "Violação de chave estrangeira: o valor referenciado não existe, "
                                 + "ou outra tabela ainda referencia esta tupla."; break;
            case "23514": motivo = "Violação de restrição CHECK (regra do domínio)."; break;
            case "23502": motivo = "Coluna obrigatória (NOT NULL) ficou vazia."; break;
            case "22001": motivo = "Texto maior que o tamanho da coluna."; break;
            default:
                motivo = estado.startsWith("22") ? "Valor inválido para o tipo da coluna."
                                                 : "Erro do banco de dados.";
        }
        System.out.println("  ERRO: " + motivo);
        String msg = e.getMessage();
        if (msg != null) {
            for (String l : msg.split("\n")) {
                System.out.println("        " + l.trim());
            }
        }
    }
}
