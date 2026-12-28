CREATE TYPE friendship_status AS ENUM ('pending', 'accepted');

CREATE TABLE users (
    user_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username varchar(30) NOT NULL UNIQUE,
    email varchar(255) NOT NULL UNIQUE,
    password_hash varchar(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE profiles (
    user_id integer PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
    full_name varchar(100),
    country_code char(2),
    bio text,
    avatar_url text
);

CREATE TABLE friendships (
    requester_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    addressee_id integer NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    status friendship_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (requester_id, addressee_id),
    CHECK (requester_id != addressee_id)
);

CREATE UNIQUE INDEX friendships_pair_unique
ON friendships (LEAST(requester_id, addressee_id), GREATEST(requester_id, addressee_id));

INSERT INTO users (username, email, password_hash) VALUES
    ('anna', 'anna@mail.am', 'demo_hash_anna'),
    ('tigran', 'tigran@mail.am', 'demo_hash_tigran');

INSERT INTO profiles (user_id, full_name, country_code) VALUES
    (1, 'Anna S.', 'AM'),
    (2, 'Tigran M.', 'AM');

INSERT INTO friendships (requester_id, addressee_id, status) VALUES
    (1, 2, 'accepted');

BEGIN;

INSERT INTO users (username, email, password_hash)
VALUES ('levon', 'levon@mail.am', 'demo_hash_levon');

INSERT INTO profiles (user_id, full_name, country_code)
VALUES ((SELECT user_id FROM users WHERE username = 'levon'), 'Levon K.', 'GE');

COMMIT;

INSERT INTO friendships (requester_id, addressee_id) VALUES (3, 1);

SELECT a.username AS player, b.username AS friend
FROM friendships f
JOIN users a ON a.user_id = f.requester_id
JOIN users b ON b.user_id = f.addressee_id
WHERE f.status = 'accepted'
UNION ALL
SELECT b.username, a.username
FROM friendships f
JOIN users a ON a.user_id = f.requester_id
JOIN users b ON b.user_id = f.addressee_id
WHERE f.status = 'accepted';

SELECT country_code, COUNT(*) AS players
FROM profiles
GROUP BY country_code
ORDER BY players DESC;
