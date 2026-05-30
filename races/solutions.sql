Task 1
WITH CarStats AS (
    SELECT 
        c.name AS car_name,
        cl.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count
    FROM Cars c
    JOIN Classes cl ON c.class = cl.class
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, cl.class
)
SELECT car_name, car_class, average_position, race_count
FROM CarStats cs
WHERE average_position = (
    SELECT MIN(average_position) 
    FROM CarStats cs2 
    WHERE cs2.car_class = cs.car_class
)
ORDER BY average_position;

Task 2
WITH CarStats AS (
    SELECT 
        c.name AS car_name,
        cl.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count,
        cl.country AS car_country
    FROM Cars c
    JOIN Classes cl ON c.class = cl.class
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, cl.class, cl.country
)
SELECT car_name, car_class, average_position, race_count, car_country
FROM CarStats
ORDER BY average_position ASC, car_name ASC
LIMIT 1;

Task 3
WITH CarPerf AS (
    SELECT c.name AS car_name, c.class AS car_class, cl.country AS car_country, 
           AVG(r.position) AS avg_pos, COUNT(r.race) AS race_count
    FROM Cars c JOIN Classes cl ON c.class = cl.class JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class, cl.country
),
ClassAvg AS (
    SELECT car_class, MIN(avg_pos) AS min_class_avg
    FROM CarPerf
    GROUP BY car_class
),
TargetClasses AS (
    SELECT car_class FROM ClassAvg 
    WHERE min_class_avg = (SELECT MIN(min_class_avg) FROM ClassAvg)
)
SELECT cp.car_name, cp.car_class, cp.avg_pos AS average_position, cp.race_count, cp.car_country,
       (SELECT SUM(race_count) FROM CarPerf cp2 WHERE cp2.car_class = cp.car_class) AS total_races
FROM CarPerf cp
WHERE cp.car_class IN (SELECT car_class FROM TargetClasses)
ORDER BY cp.car_class;

Task 4
WITH CarPerf AS (
    SELECT c.name AS car_name, c.class AS car_class, cl.country AS car_country, 
           AVG(r.position) AS avg_pos, COUNT(r.race) AS race_count
    FROM Cars c JOIN Classes cl ON c.class = cl.class JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class, cl.country
),
ClassStats AS (
    SELECT car_class, AVG(avg_pos) AS class_avg, COUNT(*) AS car_cnt
    FROM CarPerf
    GROUP BY car_class
)
SELECT cp.car_name, cp.car_class, cp.avg_pos AS average_position, cp.race_count, cp.car_country
FROM CarPerf cp
JOIN ClassStats cs ON cp.car_class = cs.car_class
WHERE cs.car_cnt >= 2 AND cp.avg_pos < cs.class_avg
ORDER BY cp.car_class, cp.avg_pos;

Task 5
WITH CarPerf AS (
    SELECT c.name AS car_name, c.class AS car_class, cl.country AS car_country, 
           AVG(r.position) AS avg_pos, COUNT(r.race) AS race_count
    FROM Cars c JOIN Classes cl ON c.class = cl.class JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class, cl.country
),
ClassStats AS (
    SELECT car_class, 
           SUM(CASE WHEN avg_pos >= 3.0 THEN 1 ELSE 0 END) AS low_cnt,
           SUM(race_count) AS total_races
    FROM CarPerf
    GROUP BY car_class
)
SELECT cp.car_name, cp.car_class, cp.avg_pos AS average_position, cp.race_count, cp.car_country,
       cs.total_races, cs.low_cnt AS low_position_count
FROM CarPerf cp
JOIN ClassStats cs ON cp.car_class = cs.car_class
WHERE cs.low_cnt > 0
ORDER BY cs.low_cnt DESC, cp.car_class;