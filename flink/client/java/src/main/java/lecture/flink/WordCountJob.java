package lecture.flink;

import org.apache.flink.api.common.functions.FlatMapFunction;
import org.apache.flink.api.java.tuple.Tuple2;
import org.apache.flink.streaming.api.environment.StreamExecutionEnvironment;
import org.apache.flink.util.Collector;

public final class WordCountJob {
  public static void main(String[] args) throws Exception {
    StreamExecutionEnvironment env = StreamExecutionEnvironment.getExecutionEnvironment();
    env.enableCheckpointing(10_000);
    env.fromElements(
            "flink lecture job",
            "flink keyed state",
            "lecture job job")
        .flatMap(new Splitter())
        .keyBy(t -> t.f0)
        .sum(1)
        .print();
    env.execute("lecture-wordcount-java");
  }

  public static final class Splitter implements FlatMapFunction<String, Tuple2<String, Integer>> {
    @Override
    public void flatMap(String value, Collector<Tuple2<String, Integer>> out) {
      for (String t : value.split("\\s+")) {
        if (!t.isBlank()) {
          out.collect(Tuple2.of(t, 1));
        }
      }
    }
  }
}
