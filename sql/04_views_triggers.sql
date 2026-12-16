-- B103 Databases & Big Data, reassessment project
-- Harkirat Singh (GH1058393)
--
-- Views, one helper function and the triggers for linkedin_db.
-- The seed data (03_seed.sql) has to be loaded before this file,
-- otherwise the notification triggers would add extra rows on top
-- of the notifications that are already in the seed.

-- ----------------------------------------------------------------- views
-- profile in one row: counts plus a comma list of skills
CREATE OR REPLACE VIEW v_user_profile AS
SELECT u.user_id,
       u.first_name || ' ' || u.last_name AS full_name,
       u.username,
       u.headline,
       u.location,
       u.created_at,
       COALESCE(c.connection_count, 0) AS connection_count,
       COALESCE(p.post_count, 0)       AS post_count,
       s.skills
FROM users u
LEFT JOIN (
    SELECT user_id, count(*)::integer AS connection_count
    FROM (
        SELECT requester_id AS user_id FROM connections WHERE status = 'accepted'
        UNION ALL
        SELECT addressee_id AS user_id FROM connections WHERE status = 'accepted'
    ) accepted_pairs
    GROUP BY user_id
) c ON c.user_id = u.user_id
LEFT JOIN (
    SELECT author_id AS user_id, count(*)::integer AS post_count
    FROM posts GROUP BY author_id
) p ON p.user_id = u.user_id
LEFT JOIN (
    SELECT us.user_id, string_agg(sk.name, ', ' ORDER BY sk.name) AS skills
    FROM user_skills us
    JOIN skills sk ON sk.skill_id = us.skill_id
    GROUP BY us.user_id
) s ON s.user_id = u.user_id;

-- engagement per post. counts are worked out here rather than stored
-- on posts, so they cannot drift out of date.
CREATE OR REPLACE VIEW v_post_engagement AS
SELECT p.post_id,
       p.author_id,
       u.first_name || ' ' || u.last_name AS author_name,
       p.group_id,
       g.name AS group_name,
       p.content,
       p.is_repost,
       p.repost_of_id,
       p.created_at,
       count(DISTINCT r.user_id)    AS reaction_count,
       count(DISTINCT cm.comment_id) AS comment_count,
       count(DISTINCT rp.post_id)    AS repost_count,
       (count(DISTINCT r.user_id)
        + 2 * count(DISTINCT cm.comment_id)
        + 3 * count(DISTINCT rp.post_id)) AS engagement_score
FROM posts p
JOIN users u  ON u.user_id = p.author_id
LEFT JOIN groups g ON g.group_id = p.group_id
LEFT JOIN reactions r ON r.post_id = p.post_id
LEFT JOIN comments cm ON cm.post_id = p.post_id
LEFT JOIN posts rp ON rp.repost_of_id = p.post_id
GROUP BY p.post_id, p.author_id, u.first_name, u.last_name,
         p.group_id, g.name, p.content, p.is_repost, p.repost_of_id, p.created_at;

CREATE OR REPLACE VIEW v_active_jobs AS
SELECT j.job_id,
       j.title,
       c.name AS company_name,
       j.location,
       j.workplace_type,
       j.employment_type,
       j.salary_min,
       j.salary_max,
       j.posted_at,
       j.expires_at,
       count(DISTINCT ja.application_id) AS application_count,
       string_agg(DISTINCT sk.name, ', ' ORDER BY sk.name) AS required_skills
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
LEFT JOIN job_applications ja ON ja.job_id = j.job_id
LEFT JOIN job_skills js ON js.job_id = j.job_id
LEFT JOIN skills sk ON sk.skill_id = js.skill_id
WHERE j.is_active
  AND (j.expires_at IS NULL OR j.expires_at > now())
GROUP BY j.job_id, j.title, c.name, j.location, j.workplace_type,
         j.employment_type, j.salary_min, j.salary_max, j.posted_at, j.expires_at;

CREATE OR REPLACE VIEW v_pending_connections AS
SELECT cn.requester_id,
       ru.first_name || ' ' || ru.last_name AS requester_name,
       cn.addressee_id,
       au.first_name || ' ' || au.last_name AS addressee_name,
       cn.created_at
FROM connections cn
JOIN users ru ON ru.user_id = cn.requester_id
JOIN users au ON au.user_id = cn.addressee_id
WHERE cn.status = 'pending';


-- ------------------------------------------------------------ helper fn
-- find the existing 1-to-1 conversation for two members, or make a
-- new one and add both of them. Q33 calls this inside a transaction
-- that gets rolled back.
CREATE OR REPLACE FUNCTION get_or_create_conversation(p_user_a INTEGER, p_user_b INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_conversation_id INTEGER;
BEGIN
    IF p_user_a = p_user_b THEN
        RAISE EXCEPTION 'need two different users' USING ERRCODE = 'check_violation';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_a)
       OR NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_b) THEN
        RAISE EXCEPTION 'one of those users does not exist' USING ERRCODE = 'foreign_key_violation';
    END IF;

    SELECT c.conversation_id
    INTO v_conversation_id
    FROM conversations c
    WHERE EXISTS (SELECT 1 FROM conversation_participants cp
                  WHERE cp.conversation_id = c.conversation_id AND cp.user_id = p_user_a)
      AND EXISTS (SELECT 1 FROM conversation_participants cp
                  WHERE cp.conversation_id = c.conversation_id AND cp.user_id = p_user_b)
      AND NOT EXISTS (SELECT 1 FROM conversation_participants cp
                      WHERE cp.conversation_id = c.conversation_id
                        AND cp.user_id NOT IN (p_user_a, p_user_b))
    LIMIT 1;

    IF v_conversation_id IS NOT NULL THEN
        RETURN v_conversation_id;
    END IF;

    INSERT INTO conversations DEFAULT VALUES RETURNING conversation_id INTO v_conversation_id;
    INSERT INTO conversation_participants (conversation_id, user_id) VALUES
        (v_conversation_id, p_user_a),
        (v_conversation_id, p_user_b);
    RETURN v_conversation_id;
END;
$$;


-- -------------------------------------------------------------- triggers
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_posts_updated
BEFORE UPDATE ON posts
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_comments_updated
BEFORE UPDATE ON comments
FOR EACH ROW EXECUTE FUNCTION set_updated_at();


CREATE OR REPLACE FUNCTION notify_on_reaction()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_author_id INTEGER;
    v_actor_name TEXT;
BEGIN
    SELECT author_id INTO v_author_id FROM posts WHERE post_id = NEW.post_id;
    SELECT first_name || ' ' || last_name INTO v_actor_name FROM users WHERE user_id = NEW.user_id;
    -- do not notify somebody about their own reaction
    IF v_author_id IS NOT NULL AND v_author_id <> NEW.user_id THEN
        INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
        VALUES (v_author_id, NEW.user_id, 'post_reaction', 'post', NEW.post_id,
                v_actor_name || ' reacted to your post.');
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_reaction_notify
AFTER INSERT ON reactions
FOR EACH ROW EXECUTE FUNCTION notify_on_reaction();


CREATE OR REPLACE FUNCTION notify_on_comment()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_post_author INTEGER;
    v_parent_author INTEGER;
    v_actor_name TEXT;
BEGIN
    SELECT author_id INTO v_post_author FROM posts WHERE post_id = NEW.post_id;
    SELECT first_name || ' ' || last_name INTO v_actor_name FROM users WHERE user_id = NEW.author_id;

    IF NEW.parent_comment_id IS NOT NULL THEN
        SELECT author_id INTO v_parent_author FROM comments WHERE comment_id = NEW.parent_comment_id;
        IF v_parent_author IS NOT NULL AND v_parent_author <> NEW.author_id THEN
            INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
            VALUES (v_parent_author, NEW.author_id, 'comment_reply', 'comment', NEW.comment_id,
                    v_actor_name || ' replied to your comment.');
        END IF;
    END IF;

    -- the post author gets a separate note, unless they are the
    -- same person as the parent comment author dealt with above
    IF v_post_author IS NOT NULL
       AND v_post_author <> NEW.author_id
       AND v_post_author IS DISTINCT FROM v_parent_author THEN
        INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
        VALUES (v_post_author, NEW.author_id, 'post_comment', 'post', NEW.post_id,
                v_actor_name || ' commented on your post.');
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_comment_notify
AFTER INSERT ON comments
FOR EACH ROW EXECUTE FUNCTION notify_on_comment();


CREATE OR REPLACE FUNCTION notify_on_connection_request()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_actor_name TEXT;
BEGIN
    IF NEW.status <> 'pending' THEN
        RETURN NEW;
    END IF;
    SELECT first_name || ' ' || last_name INTO v_actor_name FROM users WHERE user_id = NEW.requester_id;
    INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
    VALUES (NEW.addressee_id, NEW.requester_id, 'connection_request', 'connection', NEW.requester_id,
            v_actor_name || ' sent you a connection request.');
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_connection_request_notify
AFTER INSERT ON connections
FOR EACH ROW EXECUTE FUNCTION notify_on_connection_request();


CREATE OR REPLACE FUNCTION notify_on_connection_accept()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_actor_name TEXT;
BEGIN
    IF OLD.status = 'accepted' OR NEW.status <> 'accepted' THEN
        RETURN NEW;
    END IF;
    SELECT first_name || ' ' || last_name INTO v_actor_name FROM users WHERE user_id = NEW.addressee_id;
    INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
    VALUES (NEW.requester_id, NEW.addressee_id, 'connection_accepted', 'connection', NEW.addressee_id,
            v_actor_name || ' accepted your connection request.');
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_connection_accept_notify
AFTER UPDATE OF status ON connections
FOR EACH ROW EXECUTE FUNCTION notify_on_connection_accept();


CREATE OR REPLACE FUNCTION notify_on_application_update()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_job_title TEXT;
BEGIN
    IF OLD.status = NEW.status THEN
        RETURN NEW;
    END IF;
    SELECT title INTO v_job_title FROM jobs WHERE job_id = NEW.job_id;
    INSERT INTO notifications (user_id, related_user_id, type, entity_type, entity_id, message)
    VALUES (NEW.user_id, NULL, 'job_application', 'job_application', NEW.application_id,
            'Your application for "'
            || COALESCE(v_job_title, 'that role')
            || '" is now ' || NEW.status::text || '.');
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_application_notify
AFTER UPDATE OF status ON job_applications
FOR EACH ROW EXECUTE FUNCTION notify_on_application_update();
