CREATE TYPE time_control_type AS ENUM ('bullet', 'blitz', 'rapid', 'daily');

CREATE TABLE tournaments (
    tournament_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ,
    CHECK (ends_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE ratings (
    user_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    time_control time_control_type NOT NULL,
    rating integer NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (user_id, time_control),
    CHECK (rating > 0)
);

CREATE TABLE tournament_players (
    tournament_id integer NOT NULL REFERENCES tournaments(tournament_id) ON DELETE CASCADE, 
    user_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (tournament_id, user_id)
);

INSERT INTO tournaments (name, starts_at, ends_at) VALUES
    ('Yerevan Open', '2026-12-28 10:00', '2026-12-30 20:00'),
    ('Winter Blitz', '2027-01-15 18:00', NULL);

INSERT INTO tournament_players (tournament_id, user_id) VALUES
    (1, 1),
    (1, 2),
    (1, 3),
    (2, 1);

INSERT INTO ratings (user_id, time_control, rating, updated_at) VALUES
    (1, 'blitz', 1500, NOW()),
    (2, 'blitz', 1480, NOW()),
    (3, 'blitz', 1710, NOW()),
    (1, 'rapid', 1620, NOW());

BEGIN;

INSERT INTO tournaments (name, starts_at, ends_at)
VALUES ('Spring Rapid', '2027-03-20 12:00', NULL);

INSERT INTO tournament_players (tournament_id, user_id) VALUES
    (CURRVAL('tournaments_tournament_id_seq'), 2),
    (CURRVAL('tournaments_tournament_id_seq'), 3);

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