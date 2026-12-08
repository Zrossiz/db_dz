-- Учебные данные для пустой схемы из 01_schema.sql. Названия вузов вымышлены.
BEGIN;
SET LOCAL search_path TO career;
INSERT INTO sphere (title) VALUES ('Информационные технологии'), ('Здравоохранение'), ('Дизайн');
INSERT INTO profession (sphere_id, title) VALUES
    (1, 'Разработчик'), (1, 'Аналитик данных'), (2, 'Врач'), (3, 'Дизайнер'), (2, 'Фармацевт');
INSERT INTO speciality (profession_id, title) VALUES
    (1, 'Программная инженерия'), (1, 'Информационные системы'), (2, 'Анализ данных'),
    (2, 'Статистика'), (3, 'Лечебное дело'), (3, 'Педиатрия'),
    (4, 'Графический дизайн'), (4, 'Промышленный дизайн');
INSERT INTO region (title) VALUES ('Москва'), ('Республика Татарстан'), ('Томская область');
INSERT INTO university (region_id, title) VALUES
    (1, 'Столичный технический институт'), (1, 'Столичная школа дизайна'),
    (2, 'Поволжская академия'), (3, 'Сибирский университет'),
    (3, 'Томский институт искусств');
INSERT INTO speciality_universities (speciality_id, university_id) VALUES
    (1,1), (1,3), (1,4), (2,1), (2,4), (3,1), (3,3), (3,4),
    (4,3), (5,3), (5,4), (6,4), (7,2);
INSERT INTO profession_interview (profession_id, title, video_link, sort_order) VALUES
    (1, 'Рабочий день разработчика', 'https://example.org/videos/developer', 1);
INSERT INTO speciality_interview (speciality_id, title, video_link, sort_order) VALUES
    (1, 'Практика на первом курсе', 'https://example.org/videos/practice', 1);
INSERT INTO speciality_track (speciality_id, title, image_link, sort_order) VALUES
    (1, 'Стажировка', 'https://example.org/tracks/intern.png', 1),
    (1, 'Разработчик', 'https://example.org/tracks/dev.png', 2);
INSERT INTO role (code, description) VALUES ('CONTENT_EDITOR', 'Редактирует каталог'), ('READER', 'Читает каталог');
INSERT INTO permission (code, description) VALUES
    ('profession.create', 'Создание профессий'), ('profession.read', 'Чтение профессий');
INSERT INTO role_permission (role_id, permission_id) VALUES (1,1), (1,2), (2,2);

INSERT INTO app_user (role_id, username, password_hash) VALUES (1, 'editor_demo', '!'), (2, 'reader_demo', '!');
COMMIT;
