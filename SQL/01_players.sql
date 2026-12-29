-- PART 1. PLAYERS


-- 1. ENUM
CREATE TYPE friendship_status AS ENUM ('pending', 'accepted', 'rejected');


-- 2. TABLES

CREATE TABLE users (
    user_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE profiles (
    user_id INT PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
    display_name VARCHAR(100) NOT NULL,
    country_code CHAR(2) NOT NULL
);

CREATE TABLE friendships (
    requester_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    addressee_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    status friendship_status DEFAULT 'pending',
    PRIMARY KEY (requester_id, addressee_id),
    CHECK (requester_id <> addressee_id)
);

-- Prevent friendship duplicates in reverse order
CREATE UNIQUE INDEX friendship_unique
ON friendships (
    LEAST(requester_id, addressee_id),
    GREATEST(requester_id, addressee_id)
);


-- 3. DATA

INSERT INTO users (username, email, password_hash)
VALUES
('anna', 'anna@mail.am', 'anna_hash'),
('tigran', 'tigran@mail.am', 'tigran_hash');

INSERT INTO profiles
SELECT user_id, 'Anna S.', 'AM' FROM users WHERE username = 'anna';

INSERT INTO profiles
SELECT user_id, 'Tigran M.', 'AM' FROM users WHERE username = 'tigran';

INSERT INTO friendships
SELECT a.user_id, t.user_id, 'accepted'
FROM users a, users t
WHERE a.username = 'anna' AND t.username = 'tigran';


-- 4. TRANSACTION

BEGIN;

WITH new_user AS (
    INSERT INTO users (username, email, password_hash)
    VALUES ('levon', 'levon@mail.am', 'levon_hash')
    RETURNING user_id
)
INSERT INTO profiles
SELECT user_id, 'Levon K.', 'GE' FROM new_user;

COMMIT;

INSERT INTO friendships
SELECT l.user_id, a.user_id, 'pending'
FROM users l, users a
WHERE l.username = 'levon' AND a.username = 'anna';


-- 5. QUERIES

-- Accepted friends
SELECT u.username AS player,
       f.username AS friend
FROM users u
LEFT JOIN friendships fr
ON fr.status = 'accepted'
AND (fr.requester_id = u.user_id OR fr.addressee_id = u.user_id)
LEFT JOIN users f
ON f.user_id = CASE
    WHEN fr.requester_id = u.user_id THEN fr.addressee_id
    ELSE fr.requester_id
END
ORDER BY u.username;


-- Players per country
SELECT country_code, COUNT(*) AS player_count
FROM profiles
GROUP BY country_code;
