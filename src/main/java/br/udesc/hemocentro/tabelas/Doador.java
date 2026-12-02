package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Doador implements Tabela {

    @Override
    public String nome() {
        return "doador";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO doador (
                    cpf, grupo_abo, fator_rh, bloqueado, motivo_bloqueio)
                VALUES (?, ?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("CPF da pessoa"));
            st.setString(2, Console.codigo("grupo (A, B, AB ou O)"));
            st.setString(3, Console.texto("fator Rh (+ ou -)"));
            String motivo = Console.texto("motivo do bloqueio (Enter se não está bloqueado)");
            st.setBoolean(4, motivo != null);
            st.setString(5, motivo);
            System.out.println(st.executeUpdate() + " tupla inserida em doador.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM doador ORDER BY cpf";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM doador WHERE cpf = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("cpf"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de doador.");
        }
    }
}
