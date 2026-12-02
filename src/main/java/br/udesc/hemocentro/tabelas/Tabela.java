package br.udesc.hemocentro.tabelas;

import java.sql.Connection;
import java.sql.SQLException;

/** O que o app faz com cada tabela. Cada classe deste pacote tem o SQL da sua tabela. */
public interface Tabela {

    String nome();

    void inserir(Connection con) throws SQLException;

    void listar(Connection con) throws SQLException;

    void remover(Connection con) throws SQLException;
}
