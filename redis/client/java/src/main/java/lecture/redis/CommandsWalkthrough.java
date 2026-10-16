package lecture.redis;

import java.util.Map;
import redis.clients.jedis.Jedis;
import redis.clients.jedis.params.SetParams;

public final class CommandsWalkthrough {
  public static void main(String[] args) {
    try (Jedis j = new Jedis("redis-1", 6379)) {
      System.out.println("PING " + j.ping());
      System.out.println("SET " + j.set("dev:java", "1", SetParams.setParams().ex(60)));
      System.out.println("INCR " + j.incr("dev:java"));
      System.out.println("GET " + j.get("dev:java") + " TTL " + j.ttl("dev:java"));
      System.out.println("HSET " + j.hset("dev:user", Map.of("name", "Ada", "role", "java")));
      System.out.println("HGETALL " + j.hgetAll("dev:user"));
      System.out.println("Jedis maps Redis bulk replies onto Java types. Replica GET uses redis-2:6379 inside Docker.");
    }
  }
}
