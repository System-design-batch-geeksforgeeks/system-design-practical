package lecture.kafka;

import java.util.Properties;
import org.apache.kafka.clients.producer.KafkaProducer;
import org.apache.kafka.clients.producer.ProducerConfig;
import org.apache.kafka.clients.producer.ProducerRecord;
import org.apache.kafka.clients.producer.RecordMetadata;
import org.apache.kafka.common.serialization.StringSerializer;

public final class KeyedWalkthrough {
  public static void main(String[] args) throws Exception {
    Properties p = new Properties();
    p.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, Common.BOOTSTRAP);
    p.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
    p.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
    p.put(ProducerConfig.ACKS_CONFIG, "all");
    try (KafkaProducer<String, String> producer = new KafkaProducer<>(p)) {
      for (int i = 0; i < 6; i++) {
        String key = (i % 2 == 0) ? "user-alice" : "user-" + i;
        RecordMetadata md =
            producer.send(new ProducerRecord<>(Common.EVENTS, key, "java-keyed-" + i)).get();
        System.out.printf("  key=%-12s partition=%d offset=%d%n", key, md.partition(), md.offset());
      }
    }
    System.out.println("Partitioner hashes the key. Null keys do not pin a user to a partition.");
  }
}
