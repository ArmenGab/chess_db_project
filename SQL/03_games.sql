
CREATE TYPE game_result AS ENUM('white_win','black_win','draw');

CREATE TABLE openings (
    opening_id integer  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    eco_code varchar(3) NOT NULL,
    opening_name varchar(100) NOT NULL UNIQUE
);


CREATE TABLE games(
    game_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    white_id integer REFERENCES users(user_id) NOT NULL,
    black_id integer REFERENCES users(user_id) NOT NULL,
    opening_id integer REFERENCES openings(opening_id),
    tournaments integer REFERENCES  tournaments(tournament_id),
    time_control time_control_type NOT NULL,
    result game_result ,
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ ,
    CHECK (white_id != black_id)

);


CREATE TABLE  moves(
    game_id integer REFERENCES games(game_id) NOT NULL ON DELETE CASCADE,
    ply SMALLINT NOT NULL,
    play varchar(10) NOT NULL,
    PRIMARY KEY (game_id,ply),
    CHECK (ply > 0)
);

