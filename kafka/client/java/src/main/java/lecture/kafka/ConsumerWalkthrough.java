package lecture.kafka;

import java.time.Duration;
import java.util.List;
import java.util.Properties;
import org.apache.kafka.clients.consumer.ConsumerConfig;
import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.apache.kafka.clients.consumer.ConsumerRecords;
import org.apache.kafka.clients.consumer.KafkaConsumer;
import org.apache.kafka.common.serialization.StringDeserializer;

public final class ConsumerWalkthrough {
  public static void main(String[] args) {
    Properties p = new Properties();
    p.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, Common.BOOTSTRAP);
    p.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class.getName());
    p.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class.getName());
    p.put(ConsumerConfig.GROUP_ID_CONFIG, "lecture-dev-java");
    p.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
    p.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, "false");
    int n = 0;
    try (KafkaConsumer<String, String> consumer = new KafkaConsumer<>(p)) {
      consumer.subscribe(List.of(Common.EVENTS));
      System.out.println("subscribed lecture-events group=lecture-dev-java (poll = fetch + heartbeat)");
      long deadline = System.currentTimeMillis() + 12_000;
      while (n < 8 && System.currentTimeMillis() < deadline) {
        ConsumerRecords<String, String> batch = consumer.poll(Duration.ofSeconds(2));
        for (ConsumerRecord<String, String> rec : batch) {
          System.out.printf(
              "  %s-%d@%d key=%s value=%s headers=%s%n",
              rec.topic(),
              rec.partition(),
              rec.offset(),
              rec.key(),
              rec.value(),
              rec.headers());
          n++;
          if (n >= 8) {
            break;
          }
        }
      }
      if (n > 0) {
        consumer.commitSync();
        System.out.println("commitSync: committed " + n + " records for lecture-dev-java");
      } else {
        System.out.println("no records in 12s — run producer walkthrough first");
      }
    }
    System.out.println("Offsets live in __consumer_offsets, keyed by (group, topic, partition).");
  }
}
