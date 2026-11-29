package lecture.postgres;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public final class SqlWalkthrough {
  public static void main(String[] args) throws Exception {
    String host = System.getenv().getOrDefault("POSTGRES_HOST", "pg-primary");
    String url = "jdbc:postgresql://" + host + ":5432/lecture";
    try (Connection c = DriverManager.getConnection(url, "lecture", "lecture")) {
      try (Statement s = c.createStatement();
          ResultSet ping = s.executeQuery("SELECT 1")) {
        ping.next();
        System.out.println("ping " + ping.getInt(1) + " via " + host);
      }
      c.createStatement()
          .execute(
              "CREATE TABLE IF NOT EXISTS app_ping (id BIGSERIAL PRIMARY KEY, note TEXT, at TIMESTAMPTZ DEFAULT now())");
      try (PreparedStatement ins =
          c.prepareStatement(
              "INSERT INTO app_ping (note) VALUES (?) RETURNING id, at")) {
        ins.setString(1, "jdbc-walkthrough");
        try (ResultSet rs = ins.executeQuery()) {
          rs.next();
          System.out.println("INSERT RETURNING id=" + rs.getLong("id") + " at=" + rs.getTimestamp("at"));
        }
      }
      try (ResultSet rs =
          c.createStatement().executeQuery("SELECT id, note FROM app_ping ORDER BY id DESC LIMIT 3")) {
        while (rs.next()) {
          System.out.println("  id=" + rs.getLong("id") + " note=" + rs.getString("note"));
        }
      }
    }
    System.out.println("JDBC. Same SQL on streaming primary or Citus coordinator. Shards are not a client API.");
  }
}
