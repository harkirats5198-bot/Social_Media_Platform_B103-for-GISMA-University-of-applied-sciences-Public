-- B103 Databases & Big Data, reassessment project
-- Harkirat Singh (GH1058393)
--
-- Indexes for linkedin_db. I added these after looking at which
-- columns the queries in 05_queries.sql actually filter or join on,
-- rather than indexing everything. The UNIQUE constraints and
-- PRIMARY KEYs in 01_schema.sql already create some indexes of their
-- own; the ones below are the extra ones I wanted.

-- this one is not just for speed, it is a rule: a pair of members
-- can only have one connection row, whichever way round they sent it
CREATE UNIQUE INDEX uq_connection_pair
    ON connections (LEAST(requester_id, addressee_id),
                    GREATEST(requester_id, addressee_id));

-- profiles
CREATE INDEX idx_users_location   ON users(location);
CREATE INDEX idx_users_created_at ON users(created_at DESC);
CREATE INDEX idx_companies_owner  ON companies(owner_user_id);

CREATE INDEX idx_user_skills_skill ON user_skills(skill_id);
CREATE INDEX idx_endorse_endorser  ON endorsements(endorser_id);
CREATE INDEX idx_endorse_skill     ON endorsements(skill_id);

CREATE INDEX idx_educations_user    ON educations(user_id);
CREATE INDEX idx_experiences_user   ON experiences(user_id);
CREATE INDEX idx_experiences_company ON experiences(company_id);
CREATE INDEX idx_experiences_current ON experiences(user_id) WHERE is_current;

-- network
CREATE INDEX idx_connections_addressee ON connections(addressee_id, status);
CREATE INDEX idx_connections_pending   ON connections(addressee_id)
    WHERE status = 'pending';
CREATE INDEX idx_company_follow_count  ON company_followers(company_id);

-- groups
CREATE INDEX idx_groups_creator    ON groups(created_by);
CREATE INDEX idx_group_members_user ON group_members(user_id);

-- content. the author/created and post/created ones are the two the
-- feed and timeline queries hit constantly
CREATE INDEX idx_posts_author_created ON posts(author_id, created_at DESC);
CREATE INDEX idx_posts_created        ON posts(created_at DESC);
CREATE INDEX idx_posts_group_created  ON posts(group_id, created_at DESC)
    WHERE group_id IS NOT NULL;
CREATE INDEX idx_posts_repost_of      ON posts(repost_of_id)
    WHERE repost_of_id IS NOT NULL;

CREATE INDEX idx_post_media_post     ON post_media(post_id);
CREATE INDEX idx_post_hashtags_tag   ON post_hashtags(hashtag_id);

CREATE INDEX idx_comments_post_created ON comments(post_id, created_at);
CREATE INDEX idx_comments_author       ON comments(author_id);
CREATE INDEX idx_comments_parent       ON comments(parent_comment_id)
    WHERE parent_comment_id IS NOT NULL;

CREATE INDEX idx_reactions_post_type ON reactions(post_id, reaction_type);
CREATE INDEX idx_saved_posts_user    ON saved_posts(user_id, saved_at DESC);

-- full text search on post content, used by Q19
CREATE INDEX idx_posts_content_fts
    ON posts USING GIN (to_tsvector('english', content));

-- messaging
CREATE INDEX idx_participants_user      ON conversation_participants(user_id);
CREATE INDEX idx_messages_convo_sent    ON messages(conversation_id, sent_at DESC);
CREATE INDEX idx_messages_unread        ON messages(conversation_id)
    WHERE read_at IS NULL;
CREATE INDEX idx_messages_sender        ON messages(sender_id);

-- jobs
CREATE INDEX idx_jobs_company_active ON jobs(company_id) WHERE is_active;
CREATE INDEX idx_jobs_expires        ON jobs(expires_at) WHERE is_active;
CREATE INDEX idx_job_skills_skill    ON job_skills(skill_id);
CREATE INDEX idx_applications_user   ON job_applications(user_id);
CREATE INDEX idx_applications_job_status ON job_applications(job_id, status);
CREATE INDEX idx_saved_jobs_job      ON saved_jobs(job_id);

-- notifications (the unread one is partial because most rows get read)
CREATE INDEX idx_notif_user_created ON notifications(user_id, created_at DESC);
CREATE INDEX idx_notif_unread ON notifications(user_id) WHERE read_at IS NULL;
CREATE INDEX idx_notif_related ON notifications(related_user_id);

-- refresh planner statistics now the tables exist (no data yet,
-- but it does no harm and the bigger seed run benefits)
ANALYZE;
