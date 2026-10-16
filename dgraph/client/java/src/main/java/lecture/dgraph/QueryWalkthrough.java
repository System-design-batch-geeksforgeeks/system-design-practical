package lecture.dgraph;

import io.dgraph.DgraphClient;
import io.dgraph.DgraphGrpc;
import io.dgraph.DgraphProto.Response;
import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;

public final class QueryWalkthrough {
  public static void main(String[] args) {
    ManagedChannel ch =
        ManagedChannelBuilder.forAddress("alpha1", 9080).usePlaintext().build();
    DgraphClient client = new DgraphClient(DgraphGrpc.newStub(ch));
    Response resp =
        client
            .newReadOnlyTransaction()
            .query("{ alice(func: eq(name, \"Alice\")) { name follows { name } } }");
    System.out.println(resp.getJson().toStringUtf8());
    ch.shutdown();
    System.out.println("gRPC DQL. Nested follows is a traversal, not a JOIN.");
  }
}
