DROP TABLE IF EXISTS routes;

CREATE TABLE routes (
    point1 VARCHAR NOT NULL,
    point2 VARCHAR NOT NULL,
    cost SMALLINT NOT NULL
);

INSERT INTO routes
VALUES
  ('a', 'b', 10), ('b', 'a', 10),
  ('a', 'c', 15), ('c', 'a', 15),
  ('b', 'c', 35), ('c', 'b', 35),
  ('a', 'd', 20), ('d', 'a', 20),
  ('b', 'd', 25), ('d', 'b', 25),
  ('c', 'd', 30), ('d', 'c', 30);

WITH
  RECURSIVE tours AS (
    SELECT point1 AS start,
      point2 AS last,
      ARRAY[point1, point2] AS tour,
      cost AS total_cost
    FROM routes
    WHERE point1 = 'a'

    UNION ALL

    SELECT t.start,
      r.point2 AS last,
      array_append(t.tour, r.point2) AS tour,
      t.total_cost + r.cost AS total_cost
    FROM tours AS t
    INNER JOIN routes AS r
      ON r.point1 = t.last
    WHERE
      NOT r.point2 = ANY(t.tour)
)
, finished_tours AS (
    SELECT
      t.total_cost + r.cost AS total_cost,
      array_append(t.tour, 'a') AS tour
    FROM tours AS t
    INNER JOIN routes AS r
      ON t.last = r.point1
      AND r.point2 = 'a'
    WHERE
      array_length(t.tour, 1) = 4
)
SELECT *
FROM finished_tours AS ft
WHERE ft.total_cost = (
  SELECT MIN(total_cost)
  FROM finished_tours
)
ORDER BY total_cost, tour;