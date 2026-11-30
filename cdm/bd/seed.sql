INSERT INTO university (university_id, name, center_lat, center_lng, default_zoom) VALUES
    (1, 'Universidad de La Sabana', 4.8615000, -74.0330000, 16);

INSERT INTO building (building_id, latitude, longitude, university_id, name) VALUES
    (405, 4.8617500, -74.0332000, 1, 'Edificio Ad Portas'),
    (432, 4.8613200, -74.0328500, 1, 'Biblioteca Octavio Arizmendi'),
    (315, 4.8611000, -74.0325000, 1, 'Edificio de Ingeniería'),
    (500, 4.8616400, -74.0338900, 1, 'Zona de Comidas / Food Court');
 

INSERT INTO restaurant (restaurant_id, university_id, building_id, name, latitude, longitude) VALUES
    (1, 1, 500,  'Cafetería Central',     4.8616500, -74.0338800),
    (2, 1, 500,  'Sushi Sabana',          4.8616200, -74.0339100),
    (4, 1, NULL, 'Food Truck El Prado',   4.8609500, -74.0331000),  -- fuera de edificio
    (5, 1, 210,  'Pizzería EICEA',        4.8619600, -74.0335500);
 

INSERT INTO "user" (user_id, university_id, name, email, tipo, restaurant_id) VALUES
    (1, 1, 'Laura Gómez',    'laura.gomez@unisabana.edu.co',   'estudiante',        NULL),
    (2, 1, 'Carlos Rincón',  'carlos.rincon@unisabana.edu.co', 'estudiante',        NULL),
    (5, 1, 'María Sushi',    'maria.sushi@unisabana.edu.co',   'vendedor', 2),
    (6, 1, 'Visitante Demo', 'invitado.demo@unisabana.edu.co', 'invitado',          NULL);
 
INSERT INTO room (room_id, building_id, room_number, floor) VALUES
    (210101, 210, 101, 1),
    (210102, 210, 102, 1),
    (315301, 315, 301, 3),
    (432110, 432, 110, 1);
 
INSERT INTO menu_item (restaurant_id, item_number, product, name) VALUES
    (1, 1, 'Bebida', 'Café Americano'),
    (1, 2, 'Comida', 'Sándwich de Pollo'),
    (5, 1, 'Comida', 'Pizza Margarita'),
    (5, 2, 'Comida', 'Pizza Pepperoni');
 
INSERT INTO favorite (user_id, restaurant_id, created_at) VALUES
    (1, 1, '2026-10-01'),
    (1, 2, '2026-10-05'),
    (2, 5, '2026-11-02');
 
INSERT INTO review (review_id, user_id, restaurant_id, rating, comment, created_at) VALUES
    (1, 1, 1, 5, 'El mejor café del campus.',           '2026-10-02'),
    (2, 2, 2, 4, 'Buen sushi, aunque un poco caro.',    '2026-10-15'),
    (3, 1, 5, 5, 'La pizza margarita es espectacular.', '2026-11-03');
 
INSERT INTO announcement
    (announcement_id, university_id, user_id, category, title, content,
     published_at, event_start, event_end, building_id, latitude, longitude) VALUES
    (2, 1, 3, 'actividad', 'Feria gastronómica en el Food Court',
        'Degustaciones de todos los restaurantes del campus.',
        '2026-11-25', '2026-12-03 11:00:00', '2026-12-03 16:00:00', 500, 4.8616400, -74.0338900),
    -- Categoría no-evento (rifa): NO debería pintarse en el mapa (regla de código).
    -- Categoría no-evento (rifa): NO debería pintarse en el mapa.
    (3, 1, 3, 'rifa', 'Rifa pro-fondo de bienestar',
        'Participa en la rifa anual de bienestar universitario.',
        '2026-11-28', NULL, NULL, NULL, NULL, NULL);
 

SELECT setval(pg_get_serial_sequence('university',   'university_id'),   (SELECT MAX(university_id)   FROM university));
SELECT setval(pg_get_serial_sequence('restaurant',   'restaurant_id'),   (SELECT MAX(restaurant_id)   FROM restaurant));
SELECT setval(pg_get_serial_sequence('"user"',       'user_id'),         (SELECT MAX(user_id)         FROM "user"));
SELECT setval(pg_get_serial_sequence('announcement', 'announcement_id'), (SELECT MAX(announcement_id) FROM announcement));