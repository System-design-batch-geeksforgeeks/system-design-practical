package lecture.nginx;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.LinkedHashMap;
import java.util.Map;

public final class HitWalkthrough {
  public static void main(String[] args) throws Exception {
    String base = System.getenv().getOrDefault("NGINX_URL", "http://nginx");
    HttpClient http = HttpClient.newHttpClient();
    Map<String, Integer> counts = new LinkedHashMap<>();
    for (int i = 0; i < 15; i++) {
      HttpResponse<String> res =
          http.send(
              HttpRequest.newBuilder(URI.create(base + "/")).GET().build(),
              HttpResponse.BodyHandlers.ofString());
      String server = field(res.body(), "server");
      counts.merge(server, 1, Integer::sum);
      System.out.println(String.format("%02d  %s  body=%s", i, server, res.body().trim()));
    }
    System.out.println("counts " + counts);
    System.out.println("HttpClient → Nginx → one of three JSON backends. No Nginx SDK.");
  }

  static String field(String json, String key) {
    String needle = "\"" + key + "\":\"";
    int a = json.indexOf(needle);
    if (a < 0) {
      needle = "\"" + key + "\": \"";
      a = json.indexOf(needle);
    }
    if (a < 0) {
      return "?";
    }
    int s = a + needle.length();
    int e = json.indexOf('"', s);
    return e < 0 ? "?" : json.substring(s, e);
  }
}
