package br.udesc.hemocentro.console;

import br.udesc.hemocentro.banco.Tabela;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Scanner;

/** Leitura do teclado e conversão do texto digitado para o tipo da coluna. */
public final class Entrada {

    private static final Scanner IN = new Scanner(System.in, "UTF-8");

    private Entrada() {
    }

    public static String linha(String prompt) {
        System.out.print(prompt);
        if (!IN.hasNextLine()) {
            System.out.println();
            System.exit(0);
        }
        return IN.nextLine().trim();
    }

    public static int inteiro(String prompt, int min, int max) {
        while (true) {
            String s = linha(prompt);
            try {
                int v = Integer.parseInt(s);
                if (v >= min && v <= max) {
                    return v;
                }
            } catch (NumberFormatException e) {
                // pergunta de novo
            }
            System.out.println("  Digite um número de " + min + " a " + max + ".");
        }
    }

    public static boolean confirma(String prompt) {
        String s = linha(prompt + " (s/n): ").toLowerCase();
        return s.startsWith("s");
    }

    /**
     * Converte o texto para o objeto Java que o PreparedStatement espera
     * para a coluna. Lança IllegalArgumentException com a explicação
     * quando o texto não serve.
     */
    public static Object converter(Tabela.Coluna c, String s) {
        if (!c.valores.isEmpty()) {
            for (String v : c.valores) {
                if (v.equalsIgnoreCase(s)) {
                    return v;
                }
            }
            throw new IllegalArgumentException("valores aceitos: " + String.join(", ", c.valores));
        }
        switch (c.nomeTipo) {
            case "int2":
                return Short.valueOf(numero(s));
            case "int4": case "serial":
                return Integer.valueOf(numero(s));
            case "int8":
                return Long.valueOf(numero(s));
            case "numeric":
                try {
                    return new BigDecimal(s.replace(',', '.'));
                } catch (NumberFormatException e) {
                    throw new IllegalArgumentException("número decimal inválido (ex.: 72,5)");
                }
            case "bool":
                String b = s.toLowerCase();
                if (b.matches("s|sim|t|true|1")) {
                    return Boolean.TRUE;
                }
                if (b.matches("n|nao|não|f|false|0")) {
                    return Boolean.FALSE;
                }
                throw new IllegalArgumentException("responda s ou n");
            case "date":
                return data(s);
            case "timestamp":
                return dataHora(s);
            default:
                if (c.tamanho > 0 && s.length() > c.tamanho) {
                    throw new IllegalArgumentException("no máximo " + c.tamanho + " caracteres");
                }
                return s;
        }
    }

    private static String numero(String s) {
        if (!s.matches("-?\\d+")) {
            throw new IllegalArgumentException("número inteiro inválido");
        }
        return s;
    }

    private static Date data(String s) {
        if (s.equalsIgnoreCase("hoje")) {
            return new Date(System.currentTimeMillis());
        }
        for (String f : new String[] {"dd/MM/yyyy", "yyyy-MM-dd"}) {
            SimpleDateFormat fmt = new SimpleDateFormat(f);
            fmt.setLenient(false);
            try {
                return new Date(fmt.parse(s).getTime());
            } catch (ParseException e) {
                // tenta o próximo formato
            }
        }
        throw new IllegalArgumentException("data inválida (use dd/mm/aaaa ou \"hoje\")");
    }

    private static Timestamp dataHora(String s) {
        if (s.equalsIgnoreCase("agora")) {
            return new Timestamp(System.currentTimeMillis());
        }
        for (String f : new String[] {"dd/MM/yyyy HH:mm", "dd/MM/yyyy HH:mm:ss",
                                      "yyyy-MM-dd HH:mm", "yyyy-MM-dd HH:mm:ss"}) {
            SimpleDateFormat fmt = new SimpleDateFormat(f);
            fmt.setLenient(false);
            try {
                return new Timestamp(fmt.parse(s).getTime());
            } catch (ParseException e) {
                // tenta o próximo formato
            }
        }
        throw new IllegalArgumentException("data e hora inválidas (use dd/mm/aaaa hh:mm ou \"agora\")");
    }
}
