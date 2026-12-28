CREATE TYPE game_result AS ENUM('white_win','black_win','draw');

CREATE TABLE openings (
    opening_id integer  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    eco_code varchar(3) NOT NULL,
    opening_name varchar(100) NOT NULL UNIQUE
);


CREATE TABLE games(
    game_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    white_id integer REFERENCES users(user_id) ON DELETE RESTRICT NOT NULL,
    black_id integer REFERENCES users(user_id) ON DELETE RESTRICT NOT NULL,
    opening_id integer REFERENCES openings(opening_id) ON DELETE SET NULL,
    tournament_id integer REFERENCES tournaments(tournament_id) ON DELETE SET NULL,
    time_control time_control_type NOT NULL,
    result game_result ,
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ ,
    CHECK (white_id != black_id)

);


CREATE TABLE  moves(
    game_id integer REFERENCES games(game_id) ON DELETE CASCADE NOT NULL ,
    ply SMALLINT NOT NULL,
    play varchar(10) NOT NULL,
    PRIMARY KEY (game_id,ply),
    CHECK (ply > 0)
);

INSERT INTO  openings(eco_code,opening_name) VALUES
    ('C50', 'Italian Game'),
    ('B20', 'Sicilian Defense');

INSERT INTO games (white_id, black_id, opening_id, tournament_id, time_control, result, started_at, ended_at) VALUES
    (1, 2, 1, 1,    'blitz', NULL,        '2026-12-28 19:00', NULL),
    (2, 1, 2, NULL, 'blitz', 'draw',      '2026-12-28 15:00', '2026-12-28 15:09'),
    (3, 1, 1, 1,    'blitz', 'black_win', '2026-12-28 17:30', '2026-12-28 17:38');

INSERT INTO moves (game_id, ply, play) VALUES
    (1, 1, 'e4'),
    (1, 2, 'e5'),
    (1, 3, 'Nf3'),
    (1, 4, 'Nc6'),
    (1, 5, 'Bc4'),
    (2, 1, 'e4'),
    (2, 2, 'c5'),
    (3, 1, 'e4'),
    (3, 2, 'e5'),
    (3, 3, 'Nf3');

BEGIN;

UPDATE games SET result = 'white_win',ended_at = NOW()  WHERE game_id = 1;
UPDATE ratings SET rating = rating + 8 WHERE user_id = (SELECT white_id From  games WHERE game_id = 1) AND time_control = 'blitz';
UPDATE ratings SET rating = rating - 8 WHERE user_id = (SELECT black_id From  games WHERE game_id = 1) AND time_control = 'blitz';

COMMIT;

SELECT g.game_id, t.name
FROM games g
JOIN tournaments t ON t.tournament_id = g.tournament_id
ORDER BY g.game_id;

SELECT g.game_id, w.username AS white, b.username AS black, o.opening_name, g.result
FROM games g
JOIN users w ON w.user_id = g.white_id  
JOIN users b ON b.user_id = g.black_id
Join openings o ON o.opening_id = g.opening_id
ORDER BY g.game_id;

SELECT o.opening_name, COUNT(g.game_id) AS draws
FROM openings o
LEFT JOIN games g ON g.opening_id = o.opening_id AND g.result = 'draw'
GROUP BY o.opening_id, o.opening_name
ORDER BY draws DESC;

SELECT u.username, COUNT(g.game_id) AS wins
FROM users u
LEFT JOIN games g ON (g.white_id = u.user_id AND g.result = 'white_win') OR (g.black_id = u.user_id AND g.result = 'black_win')
GROUP BY u.user_id, u.username
ORDER BY wins DESC;

INSERT INTO games (white_id, black_id, time_control) VALUES (1, 1, 'blitz');