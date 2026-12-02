package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Bolsa implements Tabela {

    @Override
    public String nome() {
        return "bolsa";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO bolsa (
                    numero_doacao, sequencial, componente, volume_ml,
                    data_producao, data_validade, situacao, motivo_descarte,
                    cod_unidade)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("número da doação"));
            st.setInt(2, Console.inteiro("sequencial"));
            st.setString(3, Console.codigo("componente (HEMACIAS, PLAQUETAS ou PLASMA)"));
            st.setInt(4, Console.inteiro("volume (ml)"));
            st.setDate(5, Console.data("data de produção"));
            st.setDate(6, Console.data("data de validade"));
            st.setString(7, Console.codigo("situação (QUARENTENA, LIBERADA, DESCARTADA, ENVIADA ou VENCIDA)"));
            st.setString(8, Console.texto("motivo do descarte (Enter se não foi descartada)"));
            st.setInt(9, Console.inteiro("código da unidade"));
            System.out.println(st.executeUpdate() + " tupla inserida em bolsa.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM bolsa ORDER BY numero_doacao, sequencial";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM bolsa WHERE numero_doacao = ? AND sequencial = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("numero_doacao"));
            st.setInt(2, Console.inteiro("sequencial"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de bolsa.");
        }
    }
}
