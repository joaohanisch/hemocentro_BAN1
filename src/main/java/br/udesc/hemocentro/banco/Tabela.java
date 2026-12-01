package br.udesc.hemocentro.banco;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Descrição de uma tabela lida do catálogo do banco pela API JDBC
 * ({@link DatabaseMetaData}): colunas, tipos, chave primária, chaves
 * estrangeiras e os valores permitidos pelos CHECK ... IN (...).
 *
 * Não é um ORM: nenhuma classe representa uma tabela. A descrição só serve
 * para montar os comandos SQL (INSERT, DELETE, SELECT) com PreparedStatement.
 */
public final class Tabela {

    /** Uma coluna da tabela. */
    public static final class Coluna {
        public final String nome;
        public final int tipoSql;          // java.sql.Types
        public final String nomeTipo;      // int4, varchar, bpchar, numeric, ...
        public final int tamanho;
        public final boolean anulavel;
        public final String padrao;        // DEFAULT da coluna (null se não tiver)
        public String fkTabela;            // tabela referenciada (null se não for FK)
        public String fkColuna;
        public List<String> valores = new ArrayList<>(); // CHECK coluna IN (...)

        Coluna(String nome, int tipoSql, String nomeTipo, int tamanho, boolean anulavel, String padrao) {
            this.nome = nome;
            this.tipoSql = tipoSql;
            this.nomeTipo = nomeTipo;
            this.tamanho = tamanho;
            this.anulavel = anulavel;
            this.padrao = padrao;
        }

        /** Coluna SERIAL: o banco gera o valor. */
        public boolean autoIncremento() {
            return padrao != null && padrao.startsWith("nextval(");
        }

        public boolean obrigatoria() {
            return !anulavel && padrao == null;
        }

        public String descricaoTipo() {
            switch (nomeTipo) {
                case "int4": case "int2": case "int8": case "serial": return "inteiro";
                case "numeric": return "decimal";
                case "date": return "data dd/mm/aaaa";
                case "timestamp": return "data e hora dd/mm/aaaa hh:mm";
                case "bool": return "s/n";
                case "bpchar": return tamanho + " caractere(s)";
                default: return "texto até " + tamanho;
            }
        }
    }

    /** Tabela que referencia esta com ON DELETE CASCADE ou que bloqueia a remoção. */
    public static final class Dependente {
        public final String tabela;
        public final boolean cascata;

        Dependente(String tabela, boolean cascata) {
            this.tabela = tabela;
            this.cascata = cascata;
        }
    }

    public final String nome;
    public final List<Coluna> colunas = new ArrayList<>();
    public final List<Coluna> chavePrimaria = new ArrayList<>();
    public final List<Dependente> dependentes = new ArrayList<>();

    private Tabela(String nome) {
        this.nome = nome;
    }

    public Coluna coluna(String nome) {
        for (Coluna c : colunas) {
            if (c.nome.equals(nome)) {
                return c;
            }
        }
        return null;
    }

    private static final Pattern LITERAL = Pattern.compile("'([^']*)'::");

    public static Tabela carregar(Connection conn, String nome) throws SQLException {
        Tabela t = new Tabela(nome);
        DatabaseMetaData md = conn.getMetaData();

        try (ResultSet rs = md.getColumns(null, "public", nome, null)) {
            while (rs.next()) {
                t.colunas.add(new Coluna(
                        rs.getString("COLUMN_NAME"),
                        rs.getInt("DATA_TYPE"),
                        rs.getString("TYPE_NAME"),
                        rs.getInt("COLUMN_SIZE"),
                        rs.getInt("NULLABLE") == DatabaseMetaData.columnNullable,
                        rs.getString("COLUMN_DEF")));
            }
        }
        if (t.colunas.isEmpty()) {
            throw new SQLException("Tabela " + nome + " não existe. Rode a opção de recriar o banco.");
        }

        // Chave primária, na ordem das colunas da chave
        Map<Short, String> pk = new java.util.TreeMap<>();
        try (ResultSet rs = md.getPrimaryKeys(null, "public", nome)) {
            while (rs.next()) {
                pk.put(rs.getShort("KEY_SEQ"), rs.getString("COLUMN_NAME"));
            }
        }
        for (String c : pk.values()) {
            t.chavePrimaria.add(t.coluna(c));
        }

        // Chaves estrangeiras desta tabela
        try (ResultSet rs = md.getImportedKeys(null, "public", nome)) {
            while (rs.next()) {
                Coluna c = t.coluna(rs.getString("FKCOLUMN_NAME"));
                c.fkTabela = rs.getString("PKTABLE_NAME");
                c.fkColuna = rs.getString("PKCOLUMN_NAME");
            }
        }

        // Tabelas que referenciam esta (para avisar na remoção)
        Map<String, Boolean> deps = new LinkedHashMap<>();
        try (ResultSet rs = md.getExportedKeys(null, "public", nome)) {
            while (rs.next()) {
                boolean cascata = rs.getShort("DELETE_RULE") == DatabaseMetaData.importedKeyCascade;
                deps.put(rs.getString("FKTABLE_NAME"), cascata);
            }
        }
        for (Map.Entry<String, Boolean> e : deps.entrySet()) {
            t.dependentes.add(new Dependente(e.getKey(), e.getValue()));
        }

        // Valores permitidos: CHECK (coluna IN ('A', 'B', ...)), lido do catálogo do PostgreSQL
        String sql = "SELECT a.attname, pg_get_constraintdef(c.oid) "
                + "FROM pg_constraint c "
                + "JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1] "
                + "WHERE c.conrelid = ?::regclass AND c.contype = 'c' AND array_length(c.conkey, 1) = 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nome);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String def = rs.getString(2);
                    if (!def.contains("ANY")) {
                        continue;
                    }
                    Coluna c = t.coluna(rs.getString(1));
                    Matcher m = LITERAL.matcher(def);
                    while (m.find()) {
                        c.valores.add(m.group(1));
                    }
                }
            }
        }
        return t;
    }
}
