-- =====================================================================
-- queries.sql : CRUD, JOINs, GROUP BY, aggregations  (run after schema.sql)
-- =====================================================================

-- ---------------------------- CRUD ----------------------------------
-- CREATE
INSERT INTO users (username, email) VALUES ('nina', 'nina@example.com') RETURNING id;

-- READ
SELECT id, username, email FROM users WHERE username = 'nina';

-- UPDATE
UPDATE users SET email = 'nina.new@example.com' WHERE username = 'nina';

-- DELETE (cascades to her sessions -> messages -> token_logs if she had any)
DELETE FROM users WHERE username = 'nina';


-- ------------------------- INNER JOINs -------------------------------
-- Q1. Full chat transcript: user -> session -> message (3 tables)
SELECT u.username, s.title, m.role, m.content, m.created_at
FROM users u
INNER JOIN sessions s ON s.user_id    = u.id
INNER JOIN messages m ON m.session_id = s.id
ORDER BY s.id, m.created_at;

-- Q2. Token usage per message, with who/which session (4 tables)
SELECT u.username, s.title, m.id AS message_id, m.role,
       t.prompt_tokens, t.completion_tokens, t.total_tokens
FROM token_logs t
INNER JOIN messages m ON m.id = t.message_id
INNER JOIN sessions s ON s.id = m.session_id
INNER JOIN users    u ON u.id = s.user_id
ORDER BY t.total_tokens DESC;


-- --------------------------- LEFT JOINs ------------------------------
-- Q3. All users, including those with zero sessions (kabir shows 0)
SELECT u.username, COUNT(s.id) AS session_count
FROM users u
LEFT JOIN sessions s ON s.user_id = u.id
GROUP BY u.id, u.username
ORDER BY session_count DESC, u.username;

-- Q4. Anti-join: users who have never started a session
SELECT u.id, u.username
FROM users u
LEFT JOIN sessions s ON s.user_id = u.id
WHERE s.id IS NULL;

-- Q5. Messages that have NO token log (e.g. user prompts)
SELECT m.id, m.session_id, m.role
FROM messages m
LEFT JOIN token_logs t ON t.message_id = m.id
WHERE t.id IS NULL;


-- ---------------- GROUP BY + aggregations + HAVING -------------------
-- Q6. Total tokens per user (LEFT JOINs keep users with no usage; COALESCE -> 0)
SELECT u.username,
       COUNT(DISTINCT s.id)                  AS sessions,
       COUNT(DISTINCT m.id)                  AS messages,
       COALESCE(SUM(t.prompt_tokens), 0)     AS prompt_tokens,
       COALESCE(SUM(t.completion_tokens), 0) AS completion_tokens,
       COALESCE(SUM(t.total_tokens), 0)      AS total_tokens
FROM users u
LEFT JOIN sessions   s ON s.user_id    = u.id
LEFT JOIN messages   m ON m.session_id = s.id
LEFT JOIN token_logs t ON t.message_id = m.id
GROUP BY u.id, u.username
ORDER BY total_tokens DESC;

-- Q7. Per-session stats: message count, avg and max tokens
SELECT s.id, s.title,
       COUNT(DISTINCT m.id)                AS messages,
       ROUND(AVG(t.total_tokens), 1)       AS avg_tokens,
       MAX(t.total_tokens)                 AS max_tokens
FROM sessions s
LEFT JOIN messages   m ON m.session_id = s.id
LEFT JOIN token_logs t ON t.message_id = m.id
GROUP BY s.id, s.title
ORDER BY s.id;

-- Q8. HAVING: users who consumed more than 500 total tokens
SELECT u.username, SUM(t.total_tokens) AS total_tokens
FROM users u
JOIN sessions   s ON s.user_id    = u.id
JOIN messages   m ON m.session_id = s.id
JOIN token_logs t ON t.message_id = m.id
GROUP BY u.username
HAVING SUM(t.total_tokens) > 500;

-- Q9. Usage per model per day (date-range reporting; uses idx_token_logs_logged_at)
SELECT date_trunc('day', t.logged_at)::date AS day,
       t.model,
       COUNT(*)            AS calls,
       SUM(t.total_tokens) AS tokens
FROM token_logs t
WHERE t.logged_at >= now() - INTERVAL '30 days'
GROUP BY day, t.model
ORDER BY day DESC, tokens DESC;

-- Q10. AI-safety angle: flagged messages and who sent them
SELECT u.username, s.title, m.content
FROM messages m
JOIN sessions s ON s.id = m.session_id
JOIN users    u ON u.id = s.user_id
WHERE m.flagged;                      -- served by the partial index


-- ------------------------ verify the indexes -------------------------
EXPLAIN ANALYZE
SELECT * FROM messages WHERE session_id = 1 ORDER BY created_at;
-- On tiny tables Postgres may prefer a seq scan; to see the index used:
-- SET enable_seqscan = off;  (then re-run the EXPLAIN)
