package lecture.kafka;

import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.Set;
import org.apache.kafka.clients.admin.AdminClient;
import org.apache.kafka.clients.admin.AdminClientConfig;
import org.apache.kafka.clients.admin.NewTopic;
import org.apache.kafka.clients.admin.TopicDescription;

public final class AdminWalkthrough {
  public static void main(String[] args) throws Exception {
    Properties p = new Properties();
    p.put(AdminClientConfig.BOOTSTRAP_SERVERS_CONFIG, Common.BOOTSTRAP);
    p.put(AdminClientConfig.CLIENT_ID_CONFIG, "lecture-admin-java");
    try (AdminClient admin = AdminClient.create(p)) {
      System.out.println("cluster id: " + admin.describeCluster().clusterId().get());
      System.out.println("nodes: " + admin.describeCluster().nodes().get());
      try {
        admin.createTopics(List.of(new NewTopic(Common.DEV, 3, (short) 3))).all().get();
        System.out.println("created " + Common.DEV + " partitions=3 rf=3");
      } catch (Exception exc) {
        System.out.println("createTopics (ok if exists): " + exc.getMessage());
      }
      Set<String> names = admin.listTopics().names().get();
      System.out.println("topics: " + names);
      Map<String, TopicDescription> d = admin.describeTopics(List.of(Common.DEV, Common.EVENTS)).allTopicNames().get();
      d.forEach(
          (name, td) -> {
            System.out.println("== " + name);
            td.partitions()
                .forEach(
                    pr ->
                        System.out.println(
                            "  p="
                                + pr.partition()
                                + " leader="
                                + pr.leader()
                                + " replicas="
                                + pr.replicas()
                                + " isr="
                                + pr.isr()));
          });
    }
    System.out.println("Admin changes metadata. It does not append to the log.");
  }
}
