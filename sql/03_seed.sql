-- B103 Databases & Big Data, reassessment project
-- Harkirat Singh (GH1058393)
--
-- Sample data for linkedin_db.
-- All names and companies here are made up for the demo. I wrote the
-- first rows of each table by hand so the examples in the report read
-- sensibly, then used generate_series inside SQL to bulk up posts,
-- comments, reactions and messages so the aggregate queries have
-- something to chew on. Times are mostly now() minus an interval, so
-- the "last 7 days" type queries still work whenever this is re-run.

-- ---------------------------------------------------------------- users
INSERT INTO users
    (user_id, username, email, password_hash, first_name, last_name, headline, about, location, created_at, updated_at)
VALUES
    (1,  'aisha_k',   'aisha@example.com',   'hash_aisha',   'Aisha',   'Khan',    'Senior Data Engineer | PostgreSQL', 'Works on pipelines and query tuning.', 'London',    now() - interval '420 days', now() - interval '2 days'),
    (2,  'robert_m',  'robert@example.com',  'hash_robert',  'Robert',  'Miller',  'Staff Engineer | Databases',        'Backend and storage systems.',        'Berlin',    now() - interval '400 days', now() - interval '1 day'),
    (3,  'chen_w',    'chen@example.com',    'hash_chen',    'Wen',     'Chen',    'Data Architect',                    'Models first, code second.',          'Toronto',   now() - interval '360 days', now() - interval '3 days'),
    (4,  'priya_s',   'priya@example.com',   'hash_priya',   'Priya',   'Sharma',  'Finance Analyst | SQL and Excel',   'Reporting for a bank.',               'London',    now() - interval '330 days', now() - interval '5 days'),
    (5,  'lukas_b',   'lukas@example.com',   'hash_lukas',   'Lukas',   'Braun',   'Machine Learning Engineer',         'Recommendations and ranking.',        'Amsterdam', now() - interval '300 days', now() - interval '2 days'),
    (6,  'mia_t',     'mia@example.com',     'hash_mia',     'Mia',     'Tanaka',  'DevOps Engineer | AWS and Docker',  'Infrastructure as code.',             'Sydney',    now() - interval '280 days', now() - interval '4 days'),
    (7,  'sofia_r',   'sofia@example.com',   'hash_sofia',   'Sofia',   'Rossi',   'Product Designer',                  'Design systems and research.',        'Milan',     now() - interval '250 days', now() - interval '6 days'),
    (8,  'david_o',   'david@example.com',   'hash_david',   'David',   'Osei',    'Data Analyst',                    'Dashboards and data contracts.',      'London',    now() - interval '210 days', now() - interval '3 days'),
    (9,  'ines_c',    'ines@example.com',    'hash_ines',    'Inês',    'Costa',   'NLP Engineer',                      'Text models for support tickets.',    'Lisbon',    now() - interval '180 days', now() - interval '2 days'),
    (10, 'tom_h',     'tom@example.com',     'hash_tom',     'Tom',     'Walker',  'Engineering Manager',               'Running a platform team.',            'London',    now() - interval '150 days', now() - interval '7 days'),
    (11, 'julia_f',   'julia@example.com',   'hash_julia',   'Julia',   'Fischer', 'Frontend Developer | JavaScript',   'Interfaces and accessibility.',       'Berlin',    now() - interval '120 days', now() - interval '4 days'),
    (12, 'sam_n',     'sam@example.com',     'hash_sam',     'Sam',     'Novak',   'Junior Analyst',                    'Learning SQL on the job.',            'Toronto',   now() - interval '90 days',  now() - interval '9 days'),
    (13, 'nora_l',    'nora@example.com',    'hash_nora',    'Nora',    'Lind',    'Site Reliability Engineer',         'Postgres operator, on-call survivor.', 'Stockholm', now() - interval '60 days',  now() - interval '1 day'),
    (14, 'old_acct',  'old@example.com',     'hash_old',     'Owen',    'Price',   'Former member',                     'Account left inactive on purpose.',   'London',    now() - interval '390 days', now() - interval '300 days'),
    (15, 'quiet_one', 'quiet@example.com',   'hash_quiet',   'Ruth',    'Vega',    'Researcher',                      'Occasional poster, rarely comments.', 'Madrid',    now() - interval '45 days',  now() - interval '200 days');

-- ------------------------------------------------------------- companies
INSERT INTO companies (company_id, name, industry, website, size_range, description, owner_user_id, created_at) VALUES
    (1, 'NovaTech Solutions', 'Software',       'https://novatech.example.com', '201-500',   'Data platform consultancy.', 2,  now() - interval '380 days'),
    (2, 'BrightAI Labs',      'AI',             'https://brightai.example.com', '51-200',    'Applied machine learning.',  5,  now() - interval '290 days'),
    (3, 'FinEdge Bank',       'Finance',        'https://finedge.example.com',  '1001-5000', 'Retail banking.',            4,  now() - interval '340 days'),
    (4, 'CloudWorks',         'Cloud services', 'https://cloudworks.example.com','501-1000', 'Hosting and DevOps.',        6,  now() - interval '260 days'),
    (5, 'DataForge',          'Consulting',     'https://dataforge.example.com', '11-50',    'Small analytics team.',      3,  now() - interval '310 days'),
    (6, 'HealthGrid',         'Healthcare IT',  'https://healthgrid.example.com','51-200',   'Hospital systems.',          9,  now() - interval '170 days');

-- ---------------------------------------------------------------- skills
INSERT INTO skills (skill_id, name) VALUES
    (1, 'SQL'), (2, 'PostgreSQL'), (3, 'Python'), (4, 'Data Modeling'),
    (5, 'AWS'), (6, 'Machine Learning'), (7, 'JavaScript'), (8, 'Docker'),
    (9, 'Excel'), (10, 'Communication'), (11, 'Project Management'), (12, 'UI Design');

INSERT INTO user_skills (user_id, skill_id, proficiency) VALUES
    (1,1,5),(1,2,4),(1,4,4),(1,3,3),(1,5,3),
    (2,1,5),(2,2,5),(2,4,5),(2,8,3),
    (3,1,4),(3,4,5),(3,3,4),(3,5,4),
    (4,9,5),(4,1,3),(4,10,4),(4,11,3),
    (5,3,5),(5,6,5),(5,1,4),(5,5,3),
    (6,7,5),(6,8,4),(6,5,4),(6,2,3),
    (7,12,5),(7,10,4),(7,9,3),
    (8,4,4),(8,1,4),(8,9,4),
    (9,6,4),(9,3,4),(9,4,3),
    (10,11,5),(10,10,5),
    (11,7,4),(11,12,3),
    (12,1,3),(12,9,3),
    (13,2,4),(13,8,5),
    (14,1,2),
    (15,9,2);

INSERT INTO endorsements (endorsee_id, skill_id, endorser_id, created_at) VALUES
    (1,1,2, now() - interval '20 days'), (1,1,3, now() - interval '15 days'),
    (1,2,6, now() - interval '10 days'), (1,4,2, now() - interval '8 days'),
    (2,1,1, now() - interval '18 days'), (2,2,1, now() - interval '12 days'),
    (2,4,3, now() - interval '9 days'),
    (3,4,1, now() - interval '22 days'), (3,4,2, now() - interval '11 days'),
    (3,1,5, now() - interval '6 days'),
    (5,3,1, now() - interval '14 days'), (5,6,3, now() - interval '7 days'),
    (5,6,9, now() - interval '5 days'),
    (6,8,13, now() - interval '13 days'), (6,7,11, now() - interval '4 days'),
    (7,12,10, now() - interval '16 days'), (7,10,4, now() - interval '3 days'),
    (4,1,8, now() - interval '19 days'), (4,9,1, now() - interval '2 days'),
    (8,4,3, now() - interval '17 days'),
    (9,6,5, now() - interval '21 days'),
    (10,11,4, now() - interval '25 days');

-- keep the convenience count on user_skills in step with the rows above
UPDATE user_skills us
SET endorsed_count = (SELECT count(*) FROM endorsements e
                      WHERE e.endorsee_id = us.user_id AND e.skill_id = us.skill_id);

-- ------------------------------------------------------- education / jobs
INSERT INTO educations (education_id, user_id, institution, degree, field_of_study, start_year, end_year, grade) VALUES
    (1, 1, 'University of London', 'BSc', 'Computer Science', 2014, 2017, 'First'),
    (2, 1, 'Open University', 'MSc', 'Data Science', 2019, 2021, 'Merit'),
    (3, 2, 'TU Berlin', 'Diplom', 'Informatik', 2010, 2015, NULL),
    (4, 3, 'University of Toronto', 'MSc', 'Statistics', 2016, 2018, 'A'),
    (5, 4, 'Delhi University', 'BCom', 'Commerce', 2015, 2018, 'First'),
    (6, 5, 'TU Munich', 'MSc', 'Machine Learning', 2018, 2020, 'A'),
    (7, 6, 'University of Sydney', 'BSc', 'Information Systems', 2017, 2020, NULL),
    (8, 7, 'Politecnico di Milano', 'BSc', 'Design', 2016, 2019, '110'),
    (9, 8, 'University of Ghana', 'BSc', 'Mathematics', 2018, 2021, 'Second upper'),
    (10, 9, 'University of Lisbon', 'MSc', 'Natural Language Processing', 2019, 2021, 'A'),
    (11, 10, 'University of Manchester', 'MEng', 'Software Engineering', 2012, 2016, NULL),
    (12, 11, 'Hochschule Berlin', 'BSc', 'Media Informatics', 2019, 2022, NULL),
    (13, 12, 'York University', 'BA', 'Economics', 2021, 2024, NULL),
    (14, 13, 'KTH Stockholm', 'MSc', 'Reliability Engineering', 2017, 2019, NULL),
    (15, 15, 'Universidad Complutense', 'PhD', 'Linguistics', 2015, 2019, NULL);

INSERT INTO experiences
    (experience_id, user_id, company_id, title, employment_type, location, start_date, end_date, is_current, description)
VALUES
    (1, 1, 1, 'Senior Data Engineer', 'full_time', 'London', '2022-03-01', NULL, TRUE, 'Pipeline work and indexing reviews.'),
    (2, 1, 5, 'Data Engineer', 'full_time', 'London', '2020-01-15', '2022-02-28', FALSE, 'First data role.'),
    (3, 2, 1, 'Staff Engineer', 'full_time', 'Berlin', '2021-06-01', NULL, TRUE, 'Storage team lead.'),
    (4, 2, 4, 'Backend Engineer', 'full_time', 'Berlin', '2018-04-01', '2021-05-31', FALSE, NULL),
    (5, 3, 5, 'Data Architect', 'full_time', 'Toronto', '2020-09-01', NULL, TRUE, 'Warehouse modelling.'),
    (6, 4, 3, 'Finance Analyst', 'full_time', 'London', '2019-02-01', NULL, TRUE, 'Regulatory reporting.'),
    (7, 5, 2, 'Machine Learning Engineer', 'full_time', 'Amsterdam', '2021-01-01', NULL, TRUE, 'Ranking models in production.'),
    (8, 6, 4, 'DevOps Engineer', 'full_time', 'Sydney', '2020-07-01', NULL, TRUE, 'Kubernetes and postgres operations.'),
    (9, 7, 6, 'Product Designer', 'contract', 'Milan', '2023-02-01', NULL, TRUE, 'Design system work.'),
    (10, 8, 1, 'Data Analyst', 'full_time', 'London', '2022-11-01', NULL, TRUE, 'Client dashboards.'),
    (11, 9, 2, 'NLP Engineer', 'full_time', 'Lisbon', '2022-05-01', NULL, TRUE, 'Ticket classification.'),
    (12, 10, 1, 'Engineering Manager', 'full_time', 'London', '2020-03-01', NULL, TRUE, 'Platform team of eight.'),
    (13, 11, 4, 'Frontend Developer', 'part_time', 'Berlin', '2023-01-01', NULL, TRUE, 'Product UI.'),
    (14, 12, 3, 'Junior Analyst', 'internship', 'Toronto', '2024-06-01', '2024-12-31', FALSE, 'Internship converted to junior role.'),
    (15, 13, 4, 'Site Reliability Engineer', 'full_time', 'Stockholm', '2023-08-01', NULL, TRUE, 'On-call for postgres fleets.'),
    (16, 15, 5, 'Researcher', 'freelance', 'Madrid', '2024-01-01', NULL, TRUE, 'Occasional consulting.');

-- --------------------------------------------------------------- network
-- user 1 is accepted with 2,3,4,5,6,8. 1->7 is still pending and
-- 15->1 was rejected, which matters for Q8 (People You May Know).
INSERT INTO connections (requester_id, addressee_id, status, created_at, responded_at) VALUES
    (1,2,'accepted', now() - interval '300 days', now() - interval '298 days'),
    (1,3,'accepted', now() - interval '290 days', now() - interval '288 days'),
    (1,4,'accepted', now() - interval '260 days', now() - interval '259 days'),
    (5,1,'accepted', now() - interval '240 days', now() - interval '238 days'),
    (1,6,'accepted', now() - interval '230 days', now() - interval '230 days'),
    (1,8,'accepted', now() - interval '200 days', now() - interval '199 days'),
    (2,3,'accepted', now() - interval '270 days', now() - interval '269 days'),
    (2,6,'accepted', now() - interval '220 days', now() - interval '219 days'),
    (2,13,'accepted', now() - interval '55 days',  now() - interval '54 days'),
    (3,5,'accepted', now() - interval '210 days', now() - interval '208 days'),
    (3,8,'accepted', now() - interval '190 days', now() - interval '189 days'),
    (4,10,'accepted', now() - interval '140 days', now() - interval '139 days'),
    (5,9,'accepted', now() - interval '170 days', now() - interval '169 days'),
    (6,11,'accepted', now() - interval '110 days', now() - interval '109 days'),
    (7,10,'accepted', now() - interval '130 days', now() - interval '129 days'),
    (7,8,'accepted', now() - interval '120 days',  now() - interval '119 days'),
    (8,9,'accepted', now() - interval '160 days',  now() - interval '158 days'),
    (9,12,'accepted', now() - interval '80 days',   now() - interval '79 days'),
    (2,7,'accepted', now() - interval '180 days',  now() - interval '179 days'),
    (3,7,'accepted', now() - interval '175 days',  now() - interval '174 days'),
    (3,9,'accepted', now() - interval '165 days',  now() - interval '164 days'),
    (4,7,'accepted', now() - interval '100 days',  now() - interval '99 days'),
    (5,12,'accepted', now() - interval '70 days',  now() - interval '69 days'),
    (6,13,'accepted', now() - interval '50 days',  now() - interval '49 days'),
    (9,15,'accepted', now() - interval '40 days',  now() - interval '39 days'),
    (1,7,'pending',  now() - interval '6 days',  NULL),
    (14,1,'pending', now() - interval '20 days', NULL),
    (10,2,'pending', now() - interval '3 days',  NULL),
    (15,1,'rejected', now() - interval '30 days', now() - interval '29 days'),
    (11,5,'rejected', now() - interval '90 days', now() - interval '88 days'),
    (12,6,'withdrawn', now() - interval '15 days', NULL);

INSERT INTO company_followers (user_id, company_id, followed_at) VALUES
    (1,1, now() - interval '100 days'), (1,2, now() - interval '80 days'),
    (2,1, now() - interval '90 days'), (3,5, now() - interval '70 days'),
    (4,3, now() - interval '60 days'), (5,2, now() - interval '50 days'),
    (6,4, now() - interval '55 days'), (7,6, now() - interval '40 days'),
    (8,1, now() - interval '45 days'), (9,2, now() - interval '35 days'),
    (12,3, now() - interval '25 days'), (13,4, now() - interval '20 days');

-- ---------------------------------------------------------------- groups
INSERT INTO groups (group_id, name, description, visibility, created_by, created_at) VALUES
    (1, 'PostgreSQL Practitioners', 'Indexing, tuning and war stories.', 'public', 2, now() - interval '200 days'),
    (2, 'Data Engineering Careers', 'Roles, interviews and portfolios.', 'public', 3, now() - interval '180 days'),
    (3, 'Remote Work Club', 'Small private group about remote work.', 'private', 10, now() - interval '120 days'),
    (4, 'Design Systems', 'Tokens, components and documentation.', 'public', 7, now() - interval '140 days');

INSERT INTO group_members (group_id, user_id, role, joined_at) VALUES
    (1,2,'owner', now() - interval '200 days'), (1,1,'admin', now() - interval '190 days'),
    (1,3,'member', now() - interval '185 days'), (1,6,'member', now() - interval '170 days'),
    (1,13,'member', now() - interval '55 days'),
    (2,3,'owner', now() - interval '180 days'), (2,1,'member', now() - interval '175 days'),
    (2,5,'member', now() - interval '160 days'), (2,8,'member', now() - interval '150 days'),
    (2,9,'member', now() - interval '140 days'), (2,12,'member', now() - interval '80 days'),
    (3,10,'owner', now() - interval '120 days'), (3,4,'member', now() - interval '110 days'),
    (3,11,'member', now() - interval '100 days'), (3,7,'member', now() - interval '95 days'),
    (4,7,'owner', now() - interval '140 days'), (4,11,'member', now() - interval '130 days'),
    (4,10,'member', now() - interval '125 days'), (4,2,'member', now() - interval '115 days');

-- --------------------------------------------------------------- content
INSERT INTO hashtags (hashtag_id, name) VALUES
    (1,'#sql'), (2,'#postgres'), (3,'#careers'), (4,'#data'),
    (5,'#cloud'), (6,'#remote'), (7,'#design'), (8,'#machinelearning');

-- the first ten posts are hand written so the report examples make sense
INSERT INTO posts (post_id, author_id, group_id, content, repost_of_id, is_repost, created_at, updated_at) VALUES
    (1, 2, NULL, 'A partial index on posts(content) is not enough, you need a GIN index for full text search. Wrote up what we measured on the staging box.', NULL, FALSE, now() - interval '2 days', now() - interval '2 days'),
    (2, 3, NULL, 'Data modelling tip: if a column needs a CHECK that mentions two other columns, that is usually a sign the table wants splitting.', NULL, FALSE, now() - interval '1 day', now() - interval '1 day'),
    (3, 1, NULL, 'Window functions finally clicked for me once I stopped thinking row by row. RANK over a partition is just sorting inside each group separately.', NULL, FALSE, now() - interval '3 days', now() - interval '3 days'),
    (4, 5, NULL, 'We moved a ranking model to nightly batch jobs. Simpler to debug, and the dashboard lag was acceptable.', NULL, FALSE, now() - interval '5 days', now() - interval '5 days'),
    (5, 6, 1, 'Shared notes from our postgres session: connection pooling first, fancy indexes second.', NULL, FALSE, now() - interval '2 days', now() - interval '2 days'),
    (6, 4, NULL, 'A closing checklist for month end reporting that has saved me more than once.', NULL, FALSE, now() - interval '6 days', now() - interval '6 days'),
    (7, 7, 4, 'Design tokens defined once in a spreadsheet, then generated into code. Less drift between design and build.', NULL, FALSE, now() - interval '3 days', now() - interval '3 days'),
    (8, 1, NULL, 'Sharing this again because the index advice below is still the best short explanation I have read.', 1, TRUE, now() - interval '1 day', now() - interval '1 day'),
    (9, 9, NULL, 'Small language models are fine for ticket triage, but only with an audit sample every week.', NULL, FALSE, now() - interval '4 days', now() - interval '4 days'),
    (10, 8, NULL, 'Data contracts helped more than another dashboard format argument.', NULL, FALSE, now() - interval '2 days', now() - interval '2 days');

-- bulk posts, deterministic pattern (author and date roll forward)
INSERT INTO posts (post_id, author_id, group_id, content, repost_of_id, is_repost, created_at, updated_at)
SELECT n,
       ((n * 4) % 15) + 1,
       CASE WHEN n % 10 = 0 THEN ((n % 4) + 1)
            WHEN n % 10 = 5 THEN 2
            ELSE NULL END,
       (ARRAY[
          'Notes on sql indexing for junior analysts, with examples.',
          'Lessons from a data migration that ran over one weekend.',
          'Career notes: portfolio projects that actually helped in interviews.',
          'Cloud costs down after moving two jobs to hourly batch runs.',
          'Remote team tips for staying close to production data.',
          'Machine learning models need boring data pipelines first.'
       ])[1 + (n % 6)],
       CASE WHEN n % 12 = 0 THEN n - 5 ELSE NULL END,
       (n % 12 = 0),
       now() - ((n % 28)::text || ' days')::interval - ((n % 12)::text || ' hours')::interval,
       now() - ((n % 28)::text || ' days')::interval - ((n % 12)::text || ' hours')::interval
FROM generate_series(11, 60) AS n
ON CONFLICT (post_id) DO NOTHING;

INSERT INTO post_media (media_id, post_id, media_type, url, position) VALUES
    (1, 1, 'image', 'https://example.com/index-chart.png', 1),
    (2, 3, 'document', 'https://example.com/window-functions.pdf', 1),
    (3, 5, 'link', 'https://example.com/postgres-notes', 1),
    (4, 7, 'image', 'https://example.com/design-tokens.png', 1),
    (5, 7, 'image', 'https://example.com/design-tokens-2.png', 2);

INSERT INTO post_hashtags (post_id, hashtag_id) VALUES
    (1,1),(1,2),(2,4),(3,1),(4,8),(5,2),(6,1),(7,7),(8,2),(9,8),(10,4);

INSERT INTO post_hashtags (post_id, hashtag_id)
SELECT DISTINCT p.post_id,
       CASE WHEN k = 0 THEN ((p.post_id - 1) % 8) + 1
            ELSE ((p.post_id + 2) % 8) + 1 END
FROM posts p CROSS JOIN generate_series(0,1) AS k
WHERE p.post_id > 10
ON CONFLICT (post_id, hashtag_id) DO NOTHING;

-- a short hand written thread on post 1 first, because Q15 uses it
INSERT INTO comments (comment_id, post_id, author_id, parent_comment_id, content, created_at, updated_at) VALUES
    (1, 1, 3, NULL, 'We tried the same thing and the planner finally behaved once the expression matched exactly.', now() - interval '2 days', now() - interval '2 days'),
    (2, 1, 1, 1, 'That exact match point is the bit people miss. Worth adding to the write up.', now() - interval '2 days', now() - interval '2 days'),
    (3, 1, 5, NULL, 'How big was the table when you measured this?', now() - interval '1 day', now() - interval '1 day'),
    (4, 1, 2, 3, 'About fifty million rows, nightly batch window. Numbers in the linked notes.', now() - interval '1 day', now() - interval '1 day'),
    (5, 1, 6, NULL, 'Containers make this easier to rehearse before production.', now() - interval '12 hours', now() - interval '12 hours');

INSERT INTO comments (comment_id, post_id, author_id, parent_comment_id, content, created_at, updated_at)
SELECT n,
       ((n * 11) % 60) + 1,
       ((n * 5) % 15) + 1,
       CASE WHEN n % 4 = 0 THEN n - 2 ELSE NULL END,
       (ARRAY[
          'Agree with this, we saw the same after the index change.',
          'Good summary, sharing with our junior analysts.',
          'We measured something similar on a smaller table.',
          'The migration notes are useful, thanks for posting.',
          'Short version: boring pipelines first, fancy models later.'
       ])[1 + (n % 5)],
       now() - ((n % 20)::text || ' days')::interval - ((n % 10)::text || ' hours')::interval,
       now() - ((n % 20)::text || ' days')::interval - ((n % 10)::text || ' hours')::interval
FROM generate_series(6, 125) AS n
ON CONFLICT (comment_id) DO NOTHING;

INSERT INTO reactions (user_id, post_id, reaction_type, created_at)
SELECT ((n * 7) % 15) + 1,
       ((n * 13 + (n / 20) * 7) % 60) + 1,
       (ARRAY['like','celebrate','support','love','insightful','funny']::reaction_type[])[1 + (n % 6)],
       now() - ((n % 25)::text || ' days')::interval
FROM generate_series(1, 260) AS n
ON CONFLICT (user_id, post_id) DO NOTHING;

-- make sure users 2 and 3 have reacted to every post by user 15,
-- which is the relational division example in Q16
INSERT INTO reactions (user_id, post_id, reaction_type, created_at)
SELECT u.user_id, p.post_id, 'insightful', now() - interval '2 days'
FROM (VALUES (2),(3)) AS u(user_id)
JOIN posts p ON p.author_id = 15
ON CONFLICT (user_id, post_id) DO NOTHING;

INSERT INTO saved_posts (user_id, post_id, saved_at)
SELECT ((n * 3) % 15) + 1, ((n * 7) % 60) + 1, now() - ((n % 20)::text || ' days')::interval
FROM generate_series(1, 40) AS n
ON CONFLICT (user_id, post_id) DO NOTHING;

-- -------------------------------------------------------------- messaging
INSERT INTO conversations (conversation_id, created_at) VALUES
    (1, now() - interval '90 days'), (2, now() - interval '85 days'),
    (3, now() - interval '75 days'), (4, now() - interval '70 days'),
    (5, now() - interval '60 days'), (6, now() - interval '50 days'),
    (7, now() - interval '30 days'), (8, now() - interval '25 days');

INSERT INTO conversation_participants (conversation_id, user_id, role, joined_at) VALUES
    (1,1,'member', now() - interval '90 days'), (1,2,'member', now() - interval '90 days'),
    (2,1,'member', now() - interval '85 days'), (2,3,'member', now() - interval '85 days'),
    (3,1,'member', now() - interval '75 days'), (3,4,'member', now() - interval '75 days'),
    (4,2,'member', now() - interval '70 days'), (4,3,'member', now() - interval '70 days'),
    (5,5,'member', now() - interval '60 days'), (5,6,'member', now() - interval '60 days'),
    (6,1,'member', now() - interval '50 days'), (6,5,'member', now() - interval '50 days'),
    (7,1,'admin', now() - interval '30 days'), (7,2,'member', now() - interval '30 days'),
    (7,3,'member', now() - interval '29 days'), (7,5,'member', now() - interval '28 days'),
    (8,4,'admin', now() - interval '25 days'), (8,6,'member', now() - interval '25 days'),
    (8,7,'member', now() - interval '24 days'), (8,8,'member', now() - interval '24 days');

INSERT INTO messages (message_id, conversation_id, sender_id, content, sent_at, read_at) VALUES
    (1, 1, 1, 'Hi Robert, did the index change land?', now() - interval '10 days', now() - interval '10 days' + interval '1 hour'),
    (2, 1, 2, 'Yes, staging looks much better now.', now() - interval '10 days' + interval '2 hours', now() - interval '10 days' + interval '3 hours'),
    (3, 2, 3, 'Can you look at the modelling note I posted?', now() - interval '8 days', now() - interval '8 days' + interval '5 hours'),
    (4, 2, 1, 'Will do, looks sensible so far.', now() - interval '8 days' + interval '6 hours', NULL),
    (5, 7, 1, 'Group thread for the postgres session notes.', now() - interval '3 days', now() - interval '3 days' + interval '1 hour'),
    (6, 7, 5, 'I added the batch job numbers.', now() - interval '3 days' + interval '2 hours', NULL),
    (7, 3, 4, 'Month end checklist is in the shared folder.', now() - interval '4 days', now() - interval '4 days' + interval '2 hours'),
    (8, 3, 1, 'Thanks, will check tonight.', now() - interval '4 days' + interval '3 hours', now() - interval '4 days' + interval '4 hours');

INSERT INTO messages (message_id, conversation_id, sender_id, content, sent_at, read_at)
SELECT n, cid, sid, txt, sent,
       CASE WHEN n % 5 = 0 THEN NULL ELSE sent + interval '1 hour' END
FROM (
    SELECT n,
           ((n % 8) + 1) AS cid,
           CASE ((n % 8) + 1)
               WHEN 1 THEN (ARRAY[1,2])[1 + (n % 2)]
               WHEN 2 THEN (ARRAY[1,3])[1 + (n % 2)]
               WHEN 3 THEN (ARRAY[1,4])[1 + (n % 2)]
               WHEN 4 THEN (ARRAY[2,3])[1 + (n % 2)]
               WHEN 5 THEN (ARRAY[5,6])[1 + (n % 2)]
               WHEN 6 THEN (ARRAY[1,5])[1 + (n % 2)]
               WHEN 7 THEN (ARRAY[1,2,3,5])[1 + (n % 4)]
               ELSE            (ARRAY[4,6,7,8])[1 + (n % 4)]
           END AS sid,
           (ARRAY[
              'Quick update from me on the query tuning.',
              'Can we keep this thread to the release notes?',
              'I pushed the dashboard change this morning.',
              'Reminder: backups before the migration window.',
              'That makes sense, thanks for checking.'
           ])[1 + (n % 5)] AS txt,
           now() - ((n % 15)::text || ' days')::interval - ((n % 9)::text || ' hours')::interval AS sent
    FROM generate_series(9, 88) AS n
) s
ON CONFLICT (message_id) DO NOTHING;

-- ------------------------------------------------------------------- jobs
INSERT INTO jobs
    (job_id, company_id, title, description, location, workplace_type, employment_type, salary_min, salary_max, is_active, posted_at, expires_at)
VALUES
    (1, 3, 'Senior SQL Developer', 'Reporting models for retail banking.', 'London', 'hybrid', 'full_time', 70000, 95000, TRUE, now() - interval '3 days', now() + interval '20 days'),
    (2, 2, 'Machine Learning Engineer', 'Ranking models for support routing.', 'Amsterdam', 'remote', 'full_time', 110000, 150000, TRUE, now() - interval '4 days', now() + interval '10 days'),
    (3, 1, 'Data Engineer', 'Warehouse pipelines and postgres tuning.', 'London', 'hybrid', 'full_time', 85000, 115000, TRUE, now() - interval '2 days', now() + interval '5 days'),
    (4, 4, 'Backend Engineer', 'APIs and container platform.', 'Remote (EU)', 'remote', 'full_time', 80000, 110000, TRUE, now() - interval '10 days', now() + interval '2 days'),
    (5, 6, 'Product Designer', 'Design system for hospital tools.', 'Milan', 'hybrid', 'full_time', 60000, 80000, TRUE, now() - interval '6 days', now() + interval '30 days'),
    (6, 1, 'Junior Data Analyst', 'SQL reporting for clients.', 'London', 'onsite', 'full_time', 35000, 45000, FALSE, now() - interval '40 days', now() - interval '1 day'),
    (7, 4, 'DevOps Engineer', 'Kubernetes and managed postgres.', 'Remote (EU)', 'remote', 'full_time', 90000, 125000, TRUE, now() - interval '1 day', now() + interval '45 days'),
    (8, 3, 'Financial Analyst', 'Month end packs and spreadsheets.', 'London', 'onsite', 'full_time', 50000, 65000, TRUE, now() - interval '7 days', now() + interval '12 days');

INSERT INTO job_skills (job_id, skill_id) VALUES
    (1,1),(1,2),(1,4),
    (2,6),(2,3),(2,1),(2,5),
    (3,1),(3,2),(3,4),(3,8),
    (4,7),(4,8),(4,2),
    (5,12),(5,10),(5,7),
    (6,1),(6,9),
    (7,8),(7,5),(7,2),
    (8,9),(8,1),(8,10);

INSERT INTO job_applications (application_id, job_id, user_id, status, applied_at, updated_at) VALUES
    (1, 3, 1, 'submitted',    now() - interval '1 day',  now() - interval '1 day'),
    (2, 3, 2, 'interview',    now() - interval '1 day',  now() - interval '1 day'),
    (3, 3, 5, 'under_review', now() - interval '2 days', now() - interval '2 days'),
    (4, 3, 9, 'offered',      now() - interval '1 day',  now() - interval '1 day'),
    (5, 3, 12,'rejected',     now() - interval '2 days', now() - interval '2 days'),
    (6, 3, 14,'withdrawn',    now() - interval '2 days', now() - interval '2 days'),
    (7, 1, 2, 'submitted',    now() - interval '2 days', now() - interval '2 days'),
    (8, 1, 3, 'interview',    now() - interval '2 days', now() - interval '2 days'),
    (9, 1, 8, 'under_review', now() - interval '3 days', now() - interval '3 days'),
    (10,1, 1, 'rejected',     now() - interval '3 days', now() - interval '3 days'),
    (11,2, 5, 'interview',    now() - interval '3 days', now() - interval '3 days'),
    (12,2, 9, 'submitted',    now() - interval '3 days', now() - interval '3 days'),
    (13,2, 3, 'rejected',     now() - interval '4 days', now() - interval '4 days'),
    (14,4, 6, 'under_review', now() - interval '4 days', now() - interval '4 days'),
    (15,4, 13,'submitted',    now() - interval '4 days', now() - interval '4 days'),
    (16,4, 11,'withdrawn',    now() - interval '5 days', now() - interval '5 days'),
    (17,5, 7, 'interview',    now() - interval '5 days', now() - interval '5 days'),
    (18,5, 11,'submitted',    now() - interval '5 days', now() - interval '5 days'),
    (19,7, 13,'offered',      now() - interval '1 day',  now() - interval '1 day'),
    (20,7, 6, 'interview',    now() - interval '2 days', now() - interval '2 days'),
    (21,7, 2, 'withdrawn',    now() - interval '3 days', now() - interval '3 days'),
    (22,8, 4, 'submitted',    now() - interval '6 days', now() - interval '6 days'),
    (23,8, 12,'interview',    now() - interval '6 days', now() - interval '6 days'),
    (24,6, 12,'under_review', now() - interval '30 days', now() - interval '30 days');

INSERT INTO saved_jobs (user_id, job_id, saved_at) VALUES
    (1,2, now() - interval '2 days'), (1,4, now() - interval '3 days'),
    (5,2, now() - interval '2 days'), (8,1, now() - interval '4 days'),
    (12,6, now() - interval '10 days'), (13,7, now() - interval '1 day');

-- ---------------------------------------------------------- notifications
-- (these are loaded before the triggers exist, so the counts stay put)
INSERT INTO notifications
    (notification_id, user_id, related_user_id, type, entity_type, entity_id, message, read_at, created_at)
VALUES
    (1, 1, 2, 'post_reaction', 'post', 1, 'Robert Miller reacted to your post.', now() - interval '1 day', now() - interval '2 days'),
    (2, 1, 3, 'comment_reply', 'comment', 2, 'Wen Chen replied to a comment thread you are in.', NULL, now() - interval '1 day'),
    (3, 1, 7, 'connection_request', 'connection', 7, 'Sofia Rossi sent you a connection request.', NULL, now() - interval '6 days'),
    (4, 1, 5, 'job_application_update', 'job_application', 10, 'Your application to Senior SQL Developer was updated.', now() - interval '2 days', now() - interval '3 days'),
    (5, 2, 1, 'post_comment', 'post', 1, 'Aisha Khan commented on your post.', now() - interval '2 days', now() - interval '2 days'),
    (6, 2, 10,'connection_request', 'connection', 10, 'Tom Walker sent you a connection request.', NULL, now() - interval '3 days'),
    (7, 3, 2, 'post_reaction', 'post', 2, 'Robert Miller reacted to your post.', NULL, now() - interval '12 hours'),
    (8, 5, 9, 'connection_accepted', 'connection', 9, 'Ines Costa accepted your connection request.', now() - interval '69 days', now() - interval '70 days'),
    (9, 7, 1, 'mention', 'post', 7, 'Aisha Khan mentioned you in a post.', NULL, now() - interval '5 hours'),
    (10,4, 1, 'post_comment', 'post', 6, 'Aisha Khan commented on your post.', now() - interval '5 days', now() - interval '6 days'),
    (11,6, 13,'job_application', 'job_application', 19, 'Nora Lind applied to the DevOps Engineer role.', NULL, now() - interval '1 day'),
    (12,9, 5, 'comment_reply', 'comment', 4, 'Lukas Braun replied in a thread.', NULL, now() - interval '20 hours'),
    (13,12,9, 'connection_accepted', 'connection', 9, 'Ines Costa accepted your connection request.', now() - interval '78 days', now() - interval '79 days'),
    (14,2, 6, 'job_application_update', 'job_application', 21, 'Your application status was updated.', NULL, now() - interval '3 days'),
    (15,1, 2, 'new_job_alert', 'job', 3, 'A new Data Engineer role at NovaTech matches your skills.', NULL, now() - interval '2 days'),
    (16,8, 3, 'group_invite', 'group', 2, 'Wen Chen invited you to Data Engineering Careers.', now() - interval '149 days', now() - interval '150 days'),
    (17,11,7, 'post_reaction', 'post', 7, 'Sofia Rossi reacted to your post.', NULL, now() - interval '1 day'),
    (18,13,6, 'system', 'user', 13, 'Welcome. Complete your profile to appear in search.', now() - interval '59 days', now() - interval '60 days');

-- the explicit ids above mean the sequences need putting right,
-- otherwise the next normal INSERT would clash
SELECT setval('users_user_id_seq',               (SELECT max(user_id) FROM users));
SELECT setval('companies_company_id_seq',         (SELECT max(company_id) FROM companies));
SELECT setval('skills_skill_id_seq',              (SELECT max(skill_id) FROM skills));
SELECT setval('educations_education_id_seq',      (SELECT max(education_id) FROM educations));
SELECT setval('experiences_experience_id_seq',    (SELECT max(experience_id) FROM experiences));
SELECT setval('groups_group_id_seq',              (SELECT max(group_id) FROM groups));
SELECT setval('hashtags_hashtag_id_seq',          (SELECT max(hashtag_id) FROM hashtags));
SELECT setval('posts_post_id_seq',                (SELECT max(post_id) FROM posts));
SELECT setval('post_media_media_id_seq',          (SELECT max(media_id) FROM post_media));
SELECT setval('comments_comment_id_seq',          (SELECT max(comment_id) FROM comments));
SELECT setval('conversations_conversation_id_seq',(SELECT max(conversation_id) FROM conversations));
SELECT setval('messages_message_id_seq',          (SELECT max(message_id) FROM messages));
SELECT setval('jobs_job_id_seq',                  (SELECT max(job_id) FROM jobs));
SELECT setval('job_applications_application_id_seq', (SELECT max(application_id) FROM job_applications));
SELECT setval('notifications_notification_id_seq',(SELECT max(notification_id) FROM notifications));
