package br.udesc.hemocentro.banco;

import br.udesc.hemocentro.console.Saida;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Consultas do sistema. Q1 (junção) e Q2 (subconsulta + agregação) são as
 * exigidas pelo enunciado; Q3 a Q6 respondem às outras perguntas do
 * sumário executivo. O mesmo SQL está em sql/consultas.sql.
 */
public final class Consultas {

    /** Data de referência dos dados de teste (seed.sql). */
    public static final Date DATA_REFERENCIA = Date.valueOf("2026-11-23");

    public static final String Q1_JUNCAO =
            "SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade,\n"
          + "       u.nome AS unidade, u.cidade\n"
          + "FROM bolsa b\n"
          + "JOIN unidade u ON u.codigo = b.cod_unidade\n"
          + "WHERE b.situacao = 'LIBERADA'\n"
          + "ORDER BY b.data_validade";

    public static final String Q2_SUBCONSULTA_AGREGACAO =
            "SELECT estoque.grupo_abo, estoque.fator_rh, estoque.qtd AS bolsas_liberadas\n"
          + "FROM (\n"
          + "    SELECT g.grupo_abo, g.fator_rh, COUNT(b.sequencial) AS qtd\n"
          + "    FROM (VALUES ('A','+'), ('A','-'), ('B','+'), ('B','-'),\n"
          + "                 ('AB','+'), ('AB','-'), ('O','+'), ('O','-')) AS g (grupo_abo, fator_rh)\n"
          + "    LEFT JOIN (doador d\n"
          + "               JOIN triagem t  ON t.cpf_doador  = d.cpf\n"
          + "               JOIN doacao  dc ON dc.id_triagem = t.id\n"
          + "               JOIN bolsa   b  ON b.numero_doacao = dc.numero\n"
          + "                              AND b.situacao   = 'LIBERADA'\n"
          + "                              AND b.componente = 'HEMACIAS')\n"
          + "           ON d.grupo_abo = g.grupo_abo AND d.fator_rh = g.fator_rh\n"
          + "    GROUP BY g.grupo_abo, g.fator_rh\n"
          + ") AS estoque\n"
          + "WHERE estoque.qtd < (SELECT COUNT(*) / 8.0\n"
          + "                     FROM bolsa\n"
          + "                     WHERE situacao = 'LIBERADA' AND componente = 'HEMACIAS')\n"
          + "ORDER BY estoque.qtd, estoque.grupo_abo, estoque.fator_rh";

    public static final String Q3_ESTOQUE =
            "SELECT u.nome AS unidade, b.componente, d.grupo_abo || d.fator_rh AS tipo, COUNT(*) AS bolsas\n"
          + "FROM bolsa b\n"
          + "JOIN unidade u  ON u.codigo = b.cod_unidade\n"
          + "JOIN doacao dc  ON dc.numero = b.numero_doacao\n"
          + "JOIN triagem t  ON t.id = dc.id_triagem\n"
          + "JOIN doador d   ON d.cpf = t.cpf_doador\n"
          + "WHERE b.situacao = 'LIBERADA'\n"
          + "GROUP BY u.nome, b.componente, d.grupo_abo, d.fator_rh\n"
          + "ORDER BY u.nome, b.componente, tipo";

    public static final String Q4_VENCENDO =
            "SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade, u.nome AS unidade\n"
          + "FROM bolsa b\n"
          + "JOIN unidade u ON u.codigo = b.cod_unidade\n"
          + "WHERE b.situacao = 'LIBERADA'\n"
          + "  AND b.data_validade BETWEEN ? AND ?::date + 3\n"
          + "ORDER BY b.data_validade";

    public static final String Q5_APTOS =
            "SELECT p.nome, d.grupo_abo || d.fator_rh AS tipo, MAX(dc.data_hora)::date AS ultima_doacao\n"
          + "FROM doador d\n"
          + "JOIN pessoa p ON p.cpf = d.cpf\n"
          + "LEFT JOIN triagem t  ON t.cpf_doador = d.cpf\n"
          + "LEFT JOIN doacao  dc ON dc.id_triagem = t.id\n"
          + "WHERE NOT d.bloqueado\n"
          + "  AND EXTRACT(YEAR FROM AGE(?, p.data_nascimento)) BETWEEN 16 AND 69\n"
          + "GROUP BY p.nome, d.grupo_abo, d.fator_rh, p.sexo\n"
          + "HAVING MAX(dc.data_hora) IS NULL\n"
          + "    OR MAX(dc.data_hora)::date <= ?::date - CASE p.sexo WHEN 'M' THEN 60 ELSE 90 END\n"
          + "ORDER BY d.grupo_abo, d.fator_rh, p.nome";

    public static final String Q6_SOLICITACOES =
            "SELECT s.numero, h.nome AS hospital, s.urgencia, i.sequencial AS item,\n"
          + "       i.componente, i.grupo_abo || i.fator_rh AS tipo, i.quantidade,\n"
          + "       (SELECT COUNT(*) FROM envio e\n"
          + "        WHERE e.numero_solicitacao = i.numero_solicitacao\n"
          + "          AND e.sequencial_item = i.sequencial) AS enviadas\n"
          + "FROM solicitacao s\n"
          + "JOIN hospital h         ON h.cnpj = s.cnpj_hospital\n"
          + "JOIN item_solicitacao i ON i.numero_solicitacao = s.numero\n"
          + "WHERE s.situacao IN ('ABERTA', 'PARCIAL')\n"
          + "ORDER BY CASE s.urgencia WHEN 'EMERGENCIA' THEN 1 WHEN 'URGENCIA' THEN 2 ELSE 3 END, s.data_hora";

    private final Connection conn;

    public Consultas(Connection conn) {
        this.conn = conn;
    }

    public void q1() throws SQLException {
        titulo("Q1. JUNÇÃO (bolsa ⋈ unidade): bolsas liberadas e onde estão, da que vence primeiro");
        executar(Q1_JUNCAO);
    }

    public void q2() throws SQLException {
        titulo("Q2. SUBCONSULTA + AGREGAÇÃO: tipos sanguíneos com estoque de hemácias liberadas\n"
             + "    abaixo da média por tipo (COUNT/GROUP BY + subconsulta no FROM e no WHERE)");
        executar(Q2_SUBCONSULTA_AGREGACAO);
    }

    public void q3() throws SQLException {
        titulo("Q3. Estoque liberado por unidade, componente e tipo sanguíneo");
        executar(Q3_ESTOQUE);
    }

    public void q4(Date ref) throws SQLException {
        titulo("Q4. Bolsas liberadas que vencem até 3 dias depois de " + ref);
        executar(Q4_VENCENDO, ref, ref);
    }

    public void q5(Date ref) throws SQLException {
        titulo("Q5. Doadores que podem doar em " + ref + " (não bloqueados, 16–69 anos, intervalo cumprido)");
        executar(Q5_APTOS, ref, ref);
    }

    public void q6() throws SQLException {
        titulo("Q6. Solicitações abertas ou parciais: pedido × enviado por item (subconsulta correlacionada)");
        executar(Q6_SOLICITACOES);
    }

    private static void titulo(String t) {
        System.out.println();
        System.out.println(t);
    }

    private void executar(String sql, Object... params) throws SQLException {
        System.out.println();
        for (String l : sql.split("\n")) {
            System.out.println("  SQL> " + l);
        }
        System.out.println();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                Saida.imprimir(rs);
            }
        }
    }
}
