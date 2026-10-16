INSERT INTO lecture.events_local
SELECT
    toDateTime('2024-06-01 00:00:00') + number,
    ['delhi', 'mumbai', 'austin', 'london', 'berlin'][1 + (number % 5)],
    toUInt32(number % 200),
    round(10 + (number % 50) * 0.37, 3)
FROM numbers(8000);

OPTIMIZE TABLE lecture.events_local FINAL;
