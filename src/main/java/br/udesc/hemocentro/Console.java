package br.udesc.hemocentro;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.DateTimeException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.ResolverStyle;
import java.util.Scanner;

/** Leitura do teclado e impressão do resultado das consultas. */
public class Console {

    private static final Scanner TECLADO = new Scanner(System.in);
    private static final DateTimeFormatter DATA = DateTimeFormatter.ofPattern("dd/MM/uuuu").withResolverStyle(ResolverStyle.STRICT);
    private static final DateTimeFormatter DATA_HORA = DateTimeFormatter.ofPattern("dd/MM/uuuu HH:mm").withResolverStyle(ResolverStyle.STRICT);

    /** Lê um texto. Enter sem digitar nada devolve null (vira NULL no banco). */
    public static String texto(String rotulo) {
        System.out.print("  " + rotulo + ": ");
        String s = TECLADO.nextLine().trim();
        return s.isEmpty() ? null : s;
    }

    /** Igual a texto(), mas em maiúsculas (para valores como POSTO, APTO, A, B). */
    public static String codigo(String rotulo) {
        String s = texto(rotulo);
        return s == null ? null : s.toUpperCase();
    }

    public static int inteiro(String rotulo) {
        while (true) {
            try {
                return Integer.parseInt(String.valueOf(texto(rotulo)));
            } catch (NumberFormatException e) {
                System.out.println("  Digite um número inteiro.");
            }
        }
    }

    public static BigDecimal decimal(String rotulo) {
        while (true) {
            try {
                return new BigDecimal(String.valueOf(texto(rotulo)).replace(',', '.'));
            } catch (NumberFormatException e) {
                System.out.println("  Digite um número, por exemplo 62,5.");
            }
        }
    }

    public static Date data(String rotulo) {
        while (true) {
            try {
                return Date.valueOf(LocalDate.parse(String.valueOf(texto(rotulo + " (dd/mm/aaaa)")), DATA));
            } catch (DateTimeException e) {
                System.out.println("  Data inválida.");
            }
        }
    }

    public static Timestamp dataHora(String rotulo) {
        while (true) {
            try {
                return Timestamp.valueOf(LocalDateTime.parse(
                        String.valueOf(texto(rotulo + " (dd/mm/aaaa hh:mm)")), DATA_HORA));
            } catch (DateTimeException e) {
                System.out.println("  Data e hora inválidas.");
            }
        }
    }

    /** Imprime todas as linhas do ResultSet: o nome das colunas e depois os valores. */
    public static void imprimir(ResultSet rs) throws SQLException {
        ResultSetMetaData colunas = rs.getMetaData();
        int n = colunas.getColumnCount();
        int tuplas = 0;
        for (int i = 1; i <= n; i++) {
            System.out.print((i > 1 ? " | " : "") + colunas.getColumnLabel(i));
        }
        System.out.println();
        while (rs.next()) {
            for (int i = 1; i <= n; i++) {
                System.out.print((i > 1 ? " | " : "") + rs.getString(i));
            }
            System.out.println();
            tuplas++;
        }
        System.out.println("(" + tuplas + " tuplas)");
    }
}
