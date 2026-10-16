"""AdminClient: create/describe a topic. Metadata change, not a produce."""
from kafka import KafkaAdminClient, KafkaException
from kafka.admin import NewTopic
from kafka.errors import TopicAlreadyExistsError

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-dev"

admin = KafkaAdminClient(bootstrap_servers=BOOTSTRAP, client_id="lecture-admin-py")
print("cluster nodes:", admin.describe_cluster())

try:
    admin.create_topics([NewTopic(name=TOPIC, num_partitions=3, replication_factor=3)])
    print(f"created {TOPIC} partitions=3 rf=3")
except TopicAlreadyExistsError:
    print(f"{TOPIC} already exists — describing")
except KafkaException as exc:
    print("create_topics:", exc)

print("topics:", admin.list_topics())
try:
    desc = admin.describe_topics([TOPIC])
    print("describe:", desc)
except Exception as exc:
    print("describe_topics not supported in this kafka-python; list only:", exc)

admin.close()
print("Admin does not write records. Producers write records. Offsets come from produces.")
