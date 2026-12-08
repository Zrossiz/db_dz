BEGIN;
CREATE SCHEMA career;
SET LOCAL search_path TO career;

CREATE TABLE sphere (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE CHECK (btrim(title) <> ''),
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE profession (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sphere_id integer NOT NULL REFERENCES sphere,
    title text NOT NULL CHECK (btrim(title) <> ''),
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (sphere_id, title)
);

CREATE TABLE speciality (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profession_id integer NOT NULL REFERENCES profession,
    title text NOT NULL CHECK (btrim(title) <> ''),
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (profession_id, title)
);

CREATE TABLE profession_interview (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profession_id integer NOT NULL REFERENCES profession,
    title text NOT NULL CHECK (btrim(title) <> ''),
    video_link text NOT NULL CHECK (video_link ~ '^https?://[^[:space:]]+$'),
    sort_order integer NOT NULL CHECK (sort_order > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (profession_id, sort_order)
);

CREATE TABLE speciality_interview (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    speciality_id integer NOT NULL REFERENCES speciality,
    title text NOT NULL CHECK (btrim(title) <> ''),
    video_link text NOT NULL CHECK (video_link ~ '^https?://[^[:space:]]+$'),
    sort_order integer NOT NULL CHECK (sort_order > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (speciality_id, sort_order)
);

CREATE TABLE speciality_track (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    speciality_id integer NOT NULL REFERENCES speciality,
    title text NOT NULL CHECK (btrim(title) <> ''),
    image_link text NOT NULL CHECK (image_link ~ '^https?://[^[:space:]]+$'),
    sort_order integer NOT NULL CHECK (sort_order > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (speciality_id, sort_order)
);

CREATE TABLE region (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE CHECK (btrim(title) <> ''),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE university (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL CHECK (btrim(title) <> ''),
    region_id integer NOT NULL REFERENCES region,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (region_id, title)
);

CREATE TABLE speciality_universities (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    speciality_id integer NOT NULL REFERENCES speciality,
    university_id integer NOT NULL REFERENCES university,
    UNIQUE (speciality_id, university_id)
);

CREATE TABLE role (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL UNIQUE CHECK (code ~ '^[A-Z][A-Z0-9_]*$'),
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE permission (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL UNIQUE CHECK (code ~ '^[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*$'),
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE role_permission (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id integer NOT NULL REFERENCES role,
    permission_id integer NOT NULL REFERENCES permission,
    UNIQUE (role_id, permission_id)
);

CREATE TABLE app_user (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id integer NOT NULL REFERENCES role,
    username text NOT NULL UNIQUE CHECK (btrim(username) <> ''),
    password_hash text NOT NULL CHECK (btrim(password_hash) <> ''),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE FUNCTION career.touch_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := statement_timestamp();
    RETURN NEW;
END;
$$;

DO $$
DECLARE
    target text;
BEGIN
    FOREACH target IN ARRAY ARRAY['sphere', 'profession', 'speciality',
        'profession_interview', 'speciality_interview', 'speciality_track',
        'region', 'university', 'role', 'permission', 'app_user']
    LOOP
        EXECUTE format('CREATE TRIGGER touch_updated_at BEFORE UPDATE ON career.%I
            FOR EACH ROW EXECUTE FUNCTION career.touch_updated_at()', target);
    END LOOP;
END;
$$;
COMMIT;
