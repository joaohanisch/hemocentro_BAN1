package br.udesc.hemocentro.banco;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Abre a conexão JDBC com o PostgreSQL.
 *
 * Lê {@code db.properties} (se existir) e cai nos valores de
 * {@code db.properties.example} quando ele não existe. Cada valor também
 * pode ser trocado na linha de comando: {@code -Ddb.user=fulano}.
 */
public final class Conexao {

    private Conexao() {
    }

    public static Connection abrir() throws SQLException {
        Properties p = new Properties();
        p.setProperty("db.url", "jdbc:postgresql://localhost:5432/hemocentro");
        p.setProperty("db.user", "postgres");
        p.setProperty("db.password", "postgres");
        carregar(p, "db.properties.example");
        carregar(p, "db.properties");

        String url = System.getProperty("db.url", p.getProperty("db.url"));
        String user = System.getProperty("db.user", p.getProperty("db.user"));
        String senha = System.getProperty("db.password", p.getProperty("db.password"));

        Connection conn = DriverManager.getConnection(url, user, senha);
        conn.setAutoCommit(true);
        return conn;
    }

    private static void carregar(Properties p, String arquivo) {
        try (InputStream in = new FileInputStream(arquivo)) {
            p.load(in);
        } catch (IOException e) {
            // arquivo opcional
        }
    }
}
