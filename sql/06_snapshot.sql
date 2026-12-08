-- Запуск за текущий день. Один согласованный снимок источника для всех запросов.
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
INSERT INTO mart.dim_day (day, year_no, month_no, day_of_month)
VALUES (CURRENT_DATE, EXTRACT(YEAR FROM CURRENT_DATE), EXTRACT(MONTH FROM CURRENT_DATE), EXTRACT(DAY FROM CURRENT_DATE))
ON CONFLICT (day) DO NOTHING;

INSERT INTO mart.dim_speciality (speciality_id, speciality_title, profession_id, profession_title, sphere_id, sphere_title)
SELECT s.id, s.title, p.id, p.title, sp.id, sp.title
FROM career.speciality AS s
JOIN career.profession AS p ON p.id = s.profession_id
JOIN career.sphere AS sp ON sp.id = p.sphere_id
ON CONFLICT (speciality_id) DO UPDATE SET
    speciality_title = EXCLUDED.speciality_title, profession_id = EXCLUDED.profession_id,
    profession_title = EXCLUDED.profession_title, sphere_id = EXCLUDED.sphere_id,
    sphere_title = EXCLUDED.sphere_title;

INSERT INTO mart.dim_university (university_id, university_title, region_id, region_title)
SELECT u.id, u.title, r.id, r.title
FROM career.university AS u
JOIN career.region AS r ON r.id = u.region_id
ON CONFLICT (university_id) DO UPDATE SET
    university_title = EXCLUDED.university_title, region_id = EXCLUDED.region_id,
    region_title = EXCLUDED.region_title;

DELETE FROM mart.fact_offer_snapshot WHERE snapshot_day = CURRENT_DATE;
INSERT INTO mart.fact_offer_snapshot (snapshot_day, speciality_id, university_id)
SELECT CURRENT_DATE, speciality_id, university_id FROM career.speciality_universities;
COMMIT;

SELECT f.snapshot_day, u.region_title, sum(f.offer_count) AS offers,
       count(DISTINCT u.university_id) AS universities,
       count(DISTINCT f.speciality_id) AS specialities
FROM mart.fact_offer_snapshot AS f
JOIN mart.dim_university AS u USING (university_id)
WHERE f.snapshot_day = CURRENT_DATE
GROUP BY f.snapshot_day, u.region_title
ORDER BY offers DESC, u.region_title;
