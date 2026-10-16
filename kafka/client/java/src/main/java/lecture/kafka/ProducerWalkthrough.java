package lecture.kafka;

import java.nio.charset.StandardCharsets;
import java.util.Properties;
import org.apache.kafka.clients.producer.KafkaProducer;
import org.apache.kafka.clients.producer.ProducerConfig;
import org.apache.kafka.clients.producer.ProducerRecord;
import org.apache.kafka.clients.producer.RecordMetadata;
import org.apache.kafka.common.header.internals.RecordHeader;
import org.apache.kafka.common.serialization.StringSerializer;

public final class ProducerWalkthrough {
  public static void main(String[] args) throws Exception {
    Properties p = new Properties();
    p.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, Common.BOOTSTRAP);
    p.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
    p.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
    p.put(ProducerConfig.ACKS_CONFIG, "all");
    p.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, "true");
    p.put(ProducerConfig.CLIENT_ID_CONFIG, "lecture-producer-java");
    try (KafkaProducer<String, String> producer = new KafkaProducer<>(p)) {
      System.out.println("=== send 6 records; user-alice should stick to one partition ===");
      for (int i = 0; i < 6; i++) {
        String key = (i % 2 == 0) ? "user-alice" : "user-" + i;
        ProducerRecord<String, String> rec =
            new ProducerRecord<>(Common.EVENTS, key, "java-walkthrough-" + i);
        rec.headers().add(new RecordHeader("source", "java-walkthrough".getBytes(StandardCharsets.UTF_8)));
        RecordMetadata md = producer.send(rec).get();
        System.out.printf(
            "  key=%-12s partition=%d offset=%d ts=%d%n",
            key, md.partition(), md.offset(), md.timestamp());
      }
    }
    System.out.println("RecordMetadata.offset is the log index a consumer will read.");
  }
}
