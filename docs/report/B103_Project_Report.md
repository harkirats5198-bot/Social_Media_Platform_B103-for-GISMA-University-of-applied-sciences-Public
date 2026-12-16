Gisma University of Applied Sciences

School of Computer Science

B103 — Databases & Big Data

------------------------------------------------------------------------

Design and Implementation of a Relational LinkedIn-Style Professional Network Database

------------------------------------------------------------------------

Student Name: Harkirat Singh

Student ID: GH1058393

Programme: MSc Data Science, AI and Digital Business

Module: B103 Databases & Big Data

Submission Date: December 2026

GitHub Repository: [add your GitHub repository URL]

Video Demo: [add your video URL]

```{=openxml}
<w:p><w:r><w:br w:type="page"/></w:r></w:p>
```

# Introduction

Databases sit underneath almost every platform people use to organise their working lives, and a professional network is a good example of why the data layer has to be modelled carefully. Profiles, connections, posts and job adverts all reference each other, and a mistake - a member connected to themselves, the same job applied for twice, a message landing in a conversation the sender was never part of - corrupts the network in ways that are hard to unwind later. This project builds a relational database that reflects how a LinkedIn-style platform actually stores and manages its data, rather than a simplified teaching example with three tables and a handful of rows.

The chosen domain is a **LinkedIn-Style Professional Network**, covering seven functional areas: profiles and skills, the connection network, groups, content, private messaging, jobs and applications, and notifications. The objectives are threefold. First, a normalised schema enforcing referential integrity across twenty-six tables. Second, the important business rules - who may connect to whom, message where, endorse what - implemented at database level with keys, checks and enums. Third, analytical queries addressing real reporting needs such as recommendations, engagement, inbox handling and job-market demand.

Everything was built with SQL scripts on PostgreSQL 17.4, stored in a GitHub repository so the work is reproducible and version-controlled. The five scripts were run in order against the live database.

# System Design

## Entity-Relationship Diagram

The ER diagram below shows the full entity model, including all twenty-six entities, their attributes, and the relationships between them. Relationships range from simple one-to-many associations (one member has many posts) to more nuanced ones (a message belongs to a conversation and a sender, and both must match a participant row; an endorsement references both the endorsed member and one of their listed skills). The diagram uses crow's foot notation, following the style taught in the module.

![Figure 1: Entity-Relationship Diagram for the LinkedIn-Style Professional Network Database](../er_diagram.png)

## Schema Overview and Design Decisions

The schema is organised into seven logical groups, summarised in Table 1.

**Table 1: Database tables grouped by functional area**

| Group | Tables | Key Relationships |
|---|---|---|
| Profiles | `users`, `companies`, `skills`, `user_skills`, `educations`, `experiences`, `endorsements` | Members list skills, education and work history; endorsements reference listed skills |
| Network | `connections`, `company_followers` | Connections join two members; members follow companies |
| Groups | `groups`, `group_members` | Members join groups with a role; posts can belong to a group |
| Content | `hashtags`, `posts`, `post_media`, `post_hashtags`, `comments`, `reactions`, `saved_posts` | Posts have comments, reactions, media and hashtags; comments reply to comments |
| Messaging | `conversations`, `conversation_participants`, `messages` | Only conversation participants can send messages |
| Jobs | `jobs`, `job_skills`, `job_applications`, `saved_jobs` | Jobs require skills; one application per member per job |
| Notifications | `notifications` | Alerts reference the entity that triggered them |

Several design decisions deserve explanation. Skills, hashtags and job requirements are tables of their own, not comma-separated strings, so queries such as common skills between members are joins, not string parsing. The self-referencing relationships (connections, comment replies and reposts) model recursive structures without extra tables, a common practical pattern for network data.

On the content side, a key decision was **not** to store like or comment counts on the `posts` table. The `v_post_engagement` view recalculates them from `reactions` and `comments`, so stored data can never disagree with itself. The one deliberate exception is `notifications`, where an `entity_type`/`entity_id` pair is used because one alerts table must refer to posts, comments, connections and jobs; a CHECK restricts the types and triggers keep them consistent.

## Normalisation

The schema satisfies Third Normal Form throughout. Every non-key attribute depends only on the primary key. Separating skills from members, hashtags from posts and job skills from jobs are direct applications of this principle, and no multi-valued dependencies require Fourth Normal Form. The only documented exception is the polymorphic reference in `notifications`.

# Implementation

## Database and Table Creation

The database was created on PostgreSQL 17.4 with UTF-8 client encoding so that international member names are handled correctly. All twenty-six tables were created in a single script (`sql/01_schema.sql`), with foreign keys defined inline so that the relationships are self-documenting. Eight enum types were created first, covering reaction types, connection and application status, employment and workplace types, group visibility and roles, and notification types.

![Figure 2: All twenty-six tables in the linkedin_db schema (Script 01)](fig_impl_tables.png)

Key constraints applied across the schema include:

- CHECK (`requester_id <> addressee_id`) on `connections` - a member cannot connect to themselves, and a unique expression index on the smaller/larger id pair prevents the same pair connecting in both directions
- Composite foreign keys on `messages` (to `conversation_participants`) and `endorsements` (to `user_skills`) - only conversation participants can message, and only listed skills can be endorsed
- CHECKs on dates and salaries (`end_date >= start_date`, `expires_at > posted_at`, `salary_max >= salary_min`) and on `read_at`/`responded_at` not preceding the row they belong to
- ON DELETE CASCADE on owned child rows (a member's posts, comments and skills go with the member) and RESTRICT on shared reference data such as companies
- UNIQUE constraints on `username`, `email`, company and skill names, and on (`job_id`, `user_id`) in `job_applications`

The tables were also kept in dependency order in the script - `groups` before `posts`, `conversation_participants` before `messages` - so that every foreign key references a table that already exists.

## Indexing Strategy

Forty-one indexes were created beyond the primary and unique keys, each targeting a specific query pattern identified during the design phase.

![Figure 3: Additional indexes created on frequently queried columns (Script 02)](fig_impl_indexes.png)

The key indexes are `idx_posts_author_created` (author and date, for timelines) and `idx_messages_convo_sent` (conversation and sent time, for the inbox), plus `idx_applications_job_status` for the funnel query. Partial indexes cover pending requests, unread items, active jobs, group posts and reposts; a GIN index supports full-text search. Including PK/UNIQUE indexes there are seventy-six in total.

## Sample Data

Sample data was inserted across all twenty-six tables: fifteen members, six companies, twelve skills, thirty-one connections, sixty posts, 125 comments, 265 reactions, eighty-eight messages, eight jobs with twenty-four applications, four groups and eighteen notifications. The first rows were hand-written and bulk content generated inside SQL with `generate_series`, using timestamps relative to `now()` so recent-activity queries keep working when re-run. No real personal data is used.

![Figure 4: Row counts loaded by the seed script across the main tables (Script 03)](fig_impl_seed.png)

A few edge cases were added deliberately, because otherwise several queries return nothing interesting: user 1's connection request to user 7 is still pending, user 15's request to user 1 was rejected, users 2 and 3 have reacted to every post by user 15, two accounts have not been updated in over 180 days, and one job has already expired. Because the seed inserts explicit ids, it finishes by resetting the identity sequences with `setval`; without that step the next ordinary insert would collide with a seeded id.

## Stored Function

One stored function encapsulates the conversation logic of the system. `get_or_create_conversation(user_a, user_b)` finds the existing one-to-one conversation for a pair of members, or creates a new conversation together with both participant rows if none exists yet. It raises an exception if the two ids are the same or either member does not exist. The function was tested inside a transaction in Query Q33 (see Section 4.4), where it first returned the existing conversation between users 1 and 2 and then created a new one for users 1 and 15, which was rolled back along with the rest of the test.

## Triggers

Seven triggers were implemented to automate system behaviour without requiring application-layer intervention.

- `trg_posts_updated` and `trg_comments_updated`: maintain `updated_at` on posts and comments.
- `trg_reaction_notify`: notifies the post author when another member reacts.
- `trg_comment_notify`: notifies the parent comment's author about a reply and the post author about a comment, skipping the actor and avoiding duplicates.
- `trg_connection_request_notify` / `trg_connection_accept_notify`: notify the addressee of a request and the requester when it is accepted.
- `trg_application_notify`: notifies the applicant when their application status changes.

The seed notifications were loaded before the triggers were created in Script 04, so the seeded counts remain exactly as inserted rather than being doubled by trigger side-effects.

# Results

## Basic CRUD Queries

The profile query (Query Q1) reads from the `v_user_profile` view and returns Aisha Khan's headline, location, connection count of six, post count of six and her five listed skills in a single row. The accepted-connections query (Q6) unions both directions of the `connections` table so that requests sent by user 1 and requests received by user 1 appear in one list.

![Figure 5: Query Q6: Accepted connections for user 1, listing both sent and received requests](../screenshots/q06_accepted_connections.png)

Query Q4 demonstrates the create-read-update-delete cycle inside a rolled-back transaction: a temporary member is inserted, updated, read back and deleted, leaving the seed data unchanged when the query file is re-run.

![Figure 6: Query Q4: INSERT, SELECT, UPDATE and DELETE inside a rolled-back transaction](../screenshots/q04_crud_transaction.png)

## Advanced Analytical Queries

The People You May Know query (Query Q8) uses common table expressions to build the accepted-connection graph, finds second-degree candidates for user 1, counts distinct mutual connections for each, and excludes anyone already directly connected or involved in a pending or rejected request with user 1. Inês Costa ranks first with three mutual connections, followed by Nora Lind with two. Sofia Rossi, who has mutual connections through several members, is correctly absent because her request to user 1 is still pending.

![Figure 7: Query Q8: People You May Know for user 1, ranked by mutual connections](../screenshots/q08_people_you_may_know.png)

The top-posts query (Query Q13) ranks original posts from the last seven days by the engagement score defined in `v_post_engagement` - reactions, plus twice the comment count, plus three times the repost count. Robert Miller's post about GIN full-text indexes leads with a score of 21, from four reactions, seven comments and one repost. The recursive comment thread query (Query Q15) then walks the replies on that same post: three root comments with two nested replies, indented by the depth value carried through the recursive CTE.

![Figure 8: Query Q13: Top original posts in the last 7 days by engagement score](../screenshots/q13_top_posts_7days.png)

![Figure 9: Query Q15: Recursive comment thread on post 1](../screenshots/q15_recursive_comment_thread.png)

The application funnel query (Query Q24) uses `COUNT(*) FILTER` to count each status per job in a single pass, with an offer rate. The Data Engineer role at NovaTech has six applications and one offer (16.7%); the DevOps role's 33.3% comes from one offer out of three applications, underlining how noisy small-sample percentages are. Query Q23 ranks the Machine Learning Engineer role at BrightAI Labs first for user 1, matching on AWS, Python and SQL.

![Figure 10: Query Q24: Application funnel per job with status counts and offer rate](../screenshots/q24_application_funnel.png)

Relational division (Query Q16) returns exactly the two members who reacted to every post by user 15 - Robert Miller and Wen Chen - using a double `NOT EXISTS` construction. The full-text search (Query Q19) matches twelve posts for the word "index" against the GIN index, and the location leaderboard (Query Q9) uses a `RANK()` window function partitioned by member location. Monthly sign-up growth (Query Q30) builds a running total across fourteen months up to all fifteen members.

## Views

Four views provide reusable interfaces to complex joins. `v_user_profile` combines member details, connection and post counts and a skills list. `v_post_engagement` gives every post its reaction, comment and repost counts and score, and feeds the home feed and top-posts queries. `v_active_jobs` lists live adverts with application counts, and `v_pending_connections` shows outstanding requests with both names.

![Figure 11: Profile view (v_user_profile) returning user 1 with connection count, post count and skills](../screenshots/q01_profile_summary.png)

## Stored Function Demonstration

The conversation function was tested by calling `get_or_create_conversation(1, 2)`, which returned the existing conversation, and then `get_or_create_conversation(1, 15)`, which created a new conversation with both participants. Both calls ran inside a transaction that was rolled back afterwards, verified by a final count confirming no conversation with user 15 remained. One side effect worth noting is that the identity sequence had still advanced, because sequences in PostgreSQL are not transactional - the next real conversation simply receives the following id.

![Figure 12: Query Q33: get_or_create_conversation returning an existing conversation and creating a new one inside a rolled-back transaction](../screenshots/q33_conversation_function.png)

## Notification Log

The notifications table confirmed the triggers work. Inserting a reaction and a comment inside a transaction raised the count from eighteen to twenty - one notification per event - and rolling back restored eighteen. Query Q32 summarises notifications per member, and Q20/Q21 show seven unread messages each for Aisha Khan and Robert Miller. Self-notifications never appear, because the triggers check the actor first.

![Figure 13: Query Q32: Notification summary per member with unread counts](../screenshots/q32_notification_summary.png)

# Challenges and Solutions

## Duplicate Connection Pairs in Both Directions

The first real error came from my own seed data: both 1->3 and 3->1 connections were present, which the primary key permits but the pair rule forbids, so the load stopped on the unique index. The fix is a unique expression index on `LEAST`/`GREATEST`, which treats the unordered pair as the key and also speeds up pair lookups. Catching my own data was reasonable evidence it works.

## Keeping Recent-Activity Queries Meaningful

Fixed calendar dates in the seed data would have made the "last 7 days", "trending hashtags" and "closing soon" queries return nothing within a few weeks of marking. The seed therefore writes timestamps as expressions such as `now() - interval '2 days'`, so the relative queries keep working whenever the script is re-run. The trade-off is that exact timestamps in screenshots drift each time the database is reseeded, although every count and ranking used in this report reproduces.

## Recursive Threads and Returned Rows

SQL returns flat rows, but comment threads are trees, so the recursive query carries a depth counter and an array path to reconstruct reading order. The first version failed because the `RECURSIVE` keyword was missing - a loud failure, fortunately, rather than a silently wrong result. The participant-only messaging rule had to be designed in from the start for the same reason: a composite foreign key added later would have meant revalidating existing messages.

## Identifiers, Sequences and Rollbacks

Loading seed rows with explicit ids is convenient for cross-referencing in queries and in the video, but the identity sequences keep their own counters, so the seed ends with `setval` calls for every sequence. Related to this, the rolled-back transaction in Q33 demonstrated that sequences do not roll back with the data - harmless here, but exactly the kind of thing that produces confusing id gaps in production if nobody expects it.

# Conclusion and Future Work

## Conclusion

This project produced a normalised relational database covering the core requirements of a professional network: twenty-six tables in third normal form, referential integrity, CHECK and enum protection, composite keys for messaging and endorsements, views and triggers for recurring logic, and thirty-three queries executed live on PostgreSQL 17.4 with screenshots captured. The views give reusable abstractions over complex joins, a foundation for reporting or an application layer.

## Future Work

Next steps: row-level security so members only read their own notifications and messages; a materialised view for `v_post_engagement` as volumes grow; partitioning `posts` and `notifications` by month; and a graph-based People You May Know score weighing shared groups, skills and employers.

# References {.unnumbered}

Ajayi, W., Okesola, K., Ntezirayao, D., Odo, F. and Akpan, A.U. (2025) 'Relational Database Normalization vs Denormalization: A Performance Perceptive', Asian Journal of Electrical Sciences, 14(2), pp. 53-66. doi:10.70112/ajes-2025.14.2.4291.

Albarak, M., Bahsoon, R., Ozkaya, I. and Nord, R. (2022) 'Managing Technical Debt in Database Normalization', IEEE Transactions on Software Engineering, 48(3), pp. 755-772. doi:10.1109/TSE.2020.3001339.

Booz, R. and Fritchey, G. (2025) Introduction to PostgreSQL for the Data Professional. Redgate Books.

Codd, E.F. (1970) 'A relational model of data for large shared data banks', *Communications of the ACM*, 13(6), pp. 377-387.

Date, C.J. (2004) *An Introduction to Database Systems*. 8th edn. Boston: Pearson/Addison-Wesley.

DeBarros, A. (2022) *Practical SQL: A Beginner's Guide to Storytelling with Data*. 2nd edn. San Francisco: No Starch Press.

Elmasri, R. and Navathe, S.B. (2017) *Fundamentals of Database Systems*. 7th edn. Harlow: Pearson.

Fischer, M. et al. (2023) 'BCNF* - From Normalized- to Star-Schemas and Back Again', in Companion of the 2023 International Conference on Management of Data (SIGMOD '23), pp. 103-106. doi:10.1145/3555041.3589712.

Hoffer, J.A., Venkataraman, R. and Topi, H. (2023) *Modern Database Management*. Global edn. Harlow: Pearson.

Kleppmann, M. (2017) *Designing Data-Intensive Applications*. Sebastopol, CA: O'Reilly Media.

PostgreSQL Global Development Group (2026) *PostgreSQL 17 Documentation*. Available at: https://www.postgresql.org/docs/17/ (Accessed: 16 December 2026).

Silberschatz, A., Korth, H.F. and Sudarshan, S. (2020) *Database System Concepts*. 7th edn. New York: McGraw-Hill.
