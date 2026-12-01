package br.udesc.hemocentro.banco;

import br.udesc.hemocentro.console.Entrada;
import br.udesc.hemocentro.console.Saida;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Inserir, remover e listar tuplas de qualquer tabela, com SQL escrito à
 * mão e PreparedStatement (JDBC puro). Os nomes das colunas vêm do catálogo
 * ({@link Tabela}); os valores sempre vão como parâmetros (?), nunca
 * concatenados no SQL.
 */
public final class Crud {

    private final Connection conn;

    public Crud(Connection conn) {
        this.conn = conn;
    }

    // ------------------------------------------------------------------
    // LISTAR
    // ------------------------------------------------------------------
    public void listar(Tabela t) throws SQLException {
        String sql = "SELECT * FROM " + t.nome + ordenacao(t);
        Saida.sql(sql);
        try (Statement st = conn.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Saida.imprimir(rs);
        }
    }

    private static String ordenacao(Tabela t) {
        if (t.chavePrimaria.isEmpty()) {
            return "";
        }
        List<String> cols = new ArrayList<>();
        for (Tabela.Coluna c : t.chavePrimaria) {
            cols.add(c.nome);
        }
        return " ORDER BY " + String.join(", ", cols);
    }

    // ------------------------------------------------------------------
    // INSERIR
    // ------------------------------------------------------------------
    public void inserir(Tabela t) throws SQLException {
        System.out.println("Nova tupla em " + t.nome.toUpperCase()
                + "  (Enter = valor padrão/vazio; ? = ver a tabela referenciada)");
        List<String> nomes = new ArrayList<>();
        List<Object> valores = new ArrayList<>();
        List<String> geradas = new ArrayList<>();

        for (Tabela.Coluna c : t.colunas) {
            if (c.autoIncremento()) {
                System.out.println("  " + c.nome + ": gerado pelo banco (SERIAL)");
                geradas.add(c.nome);
                continue;
            }
            Object v = perguntar(t, c);
            if (v != null) {
                nomes.add(c.nome);
                valores.add(v);
            }
        }

        String sql = "INSERT INTO " + t.nome + " (" + String.join(", ", nomes) + ") VALUES ("
                + marcadores(nomes.size()) + ")";
        if (!geradas.isEmpty()) {
            sql += " RETURNING " + String.join(", ", geradas);
        }
        Saida.sql(sql + "   " + valores);

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < valores.size(); i++) {
                ps.setObject(i + 1, valores.get(i));
            }
            if (geradas.isEmpty()) {
                ps.executeUpdate();
                System.out.println("  OK: 1 tupla inserida em " + t.nome + ".");
            } else {
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    StringBuilder sb = new StringBuilder();
                    for (String g : geradas) {
                        sb.append(g).append(" = ").append(rs.getObject(g)).append(' ');
                    }
                    System.out.println("  OK: 1 tupla inserida em " + t.nome + " (" + sb.toString().trim() + ").");
                }
            }
        }
    }

    /** Pergunta o valor de uma coluna até receber um valor válido. null = usar padrão/NULL. */
    private Object perguntar(Tabela t, Tabela.Coluna c) throws SQLException {
        StringBuilder rotulo = new StringBuilder("  " + c.nome + " [" + c.descricaoTipo());
        if (!c.valores.isEmpty()) {
            rotulo.append(": ").append(String.join("|", c.valores));
        }
        if (c.fkTabela != null) {
            rotulo.append(", FK → ").append(c.fkTabela).append('.').append(c.fkColuna);
        }
        if (c.obrigatoria()) {
            rotulo.append(", obrigatório");
        } else if (c.padrao != null) {
            rotulo.append(", padrão ").append(c.padrao.replaceAll("::.*", ""));
        }
        rotulo.append("]: ");

        while (true) {
            String s = Entrada.linha(rotulo.toString());
            if (s.equals("?") && c.fkTabela != null) {
                listar(Tabela.carregar(conn, c.fkTabela));
                continue;
            }
            if (s.isEmpty()) {
                if (c.obrigatoria()) {
                    System.out.println("    Campo obrigatório.");
                    continue;
                }
                return null;
            }
            try {
                return Entrada.converter(c, s);
            } catch (IllegalArgumentException e) {
                System.out.println("    Inválido: " + e.getMessage());
            }
        }
    }

    // ------------------------------------------------------------------
    // REMOVER (pela chave primária)
    // ------------------------------------------------------------------
    public void remover(Tabela t) throws SQLException {
        System.out.println("Remover tupla de " + t.nome.toUpperCase()
                + ": informe a chave primária (? = listar a tabela)");
        List<Object> chave = new ArrayList<>();
        List<String> condicoes = new ArrayList<>();
        for (Tabela.Coluna c : t.chavePrimaria) {
            while (true) {
                String s = Entrada.linha("  " + c.nome + " [" + c.descricaoTipo() + "]: ");
                if (s.equals("?")) {
                    listar(t);
                    continue;
                }
                try {
                    chave.add(Entrada.converter(c, s));
                    break;
                } catch (IllegalArgumentException e) {
                    System.out.println("    Inválido: " + e.getMessage());
                }
            }
            condicoes.add(c.nome + " = ?");
        }
        String where = " WHERE " + String.join(" AND ", condicoes);

        // Mostra a tupla antes de remover
        String select = "SELECT * FROM " + t.nome + where;
        try (PreparedStatement ps = conn.prepareStatement(select)) {
            preencher(ps, chave);
            try (ResultSet rs = ps.executeQuery()) {
                if (Saida.imprimir(rs) == 0) {
                    System.out.println("  Nenhuma tupla com essa chave.");
                    return;
                }
            }
        }
        for (Tabela.Dependente d : t.dependentes) {
            System.out.println(d.cascata
                    ? "  Atenção: as tuplas de " + d.tabela + " que dependem desta também serão removidas (ON DELETE CASCADE)."
                    : "  Se houver tuplas em " + d.tabela + " referenciando esta, o banco recusa a remoção.");
        }
        if (!Entrada.confirma("  Confirmar a remoção?")) {
            System.out.println("  Cancelado.");
            return;
        }

        String sql = "DELETE FROM " + t.nome + where;
        Saida.sql(sql + "   " + chave);
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            preencher(ps, chave);
            int n = ps.executeUpdate();
            System.out.println("  OK: " + n + " tupla removida de " + t.nome + ".");
        }
    }

    // ------------------------------------------------------------------
    public int contar(String tabela) throws SQLException {
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM " + tabela)) {
            rs.next();
            return rs.getInt(1);
        }
    }

    private static void preencher(PreparedStatement ps, List<Object> valores) throws SQLException {
        for (int i = 0; i < valores.size(); i++) {
            ps.setObject(i + 1, valores.get(i));
        }
    }

    private static String marcadores(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append(i == 0 ? "?" : ", ?");
        }
        return sb.toString();
    }
}
