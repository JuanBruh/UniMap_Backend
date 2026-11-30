CREATE EXTENSION IF NOT EXISTS postgis;

DROP TABLE IF EXISTS announcement CASCADE;
DROP TABLE IF EXISTS review       CASCADE;
DROP TABLE IF EXISTS favorite     CASCADE;
DROP TABLE IF EXISTS menu_item    CASCADE;
DROP TABLE IF EXISTS room         CASCADE;
DROP TABLE IF EXISTS "user"       CASCADE;
DROP TABLE IF EXISTS restaurant   CASCADE;
DROP TABLE IF EXISTS building     CASCADE;
DROP TABLE IF EXISTS university   CASCADE;

-- Raíz del modelo. center_lat/lng/default_zoom centran el mapa (Mapbox).
CREATE TABLE university (
    university_id SERIAL PRIMARY KEY,
    name          VARCHAR(150)  NOT NULL,
    center_lat    DECIMAL(10,7) NOT NULL,
    center_lng    DECIMAL(10,7) NOT NULL,
    default_zoom  INT           NOT NULL DEFAULT 16
);

-- Building
-- building_id es un número de 3 dígitos asignado manualmente (NO SERIAL).
CREATE TABLE building (
    building_id   INT           PRIMARY KEY,
    latitude      DECIMAL(10,7) NOT NULL,
    longitude     DECIMAL(10,7) NOT NULL,
    university_id INT           NOT NULL,
    name          VARCHAR(150)  NOT NULL,
    CONSTRAINT fk_building_university
        FOREIGN KEY (university_id) REFERENCES university (university_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_building_id_3digits
        CHECK (building_id BETWEEN 100 AND 999)
);

-- Restaurant
-- building_id OPCIONAL: NULL si el restaurante está fuera de un edificio
-- y se ubica solo por sus coordenadas.
CREATE TABLE restaurant (
    restaurant_id SERIAL PRIMARY KEY,
    university_id INT           NOT NULL,
    building_id   INT,
    name          VARCHAR(150)  NOT NULL,
    latitude      DECIMAL(10,7) NOT NULL,
    longitude     DECIMAL(10,7) NOT NULL,
    CONSTRAINT fk_restaurant_university
        FOREIGN KEY (university_id) REFERENCES university (university_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_restaurant_building
        FOREIGN KEY (building_id) REFERENCES building (building_id)
        ON DELETE SET NULL
);

-- Room 
-- room_id de 6 dígitos (NO SERIAL). No tiene coordenadas: hereda las del edificio.
-- room_number y floor se guardan por separado para consultarlos sin descomponer.
CREATE TABLE room (
    room_id     INT PRIMARY KEY,
    building_id INT NOT NULL,
    room_number INT NOT NULL,
    floor       INT NOT NULL,
    CONSTRAINT fk_room_building
        FOREIGN KEY (building_id) REFERENCES building (building_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_room_id_6digits
        CHECK (room_id BETWEEN 100000 AND 999999),
    -- Coherencia: los 3 primeros dígitos del room_id deben ser el building_id.
    CONSTRAINT chk_room_prefix
        CHECK (room_id / 1000 = building_id)
);

-- User ---
-- "user" es palabra reservada -> entre comillas dobles.
-- restaurant_id solo se llena para tipo = 'vendedor'.
CREATE TABLE "user" (
    user_id       SERIAL PRIMARY KEY,
    university_id INT          NOT NULL,
    name          VARCHAR(150) NOT NULL,
    email         VARCHAR(255) NOT NULL UNIQUE,
    tipo          VARCHAR(30)  NOT NULL DEFAULT 'estudiante',
    restaurant_id INT,
    CONSTRAINT fk_user_university
        FOREIGN KEY (university_id) REFERENCES university (university_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_user_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurant (restaurant_id)
        ON DELETE SET NULL,
    CONSTRAINT chk_user_tipo
        CHECK (tipo IN ('invitado','estudiante','vendedor','administrativo')),
    -- Regla de dominio: solo los vendedor pueden tener restaurant_id.
    CONSTRAINT chk_user_restaurant_rol
        CHECK (
            (tipo = 'vendedor' AND restaurant_id IS NOT NULL)
            OR (tipo <> 'vendedor' AND restaurant_id IS NULL)
        )
);

Menu_item (PK compuesta: restaurant_id + item_number)
CREATE TABLE menu_item (
    restaurant_id INT          NOT NULL,
    item_number   INT          NOT NULL,
    product       VARCHAR(150) NOT NULL,
    name          VARCHAR(150) NOT NULL,
    PRIMARY KEY (restaurant_id, item_number),
    CONSTRAINT fk_menuitem_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurant (restaurant_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_menuitem_number CHECK (item_number >= 1)
);

Favorite (PK compuesta: user_id + restaurant_id)
La PK compuesta evita que un usuario marque dos veces el mismo restaurante.
CREATE TABLE favorite (
    user_id       INT  NOT NULL,
    restaurant_id INT  NOT NULL,
    created_at    DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (user_id, restaurant_id),
    CONSTRAINT fk_favorite_user
        FOREIGN KEY (user_id) REFERENCES "user" (user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_favorite_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurant (restaurant_id)
        ON DELETE CASCADE
);

Review 
CREATE TABLE review (
    review_id     SERIAL PRIMARY KEY,
    user_id       INT  NOT NULL,
    restaurant_id INT  NOT NULL,
    rating        INT  NOT NULL,
    comment       TEXT,
    created_at    DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_review_user
        FOREIGN KEY (user_id) REFERENCES "user" (user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_review_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurant (restaurant_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5)
);

Announcement
-- Lo crea un admin (user_id). event_start/event_end definen la vigencia en el mapa.
-- building_id opcional; latitude/longitude ubican el pin.
CREATE TABLE announcement (
    announcement_id SERIAL PRIMARY KEY,
    university_id   INT          NOT NULL,
    user_id         INT          NOT NULL,
    category        VARCHAR(50)  NOT NULL,
    title           VARCHAR(200) NOT NULL,
    content         TEXT         NOT NULL,
    published_at    DATE         NOT NULL DEFAULT CURRENT_DATE,
    event_start     TIMESTAMP,
    event_end       TIMESTAMP,
    building_id     INT,
    latitude        DECIMAL(10,7),
    longitude       DECIMAL(10,7),
    CONSTRAINT fk_announcement_university
        FOREIGN KEY (university_id) REFERENCES university (university_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_announcement_user
        FOREIGN KEY (user_id) REFERENCES "user" (user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_announcement_building
        FOREIGN KEY (building_id) REFERENCES building (building_id)
        ON DELETE SET NULL
);


CREATE INDEX idx_building_geom
    ON building USING GIST (ST_SetSRID(ST_MakePoint(longitude, latitude), 4326));
CREATE INDEX idx_restaurant_geom
    ON restaurant USING GIST (ST_SetSRID(ST_MakePoint(longitude, latitude), 4326));
CREATE INDEX idx_room_building     ON room (building_id);
CREATE INDEX idx_review_restaurant ON review (restaurant_id);
