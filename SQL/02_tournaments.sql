CREATE TYPE time_control_type AS ENUM ('bullet', 'blitz', 'rapid', 'daily');

CREATE TABLE tournaments (
    tournament_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ,
    CONSTRAINT tournaments_dates_check CHECK (ends_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE ratings (
    user_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE, -- Без игрока его рейтинги не нужны.
    time_control time_control_type NOT NULL,
    rating integer NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (user_id, time_control),
    CONSTRAINT ratings_positive_check CHECK (rating > 0)
);

CREATE TABLE tournament_players (
    tournament_id integer NOT NULL REFERENCES tournaments(tournament_id) ON DELETE CASCADE, -- При удалении турнира удаляем его список участников.
    user_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE, -- При удалении игрока удаляем его регистрации.
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (tournament_id, user_id)
);

WITH yerevan_open AS (
    INSERT INTO tournaments (name, starts_at, ends_at)
    VALUES ('Yerevan Open', '2026-12-28 10:00', '2026-12-30 20:00')
    RETURNING tournament_id
)
INSERT INTO tournament_players (tournament_id, user_id)
SELECT tournament_id, p.user_id
FROM yerevan_open
CROSS JOIN (VALUES (1), (2), (3)) AS p(user_id);

WITH winter_blitz AS (
    INSERT INTO tournaments (name, starts_at, ends_at)
    VALUES ('Winter Blitz', '2027-01-15 18:00', NULL)
    RETURNING tournament_id
)
INSERT INTO tournament_players (tournament_id, user_id)
SELECT tournament_id, 1 FROM winter_blitz;

INSERT INTO ratings (user_id, time_control, rating, updated_at) VALUES
    (1, 'blitz', 1500, NOW()),
    (2, 'blitz', 1480, NOW()),
    (3, 'blitz', 1710, NOW()),
    (1, 'rapid', 1620, NOW());

BEGIN;

WITH spring_rapid AS (
    INSERT INTO tournaments (name, starts_at, ends_at)
    VALUES ('Spring Rapid', '2027-03-20 12:00', NULL)
    RETURNING tournament_id
)
INSERT INTO tournament_players (tournament_id, user_id)
SELECT tournament_id, p.user_id
FROM spring_rapid
CROSS JOIN (VALUES (2), (3)) AS p(user_id);

COMMIT;

SELECT u.username, r.rating
FROM users u
JOIN ratings r ON r.user_id = u.user_id
WHERE r.time_control = 'blitz'
ORDER BY r.rating DESC;

SELECT t.name, COUNT(tp.user_id) AS participant_count
FROM tournaments t
LEFT JOIN tournament_players tp ON tp.tournament_id = t.tournament_id
GROUP BY t.tournament_id, t.name
ORDER BY participant_count DESC;
