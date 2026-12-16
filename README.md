# LinkedIn-Style Professional Network - Relational Database (PostgreSQL)

**B103 Databases & Big Data - Individual Project (Reassessment)**
Harkirat Singh, student ID GH1058393

This is the database I built for the B103 reassessment: a LinkedIn-style
professional network running on PostgreSQL 17.4. It stores member profiles,
work history and education, skills and endorsements, connections, posts and
comments, private messages, job adverts and applications, groups, and the
notifications the platform sends. Everything is plain SQL - there is no
application code with it.

| | |
|---|---|
| Student | Harkirat Singh |
| Student ID | GH1058393 |
| Module | B103 Databases & Big Data |
| GitHub repository | [add your GitHub repository URL] |
| Video demonstration | [add your video URL] |

---

## 1. What is in the folder

```
linkedin-db/
|-- README.md                 this file
|-- sql/
|   |-- 01_schema.sql         drop old objects, enum types, 26 tables, keys and checks
|   |-- 02_indexes.sql        41 indexes I added on top of the PK/UNIQUE ones
|   |-- 03_seed.sql           sample data (made-up people, written in SQL)
|   |-- 04_views_triggers.sql 4 views, 1 helper function, 7 triggers
|   `-- 05_queries.sql        33 demo queries, Q1 to Q33
`-- docs/
    |-- er_diagram.png        ER diagram, crow's foot notation, drawn by hand layout
    |-- data_dictionary.md    every table, column and constraint, plus the query list
    |-- report/
    |   |-- B103_Project_Report.md
    |   |-- B103_Project_Report.docx
    |   |-- B103_Project_Report.pdf
    |   `-- video_script.md   notes/script for the 3-5 minute video
    `-- screenshots/
        |-- q01_profile_summary.png ... q33_conversation_function.png
        `-- query_outputs.txt   text output of running 05_queries.sql
```

There are 33 screenshot PNGs, one for every query in `05_queries.sql`. Each
was produced by running that query against the live `linkedin_db` database
(PostgreSQL 17.4) and capturing the result grid, so the numbers in the
screenshots are the numbers the database actually returns.

## 2. ER diagram

`docs/er_diagram.png` is the diagram for the whole schema. I drew it in the
older crow's-foot style (the way it is taught in the textbook): one end of a
relationship has a single tick for "one" and a crow's foot for "many". PK
columns are underlined in the boxes, FK columns are marked, and the handful
of rules that are easy to miss are called out: the composite foreign key that
stops non-participants sending messages, the self-references for connections,
comment replies and reposts, and the junction tables.

26 tables, grouped as:

| Group | Tables |
|---|---|
| Profiles | `users`, `companies`, `skills`, `user_skills`, `educations`, `experiences`, `endorsements` |
| Network | `connections`, `company_followers` |
| Groups | `groups`, `group_members` |
| Content | `hashtags`, `posts`, `post_media`, `post_hashtags`, `comments`, `reactions`, `saved_posts` |
| Messaging | `conversations`, `conversation_participants`, `messages` |
| Jobs | `jobs`, `job_skills`, `job_applications`, `saved_jobs` |
| Notifications | `notifications` |

## 3. Running it yourself

You need PostgreSQL 15 or later (I used 17.4) and a database called
`linkedin_db`. The five files in `sql/` run in order:

1. `01_schema.sql` - drops any existing project tables/types first, then
   creates the 8 enum types and the 26 tables with their keys and CHECKs.
2. `02_indexes.sql` - the extra indexes. The unique expression index
   `uq_connection_pair` in here is the one that stops a pair of members
   having two connection rows (A->B and B->A).
3. `03_seed.sql` - sample data. Hand-written rows for users, companies,
   skills, connections, jobs and a few conversations, then `generate_series`
   bulk rows for posts, comments, reactions and messages so the aggregate
   queries have enough to work with. Times are `now()` minus an interval,
   so "last 7 days" still means something whenever you run it.
4. `04_views_triggers.sql` - four views, `get_or_create_conversation()`,
   and the triggers that maintain `updated_at` and write notifications.
   This has to run after the seed, otherwise every seed reaction/comment
   would also fire a trigger and the notification counts would change.
5. `05_queries.sql` - the 33 demo queries.

With psql:

```
psql -U postgres -h localhost -p 5432 -c "CREATE DATABASE linkedin_db;"
psql -U postgres -h localhost -p 5432 -d linkedin_db -v ON_ERROR_STOP=1 -f sql\01_schema.sql
psql -U postgres -h localhost -p 5432 -d linkedin_db -v ON_ERROR_STOP=1 -f sql\02_indexes.sql
psql -U postgres -h localhost -p 5432 -d linkedin_db -v ON_ERROR_STOP=1 -f sql\03_seed.sql
psql -U postgres -h localhost -p 5432 -d linkedin_db -v ON_ERROR_STOP=1 -f sql\04_views_triggers.sql
psql -U postgres -h localhost -p 5432 -d linkedin_db -v ON_ERROR_STOP=1 -f sql\05_queries.sql
```

`ON_ERROR_STOP=1` matters: everything ran clean with it during development,
and it means a mistake stops the run instead of leaving half a schema behind.
Because `01_schema.sql` drops the project objects first, you can run the set
again in the same database without tidying up by hand first.

Quick sanity check after the seed:

```sql
SELECT count(*) FROM users;      -- 15
SELECT count(*) FROM posts;      -- 60
SELECT count(*) FROM reactions;  -- 265
SELECT count(*) FROM messages;   -- 88
```

## 4. The demo queries at a glance

`05_queries.sql` is the file to open alongside the screenshots folder.

- Q1-Q4 profiles and basic write operations (Q4 is INSERT/UPDATE/DELETE in a
  transaction that is rolled back, so the seed data does not change).
- Q5-Q10 the network: pending requests, accepted connections, mutual
  connections, People You May Know (Q8), a `RANK()` leaderboard per location,
  and most-followed companies.
- Q11-Q19 content: home feed, reaction counts with `FILTER`, top posts by an
  engagement score, trending hashtags, a recursive CTE for comment threads
  (Q15), relational division (Q16), a set-difference query, most reposted
  posts, and a full-text search (Q19).
- Q20-Q22 messaging: the inbox with latest message per conversation
  (`DISTINCT ON`), unread counts, and connections with no 1-to-1 chat yet.
- Q23-Q27 jobs: skill-overlap recommendations, the application funnel with
  `COUNT(*) FILTER (...)`, most-demanded skills, jobs closing soon, and the
  applicants for one job.
- Q28-Q32 groups and analytics: group activity, endorsement leaderboard,
  monthly sign-ups with a running total, stale accounts, and a notification
  summary.
- Q33 runs `get_or_create_conversation(1, 2)` (already exists) and
  `get_or_create_conversation(1, 15)` (creates one) inside a transaction
  that is rolled back.

`docs/data_dictionary.md` has the full list with what each query is meant to
show.

## 5. Sample data

All of it is invented for the coursework - no real people's data. The seed
file inserts explicit ids, so at the end it resets the sequences with
`setval`; if you skip that, the next hand-inserted user would clash with
user 16 already being taken. Main counts after seeding: 15 users, 6
companies, 12 skills, 44 user-skill rows, 22 endorsements, 31 connections,
60 posts, 125 comments, 265 reactions, 8 conversations / 88 messages, 8 jobs
/ 24 applications, 4 groups, 18 notifications.

A few deliberate edge cases, because otherwise some queries return nothing
interesting: user 1's request to user 7 is pending and user 15's to user 1 was
rejected (both matter for Q8); users 14 and 15 have not updated their profiles
in over 180 days (Q31); users 2 and 3 have reacted to every post by user 15
(Q16); one job advert has already expired (Q6/Q23/Q25 exclude it).

## 6. Report and video

The written report is in `docs/report/` as Markdown, Word and PDF. The cover
has my name and ID; the GitHub and video links at the top of this README need
adding there too before submission. `docs/report/video_script.md` is the
script/shot list I used for the 3-5 minute demonstration video, including
which screenshot to show if a live query is slow on the day.

## 7. Checklist before submitting

- [x] All five SQL files run end-to-end on PostgreSQL 17.4 with
      `ON_ERROR_STOP=1`, starting from an empty database.
- [x] 26 tables, 8 enum types, 41 added indexes (76 index objects in total
      including the ones behind PRIMARY KEY/UNIQUE constraints), 4 views,
      1 helper function, 7 triggers.
- [x] All 33 queries return rows; Q4 and Q33 roll back and leave the seed
      data untouched.
- [x] 33 query screenshots in `docs/screenshots/`, plus `query_outputs.txt`.
- [x] ER diagram matches the schema in `01_schema.sql`.
- [x] Data dictionary covers every table and constraint.
- [ ] GitHub repository URL and video URL added to this README and the
      report cover.
- [ ] Nothing committed to the repository after the submission deadline.
