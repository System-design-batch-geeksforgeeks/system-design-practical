package lecture.jenkins;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.Base64;

public final class ApiWalkthrough {
  public static void main(String[] args) throws Exception {
    String base = System.getenv().getOrDefault("JENKINS_URL", "http://jenkins:8080");
    String basic = "Basic " + Base64.getEncoder().encodeToString("admin:lecture".getBytes());
    HttpClient http = HttpClient.newHttpClient();
    HttpResponse<String> crumb =
        http.send(
            HttpRequest.newBuilder(URI.create(base + "/crumbIssuer/api/json"))
                .header("Authorization", basic)
                .build(),
            HttpResponse.BodyHandlers.ofString());
    System.out.println("crumb " + crumb.body());
    String crumbValue = crumb.body().replaceAll(".*\"crumb\":\"([^\"]+)\".*", "$1");
    HttpResponse<String> post =
        http.send(
            HttpRequest.newBuilder(
                    URI.create(base + "/job/lecture-pipeline/buildWithParameters?FAIL_FLAKY=false"))
                .header("Authorization", basic)
                .header("Jenkins-Crumb", crumbValue)
                .POST(HttpRequest.BodyPublishers.noBody())
                .build(),
            HttpResponse.BodyHandlers.ofString());
    System.out.println("queue status=" + post.statusCode());
    HttpResponse<String> last =
        http.send(
            HttpRequest.newBuilder(
                    URI.create(
                        base + "/job/lecture-pipeline/lastBuild/api/json?tree=number,result,building,url"))
                .header("Authorization", basic)
                .build(),
            HttpResponse.BodyHandlers.ofString());
    System.out.println(last.body());
    System.out.println("REST starts builds. The Jenkinsfile defines what a build is.");
  }
}
