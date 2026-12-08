-- 1. До пяти профессий с наибольшим числом разных вузов.
-- Вуз считается один раз, даже если предлагает несколько специальностей профессии.
WITH coverage AS (
    SELECT p.id, p.title,
           count(DISTINCT su.university_id) AS universities
    FROM career.profession AS p
    LEFT JOIN career.speciality AS s ON s.profession_id = p.id
    LEFT JOIN career.speciality_universities AS su ON su.speciality_id = s.id
    GROUP BY p.id, p.title
)
SELECT title AS profession, universities
FROM coverage
ORDER BY universities DESC, id
LIMIT 5;

SELECT r.title AS region, u.title AS university, p.title AS profession, s.title AS speciality
FROM career.region AS r
INNER JOIN career.university AS u ON u.region_id = r.id
LEFT JOIN career.speciality_universities AS su ON su.university_id = u.id
LEFT JOIN career.speciality AS s ON s.id = su.speciality_id
LEFT JOIN career.profession AS p ON p.id = s.profession_id
WHERE r.id = 3
ORDER BY u.title, p.title, s.title;

WITH offers AS (
    SELECT sp.id AS sphere_id, sp.title AS sphere, s.id AS speciality_id,
           s.title AS speciality, count(su.id) AS universities
    FROM career.sphere AS sp
    JOIN career.profession AS p ON p.sphere_id = sp.id
    JOIN career.speciality AS s ON s.profession_id = p.id
    LEFT JOIN career.speciality_universities AS su ON su.speciality_id = s.id
    GROUP BY sp.id, sp.title, s.id, s.title
)
SELECT sphere, speciality, universities,
       rank() OVER (PARTITION BY sphere_id ORDER BY universities DESC) AS place,
       round(100.0 * universities / NULLIF(sum(universities) OVER (PARTITION BY sphere_id), 0), 2) AS share_pct
FROM offers
ORDER BY sphere_id, place, speciality_id;
