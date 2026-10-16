package lecture.cassandra;

import com.datastax.oss.driver.api.core.CqlSession;
import com.datastax.oss.driver.api.core.DefaultConsistencyLevel;
import com.datastax.oss.driver.api.core.cql.ResultSet;
import com.datastax.oss.driver.api.core.cql.Row;
import com.datastax.oss.driver.api.core.cql.SimpleStatement;
import java.net.InetSocketAddress;

public final class TokenWalkthrough {
  public static void main(String[] args) {
    try (CqlSession session =
        CqlSession.builder()
            .addContactPoint(new InetSocketAddress("cassandra-1", 9042))
            .addContactPoint(new InetSocketAddress("cassandra-2", 9042))
            .addContactPoint(new InetSocketAddress("cassandra-3", 9042))
            .withLocalDatacenter("dc1")
            .build()) {
      for (String user : new String[] {"alice", "bob", "carol"}) {
        ResultSet rs =
            session.execute(
                SimpleStatement.builder(
                        "SELECT token(username) AS t, username, city FROM lecture.users WHERE username = ?")
                    .addPositionalValues(user)
                    .setConsistencyLevel(DefaultConsistencyLevel.QUORUM)
                    .build());
        Row row = rs.one();
        if (row == null) {
          System.out.println(user + " missing — load-schema");
          continue;
        }
        System.out.println(
            "user="
                + row.getString("username")
                + " token="
                + row.getLong("t")
                + " city="
                + row.getString("city")
                + " coordinator="
                + rs.getExecutionInfo().getCoordinator());
      }
      System.out.println("token() is Murmur3 of the partition key. Match with nodetool getendpoints.");
    }
  }
}
