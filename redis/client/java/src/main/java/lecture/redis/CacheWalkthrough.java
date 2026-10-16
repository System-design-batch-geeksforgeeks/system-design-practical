package lecture.redis;

import redis.clients.jedis.Jedis;
import redis.clients.jedis.params.SetParams;

public final class CacheWalkthrough {
  public static void main(String[] args) {
    try (Jedis j = new Jedis("redis-1", 6379)) {
      String key = "user:java-cache";
      String hit = j.get(key);
      if (hit == null) {
        System.out.println("MISS — pretending to load origin DB");
        j.set(key, "Ada from origin", SetParams.setParams().ex(30));
        hit = j.get(key);
      }
      System.out.println("value=" + hit + " ttl=" + j.ttl(key));
      System.out.println("Cache-aside: Redis is not the source of truth. TTL is the contract.");
    }
  }
}
