-- Запуск после 01–04 в отдельной учебной базе. Все изменения откатываются.
-- Явные отрицательные ключи позволяют сохранить значения последовательностей.
BEGIN;
DROP INDEX IF EXISTS career.ix_offers_university_speciality;

INSERT INTO career.university (id, region_id, title) OVERRIDING SYSTEM VALUE
SELECT -n, 1, 'Нагрузочный вуз ' || n FROM generate_series(1, 12000) AS g(n);
INSERT INTO career.speciality_universities (id, speciality_id, university_id) OVERRIDING SYSTEM VALUE
SELECT -((n - 1) * 8 + s), s, -n
FROM generate_series(1, 12000) AS g(n)
CROSS JOIN generate_series(1, 8) AS spec(s);
ANALYZE career.region;
ANALYZE career.university;
ANALYZE career.profession;
ANALYZE career.speciality;
ANALYZE career.speciality_universities;

PREPARE region_catalog AS
SELECT r.title AS region, u.title AS university, p.title AS profession, s.title AS speciality
FROM career.region AS r
INNER JOIN career.university AS u ON u.region_id = r.id
LEFT JOIN career.speciality_universities AS su ON su.university_id = u.id
LEFT JOIN career.speciality AS s ON s.id = su.speciality_id
LEFT JOIN career.profession AS p ON p.id = s.profession_id
WHERE r.id = 3
ORDER BY u.title, p.title, s.title;

EXPLAIN (ANALYZE, BUFFERS) EXECUTE region_catalog;

CREATE INDEX ix_offers_university_speciality
    ON career.speciality_universities (university_id, speciality_id);

EXPLAIN (ANALYZE, BUFFERS) EXECUTE region_catalog;
DEALLOCATE region_catalog;
ROLLBACK;
