-- B103 Databases & Big Data, reassessment project
-- Harkirat Singh (GH1058393)
--
-- 33 demo queries for linkedin_db, grouped by area. I tried to make
-- each query do one recognisable job (a join, a FILTER aggregate, a
-- window function and so on) instead of cramming everything into a
-- few giant statements. Q4 and Q33 run inside transactions that are
-- rolled back, so re-running this file does not change the seed data.

-- ============================================================== profiles

-- Q1: Profile summary for user 1 (uses v_user_profile)
SELECT user_id, full_name, username, headline, location,
       connection_count, post_count, skills
FROM v_user_profile
WHERE user_id = 1;

-- Q2: Work history timeline for user 1, newest role first
SELECT e.title, c.name AS company, e.employment_type,
       e.start_date, e.end_date, e.is_current, e.location
FROM experiences e
JOIN companies c ON c.company_id = e.company_id
WHERE e.user_id = 1
ORDER BY e.start_date DESC;

-- Q3: Skills listed by user 1, with how many endorsements each has
SELECT sk.name AS skill, us.proficiency,
       count(en.endorser_id) AS endorsements_received
FROM user_skills us
JOIN skills sk ON sk.skill_id = us.skill_id
LEFT JOIN endorsements en
       ON en.endorsee_id = us.user_id AND en.skill_id = us.skill_id
WHERE us.user_id = 1
GROUP BY sk.name, us.proficiency
ORDER BY endorsements_received DESC, sk.name;

-- Q4: INSERT, UPDATE and DELETE inside a transaction, then ROLLBACK
BEGIN;
INSERT INTO users (username, email, password_hash, first_name, last_name, headline)
VALUES ('temp_demo', 'temp@example.com', 'hash_temp', 'Temp', 'Demo', 'before update');
SELECT user_id, username, headline FROM users WHERE username = 'temp_demo';
UPDATE users SET headline = 'after update' WHERE username = 'temp_demo';
SELECT user_id, username, headline FROM users WHERE username = 'temp_demo';
DELETE FROM users WHERE username = 'temp_demo';
ROLLBACK;
SELECT count(*) AS temp_users_left FROM users WHERE username = 'temp_demo';

-- =============================================================== network

-- Q5: Pending connection requests (uses v_pending_connections)
SELECT requester_name, addressee_name, created_at
FROM v_pending_connections
ORDER BY created_at DESC;

-- Q6: Accepted connections for user 1, whoever sent the request
SELECT other_id, u.first_name || ' ' || u.last_name AS other_name, status, responded_at
FROM (
    SELECT addressee_id AS other_id, requester_id AS my_id,
           status, responded_at
    FROM connections
    UNION ALL
    SELECT requester_id, addressee_id, status, responded_at
    FROM connections
) both_ways
JOIN users u ON u.user_id = both_ways.other_id
WHERE both_ways.my_id = 1 AND both_ways.status = 'accepted'
ORDER BY responded_at DESC;

-- Q7: Members connected to both user 1 and user 3
WITH accepted AS (
    SELECT requester_id AS a, addressee_id AS b FROM connections WHERE status = 'accepted'
    UNION ALL
    SELECT addressee_id, requester_id FROM connections WHERE status = 'accepted'
)
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name
FROM accepted mine
JOIN accepted theirs
  ON theirs.a = 3 AND theirs.b = mine.b
JOIN users u ON u.user_id = mine.b
WHERE mine.a = 1
  AND mine.b <> 1 AND mine.b <> 3
ORDER BY full_name;

-- Q8: People You May Know for user 1 (second degree, mutual count)
-- have to leave out people already connected to user 1, and also
-- pairs where a request is pending or was rejected either way
WITH accepted AS (
    SELECT requester_id AS a, addressee_id AS b FROM connections WHERE status = 'accepted'
    UNION ALL
    SELECT addressee_id, requester_id FROM connections WHERE status = 'accepted'
),
direct AS (
    SELECT b AS user_id FROM accepted WHERE a = 1
    UNION SELECT 1
),
excluded AS (
    SELECT addressee_id AS user_id FROM connections
     WHERE requester_id = 1 AND status IN ('pending','rejected')
    UNION
    SELECT requester_id FROM connections
     WHERE addressee_id = 1 AND status IN ('pending','rejected')
)
SELECT cand.user_id,
       cand.first_name || ' ' || cand.last_name AS candidate,
       cand.location,
       count(DISTINCT mid.b) AS mutual_connections
FROM accepted mid
JOIN accepted link ON link.a = mid.b
JOIN users cand ON cand.user_id = link.b
WHERE mid.a = 1
  AND link.b NOT IN (SELECT user_id FROM direct)
  AND link.b NOT IN (SELECT user_id FROM excluded)
GROUP BY cand.user_id, cand.first_name, cand.last_name, cand.location
ORDER BY mutual_connections DESC, candidate
LIMIT 10;

-- Q9: Rank members by accepted-connection count inside each location
SELECT location, full_name, connection_count,
       RANK() OVER (PARTITION BY location ORDER BY connection_count DESC) AS location_rank
FROM v_user_profile
ORDER BY location, location_rank, full_name;

-- Q10: Most followed companies
SELECT c.name AS company, count(cf.user_id) AS followers
FROM companies c
LEFT JOIN company_followers cf ON cf.company_id = c.company_id
GROUP BY c.name
ORDER BY followers DESC, company
LIMIT 6;

-- =============================================================== content

-- Q11: Home feed for user 1 (own posts plus accepted connections)
WITH accepted AS (
    SELECT requester_id AS a, addressee_id AS b FROM connections WHERE status = 'accepted'
    UNION ALL
    SELECT addressee_id, requester_id FROM connections WHERE status = 'accepted'
)
SELECT pe.post_id, pe.author_name, pe.created_at,
       left(pe.content, 90) AS excerpt,
       pe.reaction_count, pe.comment_count
FROM v_post_engagement pe
WHERE pe.author_id = 1
   OR pe.author_id IN (SELECT b FROM accepted WHERE a = 1)
ORDER BY pe.created_at DESC
LIMIT 10;

-- Q12: Reaction breakdown across all posts, using FILTER aggregates
SELECT reaction_type,
       count(*) AS reactions,
       count(*) FILTER (WHERE created_at >= now() - interval '7 days') AS last_7_days
FROM reactions
GROUP BY reaction_type
ORDER BY reactions DESC;

-- Q13: Top original posts from the last 7 days by engagement score
SELECT post_id, author_name, engagement_score,
       reaction_count, comment_count, repost_count,
       left(content, 70) AS excerpt
FROM v_post_engagement
WHERE created_at >= now() - interval '7 days'
  AND NOT is_repost
ORDER BY engagement_score DESC, created_at DESC
LIMIT 5;

-- Q14: Trending hashtags over the last 30 days
SELECT h.name AS hashtag, count(DISTINCT ph.post_id) AS posts_30d
FROM post_hashtags ph
JOIN posts p ON p.post_id = ph.post_id
JOIN hashtags h ON h.hashtag_id = ph.hashtag_id
WHERE p.created_at >= now() - interval '30 days'
GROUP BY h.name
ORDER BY posts_30d DESC, hashtag
LIMIT 8;

-- Q15: Recursive comment thread on post 1
WITH RECURSIVE thread AS (
    SELECT c.comment_id, c.author_id, c.parent_comment_id, c.content,
           c.created_at, 0 AS depth,
           ARRAY[c.comment_id] AS path
    FROM comments c
    WHERE c.post_id = 1 AND c.parent_comment_id IS NULL
    UNION ALL
    SELECT child.comment_id, child.author_id, child.parent_comment_id,
           child.content, child.created_at,
           t.depth + 1, t.path || child.comment_id
    FROM thread t
    JOIN comments child ON child.parent_comment_id = t.comment_id
)
SELECT t.depth,
       repeat('  ', t.depth) ||
         (u.first_name || ' ' || u.last_name) || ': ' || left(t.content, 60) AS comment,
       t.created_at
FROM thread t
JOIN users u ON u.user_id = t.author_id
ORDER BY t.path;

-- Q16: Members who reacted to EVERY post by user 15 (relational division)
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name
FROM users u
WHERE EXISTS (SELECT 1 FROM posts p WHERE p.author_id = 15)
  AND NOT EXISTS (
      SELECT 1 FROM posts p
      WHERE p.author_id = 15
        AND NOT EXISTS (SELECT 1 FROM reactions r
                        WHERE r.post_id = p.post_id AND r.user_id = u.user_id)
  )
ORDER BY u.user_id;

-- Q17: Skills user 1 lists that user 2 does not
SELECT sk.name AS skill_only_user_1_has
FROM user_skills us
JOIN skills sk ON sk.skill_id = us.skill_id
LEFT JOIN user_skills other
       ON other.user_id = 2 AND other.skill_id = us.skill_id
WHERE us.user_id = 1 AND other.user_id IS NULL
ORDER BY sk.name;

-- Q18: Most reposted original posts
SELECT orig.post_id, orig.author_id,
       u.first_name || ' ' || u.last_name AS original_author,
       count(rp.post_id) AS reposts
FROM posts orig
JOIN posts rp ON rp.repost_of_id = orig.post_id
JOIN users u ON u.user_id = orig.author_id
GROUP BY orig.post_id, orig.author_id, u.first_name, u.last_name
ORDER BY reposts DESC, orig.post_id
LIMIT 5;

-- Q19: Full-text search posts containing the word index
SELECT p.post_id,
       u.first_name || ' ' || u.last_name AS author,
       ts_rank(to_tsvector('english', p.content),
               plainto_tsquery('english', 'index')) AS rank_score,
       left(p.content, 80) AS excerpt
FROM posts p
JOIN users u ON u.user_id = p.author_id
WHERE to_tsvector('english', p.content) @@ plainto_tsquery('english', 'index')
ORDER BY rank_score DESC
LIMIT 10;

-- ============================================================= messaging

-- Q20: Inbox for user 1: latest message in each conversation
WITH latest AS (
    SELECT DISTINCT ON (m.conversation_id)
           m.conversation_id, m.sender_id, m.content, m.sent_at, m.read_at
    FROM messages m
    ORDER BY m.conversation_id, m.sent_at DESC
)
SELECT l.conversation_id,
       COALESCE(other_names.names, '') AS other_participants,
       su.first_name || ' ' || su.last_name AS last_sender,
       left(l.content, 60) AS last_message,
       l.sent_at,
       (l.read_at IS NULL AND l.sender_id <> 1) AS unread
FROM latest l
JOIN conversation_participants cp
  ON cp.conversation_id = l.conversation_id AND cp.user_id = 1
JOIN users su ON su.user_id = l.sender_id
LEFT JOIN LATERAL (
    SELECT string_agg(DISTINCT ou.first_name || ' ' || ou.last_name, ', ') AS names
    FROM conversation_participants ocp
    JOIN users ou ON ou.user_id = ocp.user_id
    WHERE ocp.conversation_id = l.conversation_id AND ocp.user_id <> 1
) other_names ON TRUE
ORDER BY l.sent_at DESC;

-- Q21: Unread messages waiting for each member
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name,
       count(*) AS unread_messages
FROM messages m
JOIN conversation_participants cp
  ON cp.conversation_id = m.conversation_id AND cp.user_id <> m.sender_id
JOIN users u ON u.user_id = cp.user_id
WHERE m.read_at IS NULL
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY unread_messages DESC, full_name;

-- Q22: Accepted connections of user 1 with no 1-to-1 conversation yet
WITH accepted AS (
    SELECT requester_id AS a, addressee_id AS b FROM connections WHERE status = 'accepted'
    UNION ALL
    SELECT addressee_id, requester_id FROM connections WHERE status = 'accepted'
)
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name
FROM accepted a
JOIN users u ON u.user_id = a.b
WHERE a.a = 1
  AND NOT EXISTS (
      SELECT 1 FROM conversations c
      WHERE EXISTS (SELECT 1 FROM conversation_participants cp
                    WHERE cp.conversation_id = c.conversation_id AND cp.user_id = 1)
        AND EXISTS (SELECT 1 FROM conversation_participants cp
                    WHERE cp.conversation_id = c.conversation_id AND cp.user_id = a.b)
        AND (SELECT count(*) FROM conversation_participants cp
             WHERE cp.conversation_id = c.conversation_id) = 2
  )
ORDER BY full_name;

-- =================================================================== jobs

-- Q23: Job recommendations for user 1 based on skill overlap
SELECT j.job_id, j.title, c.name AS company,
       count(DISTINCT js.skill_id) AS matching_skills,
       string_agg(DISTINCT sk.name, ', ' ORDER BY sk.name) AS matched_on
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
JOIN job_skills js ON js.job_id = j.job_id
JOIN user_skills us ON us.skill_id = js.skill_id AND us.user_id = 1
JOIN skills sk ON sk.skill_id = js.skill_id
WHERE j.is_active
  AND (j.expires_at IS NULL OR j.expires_at > now())
  AND NOT EXISTS (SELECT 1 FROM job_applications ja
                  WHERE ja.job_id = j.job_id AND ja.user_id = 1)
GROUP BY j.job_id, j.title, c.name
ORDER BY matching_skills DESC, j.title
LIMIT 5;

-- Q24: Application funnel per job (conditional counts with FILTER)
SELECT j.job_id, j.title,
       count(ja.application_id) AS applications,
       count(*) FILTER (WHERE ja.status = 'submitted')    AS submitted,
       count(*) FILTER (WHERE ja.status = 'under_review') AS under_review,
       count(*) FILTER (WHERE ja.status = 'interview')    AS interview,
       count(*) FILTER (WHERE ja.status = 'offered')      AS offered,
       count(*) FILTER (WHERE ja.status = 'rejected')     AS rejected,
       count(*) FILTER (WHERE ja.status = 'withdrawn')    AS withdrawn,
       CASE WHEN count(ja.application_id) = 0 THEN 0
            ELSE round(100.0 * count(*) FILTER (WHERE ja.status = 'offered')
                       / count(ja.application_id), 1)
       END AS offer_rate_pct
FROM jobs j
LEFT JOIN job_applications ja ON ja.job_id = j.job_id
GROUP BY j.job_id, j.title
ORDER BY applications DESC, j.title;

-- Q25: Most demanded skills among active, unexpired jobs
SELECT sk.name AS skill, count(DISTINCT js.job_id) AS active_jobs_needing_it
FROM job_skills js
JOIN skills sk ON sk.skill_id = js.skill_id
JOIN jobs j ON j.job_id = js.job_id
WHERE j.is_active AND (j.expires_at IS NULL OR j.expires_at > now())
GROUP BY sk.name
ORDER BY active_jobs_needing_it DESC, sk.name
LIMIT 10;

-- Q26: Active jobs closing within the next 14 days
SELECT job_id, title, company_name, expires_at,
       EXTRACT(DAY FROM (expires_at - now()))::integer AS days_left
FROM v_active_jobs
WHERE expires_at IS NOT NULL
  AND expires_at <= now() + interval '14 days'
ORDER BY expires_at;

-- Q27: Applicants for the Data Engineer job (job_id 3)
SELECT u.user_id, u.first_name || ' ' || u.last_name AS applicant,
       ja.status, ja.applied_at
FROM job_applications ja
JOIN users u ON u.user_id = ja.user_id
WHERE ja.job_id = 3
ORDER BY ja.applied_at, applicant;

-- ================================================================ groups

-- Q28: Group activity: members, group posts and comments on those posts
SELECT g.group_id, g.name, g.visibility,
       (SELECT count(*) FROM group_members gm WHERE gm.group_id = g.group_id) AS members,
       (SELECT count(*) FROM posts p WHERE p.group_id = g.group_id) AS posts,
       (SELECT count(*) FROM comments cm
        JOIN posts p ON p.post_id = cm.post_id
        WHERE p.group_id = g.group_id) AS comments_on_group_posts
FROM groups g
ORDER BY members DESC, g.name;

-- Q29: Endorsement leaderboard (endorsements received)
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name,
       count(en.endorser_id) AS endorsements_received,
       count(DISTINCT en.skill_id) AS endorsed_skills
FROM users u
LEFT JOIN endorsements en ON en.endorsee_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY endorsements_received DESC, full_name
LIMIT 10;

-- Q30: Monthly sign-ups with a running total (window function)
SELECT date_trunc('month', created_at)::date AS signup_month,
       count(*) AS new_users,
       sum(count(*)) OVER (ORDER BY date_trunc('month', created_at)) AS cumulative_users
FROM users
GROUP BY date_trunc('month', created_at)
ORDER BY signup_month;

-- Q31: Accounts with no profile update in over 180 days
SELECT user_id, first_name || ' ' || last_name AS full_name, updated_at
FROM users
WHERE updated_at < now() - interval '180 days'
ORDER BY updated_at, user_id;

-- Q32: Notification summary per member
SELECT u.user_id, u.first_name || ' ' || u.last_name AS full_name,
       count(n.notification_id) AS total,
       count(*) FILTER (WHERE n.read_at IS NULL) AS unread,
       max(n.created_at) AS latest_notification
FROM users u
LEFT JOIN notifications n ON n.user_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY unread DESC, total DESC
LIMIT 10;

-- Q33: get_or_create_conversation demo (rolled back afterwards)
BEGIN;
SELECT get_or_create_conversation(1, 2) AS existing_conversation;
SELECT get_or_create_conversation(1, 15) AS newly_created_conversation;
ROLLBACK;
SELECT count(*) AS conversations_with_user_15_after_rollback
FROM (
    SELECT c.conversation_id
    FROM conversations c
    WHERE EXISTS (SELECT 1 FROM conversation_participants cp
                  WHERE cp.conversation_id = c.conversation_id AND cp.user_id = 15)
) still_there;
