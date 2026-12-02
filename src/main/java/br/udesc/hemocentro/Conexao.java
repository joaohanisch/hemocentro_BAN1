package br.udesc.hemocentro;

import java.io.FileReader;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/** Abre a conexão JDBC com os dados do arquivo db.properties. */
public class Conexao {

    public static Connection abrir() throws SQLException, IOException {
        Properties p = new Properties();
        try (FileReader arquivo = new FileReader("db.properties")) {
            p.load(arquivo);
        }
        return DriverManager.getConnection(
                p.getProperty("db.url"), p.getProperty("db.user"), p.getProperty("db.password"));
    }
}
