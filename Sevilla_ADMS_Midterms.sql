CREATE TABLE users (
    user_id   SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(255) UNIQUE NOT NULL,
    password  TEXT NOT NULL,  -- In production, use hashed passwords!
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE posts (
    post_id   SERIAL PRIMARY KEY,
    user_id   INT REFERENCES users(user_id) ON DELETE CASCADE,
    content   TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE follows (
    follower_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    followed_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    followed_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (follower_id, followed_id)
);

CREATE TABLE likes (
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    post_id INT REFERENCES posts(post_id) ON DELETE CASCADE,
    liked_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, post_id)
);

CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    post_id    INT REFERENCES posts(post_id) ON DELETE CASCADE,
    user_id    INT REFERENCES users(user_id) ON DELETE CASCADE,
    content    TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE PROCEDURE create_user(
    _name     VARCHAR(100),
    _email    VARCHAR(255),
    _password TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO users (name, email, password)
    VALUES (_name, _email, _password);
END;
$$;

CREATE OR REPLACE PROCEDURE create_post(
    _user_id INT,
    _content TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO posts (user_id, content)
    VALUES (_user_id, _content);
END;
$$;

CREATE OR REPLACE PROCEDURE follow_user(
    _follower_id INT,
    _followed_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF _follower_id <> _followed_id THEN
        INSERT INTO follows (follower_id, followed_id)
        VALUES (_follower_id, _followed_id)
        ON CONFLICT DO NOTHING;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE like_post(
    _user_id INT,
    _post_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO likes (user_id, post_id)
    VALUES (_user_id, _post_id)
    ON CONFLICT DO NOTHING;
END;
$$;

CREATE OR REPLACE PROCEDURE add_comment(
    _post_id  INT,
    _user_id  INT,
    _content  TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO comments (post_id, user_id, content)
    VALUES (_post_id, _user_id, _content);
END;
$$;

--Sample Operation
CALL create_user('Alice', 'alice@example.com', 'alicepass');
CALL create_user('Bob', 'bob@example.com', 'bobpass');

SELECT * FROM users;

CALL create_post(1, 'Hello world! This is my first chirp.');

SELECT * FROM posts;

CALL follow_user(2, 1);

CALL like_post(2, 1);

CALL add_comment(1, 2, 'Nice first post, Alice!');

SELECT c.content, u.name AS commenter
FROM comments c
JOIN users u ON c.user_id = u.user_id
WHERE c.post_id = 1;

SELECT 
    p.post_id,
    p.content AS post,
    u.name AS author,
    COUNT(DISTINCT l.user_id) AS like_count,
    COUNT(DISTINCT c.comment_id) AS comment_count
FROM posts p
JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.post_id = 1
GROUP BY p.post_id, p.content, u.name;

