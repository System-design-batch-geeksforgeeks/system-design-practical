package lecture.clickhouse;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

public final class SqlWalkthrough {
  public static void main(String[] args) throws Exception {
    try (Connection c = DriverManager.getConnection("jdbc:clickhouse://ch-01:8123/lecture");
        Statement s = c.createStatement();
        ResultSet rs =
            s.executeQuery(
                "SELECT city, count() AS n, round(avg(metric), 2) AS avg_m "
                    + "FROM events GROUP BY city ORDER BY n DESC")) {
      while (rs.next()) {
        System.out.println(
            "city=" + rs.getString("city") + " n=" + rs.getLong("n") + " avg=" + rs.getDouble("avg_m"));
      }
    }
    System.out.println("JDBC over HTTP. Prefer block inserts in real services (see Python batch demo).");
  }
}
