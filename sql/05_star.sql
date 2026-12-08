BEGIN;
CREATE SCHEMA mart;

CREATE TABLE mart.dim_day (
    day date PRIMARY KEY,
    year_no integer NOT NULL,
    month_no integer NOT NULL CHECK (month_no BETWEEN 1 AND 12),
    day_of_month integer NOT NULL CHECK (day_of_month BETWEEN 1 AND 31)
);

CREATE TABLE mart.dim_speciality (
    speciality_id integer PRIMARY KEY,
    speciality_title text NOT NULL,
    profession_id integer NOT NULL,
    profession_title text NOT NULL,
    sphere_id integer NOT NULL,
    sphere_title text NOT NULL
);

CREATE TABLE mart.dim_university (
    university_id integer PRIMARY KEY,
    university_title text NOT NULL,
    region_id integer NOT NULL,
    region_title text NOT NULL
);

CREATE TABLE mart.fact_offer_snapshot (
    snapshot_day date NOT NULL REFERENCES mart.dim_day,
    speciality_id integer NOT NULL REFERENCES mart.dim_speciality,
    university_id integer NOT NULL REFERENCES mart.dim_university,
    offer_count smallint NOT NULL DEFAULT 1 CHECK (offer_count = 1),
    PRIMARY KEY (snapshot_day, speciality_id, university_id)
);
COMMIT;
