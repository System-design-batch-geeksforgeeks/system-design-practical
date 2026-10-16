# Command index (copy-paste during class)

Run from the **`cassandra/` directory**. PowerShell: `Set-ExecutionPolicy -Scope Process Bypass` once per window.

## Cluster lifecycle

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\cqlsh.ps1
.\scripts\cqlsh.ps1 -Node 2
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-multidc.ps1
```

```powershell
docker exec cassandra-1 nodetool status
docker exec cassandra-1 nodetool describecluster
docker exec cassandra-1 nodetool info
docker stop cassandra-3
docker start cassandra-3
```

## Gossip and faults

```powershell
docker exec cassandra-1 nodetool gossipinfo
docker exec cassandra-1 nodetool statusgossip
docker exec cassandra-1 nodetool getseeds
.\scripts\watch-gossip.ps1 -Node 1
docker exec cassandra-1 ls -lah /var/lib/cassandra/hints
docker exec cassandra-1 nodetool statushandoff
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.gms.Gossiper DEBUG
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.gms.Gossiper INFO
```

## Hashing / replicas

```powershell
docker exec cassandra-1 nodetool ring
docker exec cassandra-1 nodetool describering lecture
docker exec cassandra-1 nodetool getendpoints lecture users alice
.\scripts\show-endpoints.ps1 -PartitionKey alice
.\scripts\run-client.ps1 -Demo token
```

```cql
SELECT token(username), username FROM lecture.users;
DESCRIBE KEYSPACE lecture;
CONSISTENCY QUORUM;
CONSISTENCY ALL;
CONSISTENCY ONE;
CONSISTENCY LOCAL_QUORUM;
```

## Coordinator / traces

```cql
TRACING ON;
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('heidi', 'heidi@example.com', 'Heidi H', 'Surat');
SELECT username, city FROM lecture.users WHERE username = 'heidi';
TRACING OFF;
SHOW SESSION <uuid>;
SELECT session_id, coordinator, request FROM system_traces.sessions LIMIT 5;
```

```powershell
.\scripts\run-client.ps1 -Demo coordinator
.\scripts\run-client.ps1 -Demo coordinator-rr
```

## LSM / disk

```powershell
docker exec cassandra-1 nodetool tablestats lecture.sensor_readings
docker exec cassandra-1 nodetool flush lecture sensor_readings
docker exec cassandra-1 nodetool compact lecture sensor_readings
docker exec cassandra-1 nodetool compactionstats
docker exec cassandra-1 ls -lah /var/lib/cassandra/commitlog
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table sensor_readings -Node 1
docker exec cassandra-1 sh -c "ls -lah /var/lib/cassandra/data/lecture/sensor_readings-*/*"
```

Explorer: `.\data\node1\data\lecture\`

## LWT

```cql
INSERT INTO lecture.unique_emails (email, username, registered_at)
VALUES ('ada@example.com', 'ada', toTimestamp(now())) IF NOT EXISTS;
SELECT * FROM system.paxos LIMIT 10;
```

```powershell
.\scripts\run-client.ps1 -Demo lwt
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.service.paxos DEBUG
docker logs -f cassandra-1 2>&1 | Select-String -Pattern "Paxos|CAS|ballot"
```

## Multi-DC keyspace (after overlay is up)

```powershell
cmd.exe /c "docker exec -i cassandra-1 cqlsh < cql\02-nts-keyspace.cql"
docker exec cassandra-1 nodetool describering lecture_nts
docker exec cassandra-1 nodetool getendpoints lecture_nts users alice
```

## Application clients (perspective 3)

```powershell
.\scripts\run-client.ps1 -Demo crud
.\scripts\run-client.ps1 -Demo crud -Lang java
.\scripts\run-client.ps1 -Demo token -Lang java
```
