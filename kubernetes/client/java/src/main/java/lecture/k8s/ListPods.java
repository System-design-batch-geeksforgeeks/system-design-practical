package lecture.k8s;

public final class ListPods {
  public static void main(String[] args) throws Exception {
    run("kubectl", "get", "nodes", "-o", "wide");
    run("kubectl", "-n", "lecture", "get", "deploy,rs,pods,svc", "-o", "wide");
    System.out.println("Host kubeconfig. Production Java would use client-java / fabric8 against the API server.");
  }

  static void run(String... cmd) throws Exception {
    System.out.println("+ " + String.join(" ", cmd));
    Process p = new ProcessBuilder(cmd).inheritIO().start();
    int code = p.waitFor();
    if (code != 0) {
      throw new IllegalStateException("exit " + code);
    }
  }
}
