package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Unidade implements Tabela {

    @Override
    public String nome() {
        return "unidade";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO unidade (
                    nome, tipo, rua, numero, cidade, uf, telefone,
                    capacidade_diaria)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("nome"));
            st.setString(2, Console.codigo("tipo (COORDENADOR, REGIONAL ou POSTO)"));
            st.setString(3, Console.texto("rua"));
            st.setString(4, Console.texto("número"));
            st.setString(5, Console.texto("cidade"));
            st.setString(6, Console.codigo("UF"));
            st.setString(7, Console.texto("telefone (opcional)"));
            st.setInt(8, Console.inteiro("capacidade diária"));
            System.out.println(st.executeUpdate() + " tupla inserida em unidade.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM unidade ORDER BY codigo";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM unidade WHERE codigo = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("codigo"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de unidade.");
        }
    }
}
