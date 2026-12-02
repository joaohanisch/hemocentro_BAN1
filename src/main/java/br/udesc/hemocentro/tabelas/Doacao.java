package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Doacao implements Tabela {

    @Override
    public String nome() {
        return "doacao";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO doacao (
                    id_triagem, cpf_profissional, data_hora, volume_ml,
                    tipo_coleta)
                VALUES (?, ?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("id da triagem"));
            st.setString(2, Console.texto("CPF do profissional"));
            st.setTimestamp(3, Console.dataHora("data e hora"));
            st.setInt(4, Console.inteiro("volume (ml)"));
            st.setString(5, Console.codigo("tipo de coleta (SANGUE_TOTAL ou AFERESE)"));
            System.out.println(st.executeUpdate() + " tupla inserida em doacao.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM doacao ORDER BY numero";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM doacao WHERE numero = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("numero"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de doacao.");
        }
    }
}
