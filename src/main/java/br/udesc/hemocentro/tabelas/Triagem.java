package br.udesc.hemocentro.tabelas;

import br.udesc.hemocentro.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Triagem implements Tabela {

    @Override
    public String nome() {
        return "triagem";
    }

    @Override
    public void inserir(Connection con) throws SQLException {
        String sql = """
                INSERT INTO triagem (
                    cpf_doador, cpf_profissional, cod_unidade, data_hora, peso,
                    pressao_sistolica, pressao_diastolica, hemoglobina,
                    temperatura, resultado, motivo_inaptidao, tipo_inaptidao)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, Console.texto("CPF do doador"));
            st.setString(2, Console.texto("CPF do profissional"));
            st.setInt(3, Console.inteiro("código da unidade"));
            st.setTimestamp(4, Console.dataHora("data e hora"));
            st.setBigDecimal(5, Console.decimal("peso (kg)"));
            st.setInt(6, Console.inteiro("pressão sistólica"));
            st.setInt(7, Console.inteiro("pressão diastólica"));
            st.setBigDecimal(8, Console.decimal("hemoglobina (g/dL)"));
            st.setBigDecimal(9, Console.decimal("temperatura (°C)"));
            st.setString(10, Console.codigo("resultado (APTO ou INAPTO)"));
            st.setString(11, Console.texto("motivo da inaptidão (Enter se APTO)"));
            st.setString(12, Console.codigo("tipo da inaptidão (TEMPORARIA, DEFINITIVA ou Enter se APTO)"));
            System.out.println(st.executeUpdate() + " tupla inserida em triagem.");
        }
    }

    @Override
    public void listar(Connection con) throws SQLException {
        String sql = "SELECT * FROM triagem ORDER BY id";
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            Console.imprimir(rs);
        }
    }

    @Override
    public void remover(Connection con) throws SQLException {
        String sql = "DELETE FROM triagem WHERE id = ?";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, Console.inteiro("id"));
            System.out.println(st.executeUpdate() + " tupla(s) removida(s) de triagem.");
        }
    }
}
