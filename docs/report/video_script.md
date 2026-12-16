# B103 Reassessment — Video Script (detailed, page by page)

**Student:** Harkirat Singh (GH1058393)
**Format:** Screen recording — scroll through `B103_Project_Report.pdf` page by page
**Start:** Page 3 — Introduction (as requested; the cover and contents are not narrated)
**Recorded against:** the 16-page PDF in this folder

Page numbers below are **physical PDF pages**. The footer numbering starts at 1 on the
Contents page, so from page 3 onward the footer number is two lower than the physical
page. Follow the physical pages.

**Length:** about 1,440 spoken words — roughly **7:30–8:00** at a calm, natural pace
(about 6:50 if you speak briskly). This is the detailed walkthrough you asked for. It is
longer than the guideline's 5 minutes; say if you need a 5-minute cut. The three short
`[cut for 5:00]` tags are optional trims, not enough on their own to reach 5:00.

---

## [0:00 — Page 3: 1 Introduction]

**SCREEN:** Open the PDF at page 3, heading `Introduction`. Scroll slowly down the two
paragraphs as you speak.

> So I'm starting on the Introduction page. The idea is that a professional network lives
> on relationships — a member has skills, connections, posts, jobs — and if that data is
> wrong it spreads everywhere. So I built a LinkedIn-style relational database on
> PostgreSQL 17.4 with twenty-six tables, and I set three objectives: a properly
> normalised schema, the important business rules enforced inside the database itself, and
> analytical queries that answer real reporting needs. Everything is written as five SQL
> scripts — schema, indexes, seed data, views and triggers, then queries — and run in
> order against the live database.

---

## [0:30 — Page 4: Figure 1, ER diagram]

**SCREEN:** Scroll to Section 2.1. The ER diagram fills the page — pan slowly across it
from the Profiles cluster to the Notifications cluster.

> This is where the design started — Figure 1, the ER diagram. I listed every entity
> first, then worked out how they relate in crow's foot notation: the tick is one, the
> crow's foot is many. Most relationships are one-to-many, so the foreign key sits on the
> many side — a post has one author, a profile belongs to one user. [cut for 5:00: Every
> many-to-many link became a junction table in the middle: user_skills, post_hashtags,
> group_members, job_skills.] Three tables reference themselves — connections joins two
> users, comments reply to an earlier comment, and a post can repost an earlier post.
> And these two composite keys are the ones worth pointing at: messages references
> conversation_participants on conversation and sender, so only participants can message,
> and endorsements references user_skills on user and skill, so you can only endorse a
> skill that member has actually listed.

---

## [1:02 — Page 4–5: 2.2 Table 1, design decisions, 2.3 normalisation]

**SCREEN:** Scroll to Table 1 at the bottom of page 4, hover each row as you name the
group, then continue onto page 5 and down through the Normalisation paragraph.

> Table 1 groups the twenty-six tables into seven areas — profiles, network, groups,
> content, messaging, jobs, notifications — which kept the schema organised while I was
> writing it. Then the design decisions behind it. Skills and hashtags are proper tables,
> not comma-separated lists, so common-skill queries are joins, not string parsing. I
> deliberately didn't store reaction or comment counts on posts — the v_post_engagement
> view recalculates them from the actual rows, so stored numbers can't drift. Notifications
> is the one deliberate exception: entity type plus entity id, because one alerts table
> has to point at posts, comments, connections and jobs. Under normalisation, every table
> is in third normal form — each non-key attribute depends on the whole key, and for
> junction tables like user_skills and endorsements that means the whole composite key.

---

## [1:35 — Page 6: 3.1 Table creation, Figure 2, constraints]

**SCREEN:** Scroll into Section 3 on page 6. Pause on the Figure 2 screenshot of the table
list, then scroll through the constraint bullets.

> Implementation starts with Script 01. I created the database with UTF-8 so international
> names work, created eight enum types first, then all twenty-six tables. I ordered the
> tables so every foreign key points at a table that already exists — no circular
> creation. The constraints listed here are the rules I cared about: CHECK
> requester_id <> addressee_id, so no self-connections; a unique expression index on
> LEAST and GREATEST, so the same pair can't connect in both directions; the composite
> foreign keys on messages and endorsements; date and salary checks; ON DELETE CASCADE on
> rows a member owns, RESTRICT on shared references like companies; and UNIQUE on
> username, email, and one application per member per job. When I first loaded my seed
> data, that pair index actually rejected the file because I'd seeded both directions —
> annoying, but it proved the rule fires.

---

## [2:15 — Page 7: 3.2 Indexing strategy, Figure 3]

**SCREEN:** Scroll to 3.2. Pause on Figure 3, then read the key-indexes paragraph under it.

> Then Script 02 — the indexing strategy. I added forty-one indexes beyond the primary
> and unique keys, seventy-six in total. I didn't index randomly; each one matches a
> query pattern. Author plus date on posts for profile timelines, conversation plus sent
> time on messages for the inbox, job plus status on applications for the funnel. The
> partial indexes only cover rows that matter — pending requests, unread messages, active
> jobs, group posts and reposts — so they stay small. And there's a GIN index on the post
> search vector for full-text search.

---

## [2:40 — Page 8: 3.3 Sample data, Figure 4; 3.4 function; 3.5 triggers]

**SCREEN:** Scroll to Figure 4, pause on the row-count figure, then continue down through
the function paragraph and the trigger bullets.

> Script 03 loads the sample data. I hand-wrote the first rows for every table, then
> generated bulk content inside SQL with generate_series — fifteen members, sixty posts,
> 125 comments, 265 reactions, eighty-eight messages, eight jobs and twenty-four
> applications. Timestamps are relative to now(), so the last-seven-days queries never go
> stale when the script is re-run. I also planted edge cases on purpose — a pending
> request from user 1 to user 7, a rejected one the other way, an expired job, two dormant
> accounts — because otherwise several queries return nothing interesting. And because I
> inserted explicit ids, the seed ends by resetting every sequence with setval. Script 04
> adds four views, the stored function get_or_create_conversation, and seven triggers:
> two maintain updated_at, and five send notifications for reactions, comments, replies,
> connection requests and application changes — always skipping the actor. [cut for
> 5:00: I created the triggers after seeding so the notification counts weren't doubled.]

---

## [3:28 — Page 9: 4.1 Basic CRUD, Figure 5]

**SCREEN:** Scroll to the Results heading on page 9 and pause on Figure 5.

> Then Script 05 — the thirty-three queries — and Results starts here. Every query was
> executed live in psql and the screenshots are captured directly from that run. Query 1
> reads the profile view and gives Aisha Khan in one row: headline, location, six
> connections, six posts and five skills — the view does the counting and the skill
> aggregation behind the scenes. Figure 5 is Query 6, accepted connections for user 1: I
> unioned both directions of the connections table, sent and received, into one list.

---

## [3:48 — Page 10: Figure 6 (Q4), 4.2 Figure 7 (Q8)]

**SCREEN:** Pause on Figure 6, then scroll to 4.2 and pause on Figure 7.

> Figure 6 is Query 4, my CRUD proof: a single transaction that inserts a temporary
> member, selects it, updates it, deletes it, and then rolls back — so the seed data is
> untouched every time the script runs. Then Figure 7, Query 8 — People You May Know. I
> built the accepted-connection graph in a CTE, walked two hops to find candidates,
> counted distinct mutual connections for each, and excluded anyone already connected or
> with a pending or rejected request. Inês Costa comes out first with three mutuals, Nora
> Lind second with two, and Sofia Rossi is absent because her request is still pending —
> that's the exclusion doing its job, not a bug.

---

## [4:15 — Page 11: Figure 8 (Q13), Figure 9 (Q15)]

**SCREEN:** Pause on Figure 8, then Figure 9.

> Figure 8, Query 13: top original posts in the last seven days, ranked by the engagement
> score — one point per reaction, two per comment, three per repost. Robert Miller's post
> on GIN indexes leads with twenty-one, from four reactions, seven comments and one
> repost. Figure 9, Query 15, rebuilds the comment thread on that post with a recursive
> CTE: the anchor picks the root comments, the recursive part follows parent_comment_id
> down to the replies, and it returns three roots with two replies indented by depth.

---

## [4:40 — Page 12: Figure 10 (Q24), other queries, 4.3 Views, Figure 11]

**SCREEN:** Pause on Figure 10, scroll through the paragraph below it, then to 4.3 and
Figure 11.

> Figure 10, Query 24, is the application funnel: COUNT(*) FILTER counts every status in
> one pass, plus the offer rate. NovaTech's Data Engineer role has six applications and
> one offer — sixteen point seven percent — but DevOps shows thirty-three percent from
> only three applications, a small sample doing exactly what small samples do. Around it:
> Query 16 uses a double NOT EXISTS to return Robert Miller and Wen Chen as the only
> members who reacted to every post by user 15; Query 19 matches twelve posts for
> "index" through the GIN index; Query 9 ranks members within their location with RANK().
> [cut for 5:00: Query 30 builds monthly sign-up growth across fourteen months.] Then the
> four views — profile, engagement, active jobs and pending connections — so the same
> complex joins aren't rewritten in every query.

---

## [5:14 — Page 13: Figure 12 (Q33, function demo)]

**SCREEN:** Pause on Figure 12.

> Figure 12 is Query 33, the function demo. I called get_or_create_conversation for users
> 1 and 2 and it returned their existing conversation; then for 1 and 15 it created a new
> conversation with both participant rows. Then I rolled back and a final count confirmed
> the new conversation was gone. The sequence had still moved forward, though — because
> sequences don't roll back — and I've noted that in challenges.

---

## [5:32 — Page 14: Figure 13 (Q32), 4.5 notifications, 5.1–5.2]

**SCREEN:** Pause on Figure 13, then scroll into Section 5.

> Figure 13, Query 32 summarises notifications per member with unread counts — eighteen
> in total. Q20 and Q21 show seven unread messages each for Aisha Khan and Robert Miller.
> And the trigger test: inserting a reaction and a comment inside a transaction took
> notifications from eighteen to twenty, then rollback brought it back to eighteen — so
> the triggers do fire, one per event, never for yourself. Section 5 covers the
> challenges: the duplicate connection pair and its LEAST/GREATEST fix, and fixed dates
> going stale, solved by timestamps relative to now().

---

## [6:00 — Pages 15–16: 5.3–5.4, 6 Conclusion, Future Work, References]

**SCREEN:** Scroll through 5.3 and 5.4, slow down on the Conclusion, finish on the
References page.

> 5.3 is the recursive query failing until I actually wrote the RECURSIVE keyword, and
> 5.4 is sequences not rolling back after Query 33 — which is why the seed resets them
> with setval. Conclusion: twenty-six normalised tables, rules enforced in the database,
> thirty-three verified queries each with a screenshot. Future work would be row-level
> security on notifications and messages, a materialised view for post engagement,
> partitioning, and a smarter graph-based recommendation score. References are mostly
> recent sources plus the PostgreSQL 17 documentation. And that's the project — the GitHub
> repo link is on the cover. Thanks for watching.

---

# Delivery notes

- The script starts on **page 3 (Introduction)** as asked. Scroll only as fast as you speak.
- Point at things. When a figure is named, pause on it and let the viewer read the caption.
- Keep the "honestly" and "that's the exclusion doing its job, not a bug" — those are what
  stop it sounding read.
- Lines marked `[cut for 5:00]` are optional. Dropping them saves only about 35 words, so
  the script still runs roughly 7:30 — ask for a tighter cut if the 5-minute limit is firm.
- Re-record a line only if you stumble badly; keep small stumbles, they read as human.

---

# Narration only (for recording, cues stripped)

Full detailed version (1,440 words). Cut tags from above are shown unmarked here.

So I'm starting on the Introduction page. The idea is that a professional network lives on
relationships — a member has skills, connections, posts, jobs — and if that data is wrong
it spreads everywhere. So I built a LinkedIn-style relational database on PostgreSQL 17.4
with twenty-six tables, and I set three objectives: a properly normalised schema, the
important business rules enforced inside the database itself, and analytical queries that
answer real reporting needs. Everything is written as five SQL scripts — schema, indexes,
seed data, views and triggers, then queries — and run in order against the live database.

This is where the design started — Figure 1, the ER diagram. I listed every entity first,
then worked out how they relate in crow's foot notation: the tick is one, the crow's foot
is many. Most relationships are one-to-many, so the foreign key sits on the many side — a
post has one author, a profile belongs to one user. Every many-to-many link became a
junction table in the middle: user_skills, post_hashtags, group_members, job_skills. Three
tables reference themselves — connections joins two users, comments reply to an earlier
comment, and a post can repost an earlier post. And these two composite keys are the ones
worth pointing at: messages references conversation_participants on conversation and
sender, so only participants can message, and endorsements references user_skills on user
and skill, so you can only endorse a skill that member has actually listed.

Table 1 groups the twenty-six tables into seven areas — profiles, network, groups,
content, messaging, jobs, notifications — which kept the schema organised while I was
writing it. Then the design decisions behind it. Skills and hashtags are proper tables,
not comma-separated lists, so common-skill queries are joins, not string parsing. I
deliberately didn't store reaction or comment counts on posts — the v_post_engagement view
recalculates them from the actual rows, so stored numbers can't drift. Notifications is the
one deliberate exception: entity type plus entity id, because one alerts table has to point
at posts, comments, connections and jobs. Under normalisation, every table is in third
normal form — each non-key attribute depends on the whole key, and for junction tables
like user_skills and endorsements that means the whole composite key.

Implementation starts with Script 01. I created the database with UTF-8 so international
names work, created eight enum types first, then all twenty-six tables. I ordered the
tables so every foreign key points at a table that already exists — no circular creation.
The constraints listed here are the rules I cared about: CHECK requester_id <>
addressee_id, so no self-connections; a unique expression index on LEAST and GREATEST, so
the same pair can't connect in both directions; the composite foreign keys on messages and
endorsements; date and salary checks; ON DELETE CASCADE on rows a member owns, RESTRICT on
shared references like companies; and UNIQUE on username, email, and one application per
member per job. When I first loaded my seed data, that pair index actually rejected the
file because I'd seeded both directions — annoying, but it proved the rule fires.

Then Script 02 — the indexing strategy. I added forty-one indexes beyond the primary and
unique keys, seventy-six in total. I didn't index randomly; each one matches a query
pattern. Author plus date on posts for profile timelines, conversation plus sent time on
messages for the inbox, job plus status on applications for the funnel. The partial
indexes only cover rows that matter — pending requests, unread messages, active jobs, group
posts and reposts — so they stay small. And there's a GIN index on the post search vector
for full-text search.

Script 03 loads the sample data. I hand-wrote the first rows for every table, then
generated bulk content inside SQL with generate_series — fifteen members, sixty posts, 125
comments, 265 reactions, eighty-eight messages, eight jobs and twenty-four applications.
Timestamps are relative to now(), so the last-seven-days queries never go stale when the
script is re-run. I also planted edge cases on purpose — a pending request from user 1 to
user 7, a rejected one the other way, an expired job, two dormant accounts — because
otherwise several queries return nothing interesting. And because I inserted explicit ids,
the seed ends by resetting every sequence with setval. Script 04 adds four views, the
stored function get_or_create_conversation, and seven triggers: two maintain updated_at,
and five send notifications for reactions, comments, replies, connection requests and
application changes — always skipping the actor. I created the triggers after seeding so
the notification counts weren't doubled.

Then Script 05 — the thirty-three queries — and Results starts here. Every query was
executed live in psql and the screenshots are captured directly from that run. Query 1
reads the profile view and gives Aisha Khan in one row: headline, location, six
connections, six posts and five skills — the view does the counting and the skill
aggregation behind the scenes. Figure 5 is Query 6, accepted connections for user 1: I
unioned both directions of the connections table, sent and received, into one list.

Figure 6 is Query 4, my CRUD proof: a single transaction that inserts a temporary member,
selects it, updates it, deletes it, and then rolls back — so the seed data is untouched
every time the script runs. Then Figure 7, Query 8 — People You May Know. I built the
accepted-connection graph in a CTE, walked two hops to find candidates, counted distinct
mutual connections for each, and excluded anyone already connected or with a pending or
rejected request. Inês Costa comes out first with three mutuals, Nora Lind second with two,
and Sofia Rossi is absent because her request is still pending — that's the exclusion doing
its job, not a bug.

Figure 8, Query 13: top original posts in the last seven days, ranked by the engagement
score — one point per reaction, two per comment, three per repost. Robert Miller's post on
GIN indexes leads with twenty-one, from four reactions, seven comments and one repost.
Figure 9, Query 15, rebuilds the comment thread on that post with a recursive CTE: the
anchor picks the root comments, the recursive part follows parent_comment_id down to the
replies, and it returns three roots with two replies indented by depth.

Figure 10, Query 24, is the application funnel: COUNT(*) FILTER counts every status in one
pass, plus the offer rate. NovaTech's Data Engineer role has six applications and one offer
— sixteen point seven percent — but DevOps shows thirty-three percent from only three
applications, a small sample doing exactly what small samples do. Around it: Query 16 uses
a double NOT EXISTS to return Robert Miller and Wen Chen as the only members who reacted to
every post by user 15; Query 19 matches twelve posts for "index" through the GIN index;
Query 9 ranks members within their location with RANK(). Query 30 builds monthly sign-up
growth across fourteen months. Then the four views — profile, engagement, active jobs and
pending connections — so the same complex joins aren't rewritten in every query.

Figure 12 is Query 33, the function demo. I called get_or_create_conversation for users 1
and 2 and it returned their existing conversation; then for 1 and 15 it created a new
conversation with both participant rows. Then I rolled back and a final count confirmed the
new conversation was gone. The sequence had still moved forward, though — because
sequences don't roll back — and I've noted that in challenges.

Figure 13, Query 32 summarises notifications per member with unread counts — eighteen in
total. Q20 and Q21 show seven unread messages each for Aisha Khan and Robert Miller. And
the trigger test: inserting a reaction and a comment inside a transaction took
notifications from eighteen to twenty, then rollback brought it back to eighteen — so the
triggers do fire, one per event, never for yourself. Section 5 covers the challenges: the
duplicate connection pair and its LEAST/GREATEST fix, and fixed dates going stale, solved
by timestamps relative to now().

5.3 is the recursive query failing until I actually wrote the RECURSIVE keyword, and 5.4 is
sequences not rolling back after Query 33 — which is why the seed resets them with setval.
Conclusion: twenty-six normalised tables, rules enforced in the database, thirty-three
verified queries each with a screenshot. Future work would be row-level security on
notifications and messages, a materialised view for post engagement, partitioning, and a
smarter graph-based recommendation score. References are mostly recent sources plus the
PostgreSQL 17 documentation. And that's the project — the GitHub repo link is on the
cover. Thanks for watching.
