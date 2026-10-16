-- Run after cluster-up-sharded. Shows which shard owns which city.
SELECT
    city,
    count() AS rows,
    hostName() AS replica
FROM lecture.events_local
GROUP BY city, replica
ORDER BY city, replica;

SELECT
    shardNum() AS shard,
    city,
    count() AS rows
FROM lecture.events
GROUP BY shard, city
ORDER BY shard, city;
