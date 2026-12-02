package br.udesc.hemocentro;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/** As duas consultas pedidas no enunciado. */
public class Consultas {

    /** Junção: bolsas liberadas e a unidade onde estão, da que vence primeiro. */
    private static final String JUNCAO = """
            SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade,
                   u.nome AS unidade, u.cidade
            FROM bolsa b
            JOIN unidade u ON u.codigo = b.cod_unidade
            WHERE b.situacao = 'LIBERADA'
            ORDER BY b.data_validade
            """;

    /** Subconsulta e agregação: unidades com estoque liberado abaixo da média das unidades com estoque. */
    private static final String SUBCONSULTA = """
            SELECT u.nome AS unidade, COUNT(*) AS bolsas_liberadas
            FROM unidade u
            JOIN bolsa b ON b.cod_unidade = u.codigo
            WHERE b.situacao = 'LIBERADA'
            GROUP BY u.codigo, u.nome
            HAVING COUNT(*) < (SELECT AVG(qtd)
                               FROM (SELECT COUNT(*) AS qtd
                                     FROM bolsa
                                     WHERE situacao = 'LIBERADA'
                                     GROUP BY cod_unidade) AS por_unidade)
            ORDER BY bolsas_liberadas
            """;

    public static void juncao(Connection con) throws SQLException {
        executar(con, JUNCAO);
    }

    public static void subconsulta(Connection con) throws SQLException {
        executar(con, SUBCONSULTA);
    }

    private static void executar(Connection con, String sql) throws SQLException {
        System.out.println(sql);
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }
}
