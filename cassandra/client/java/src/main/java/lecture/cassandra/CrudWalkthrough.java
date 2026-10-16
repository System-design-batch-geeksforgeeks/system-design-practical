package lecture.cassandra;

import com.datastax.oss.driver.api.core.CqlSession;
import com.datastax.oss.driver.api.core.DefaultConsistencyLevel;
import com.datastax.oss.driver.api.core.cql.ResultSet;
import com.datastax.oss.driver.api.core.cql.Row;
import com.datastax.oss.driver.api.core.cql.SimpleStatement;
import java.net.InetSocketAddress;

public final class CrudWalkthrough {
  public static void main(String[] args) {
    try (CqlSession session =
        CqlSession.builder()
            .addContactPoint(new InetSocketAddress("cassandra-1", 9042))
            .addContactPoint(new InetSocketAddress("cassandra-2", 9042))
            .addContactPoint(new InetSocketAddress("cassandra-3", 9042))
            .withLocalDatacenter("dc1")
            .build()) {
      session.execute(
          SimpleStatement.builder(
                  "INSERT INTO lecture.users (username, email, full_name, city) VALUES (?, ?, ?, ?)")
              .addPositionalValues("dev-java", "java@lecture.local", "Dev Java", "austin")
              .setConsistencyLevel(DefaultConsistencyLevel.QUORUM)
              .build());
      ResultSet rs =
          session.execute(
              SimpleStatement.builder("SELECT username, city FROM lecture.users WHERE username = ?")
                  .addPositionalValues("dev-java")
                  .setConsistencyLevel(DefaultConsistencyLevel.QUORUM)
                  .build());
      Row row = rs.one();
      System.out.println("row username=" + row.getString("username") + " city=" + row.getString("city"));
      System.out.println("coordinator=" + rs.getExecutionInfo().getCoordinator());
      System.out.println("tried=" + rs.getExecutionInfo().getErrors());
      System.out.println("QUORUM insert/select. Coordinator is an application-visible routing fact.");
    }
  }
}
