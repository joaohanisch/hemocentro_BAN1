package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Pessoa implements Tabela {

    @Override
    public String nome() {
        return "pessoa";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO pessoa (
                    cpf, nome, data_nascimento, sexo)
                VALUES (?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("CPF (11 dígitos)"));
            st.setString(2, Console.texto("nome"));
            st.setDate(3, Console.data("data de nascimento"));
            st.setString(4, Console.codigo("sexo (M ou F)"));
            System.out.println(st.executeUpdate() + " tupla inserida em pessoa.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM pessoa ORDER BY cpf";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM pessoa WHERE cpf = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("cpf"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de pessoa.");
        }
    }
}
