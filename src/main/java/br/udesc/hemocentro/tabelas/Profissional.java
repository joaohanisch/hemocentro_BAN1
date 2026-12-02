package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Profissional implements Tabela {

    @Override
    public String nome() {
        return "profissional";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO profissional (
                    cpf, registro_conselho, funcao, cod_unidade)
                VALUES (?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("CPF da pessoa"));
            st.setString(2, Console.texto("registro no conselho"));
            st.setString(3, Console.codigo("função (ENFERMEIRO, MEDICO, TEC_LAB ou BIOMEDICO)"));
            st.setInt(4, Console.inteiro("código da unidade"));
            System.out.println(st.executeUpdate() + " tupla inserida em profissional.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM profissional ORDER BY cpf";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM profissional WHERE cpf = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("cpf"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de profissional.");
        }
    }
}
