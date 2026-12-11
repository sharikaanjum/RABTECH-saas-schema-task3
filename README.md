# Relational Schema Modeling & 3NF Normalization

RabTech Academy SQL internship, Task 3. A multi-tenant project-management database in PostgreSQL: 7 tables in 3rd Normal Form, with 1:1, 1:N and N:M relationships and cascading referential actions.

## Repository structure

| File | Contents |
|---|---|
| `docs/er-diagram.png` | ER diagram image |
| `docs/er-diagram.md` | ER diagram source (Mermaid) |
| `docs/normalization.md` | 3NF explanation and referential actions |
| `sql/schema.sql` | CREATE TABLE statements with primary keys, foreign keys, CHECK and NOT NULL |
| `sql/seed_data.sql` | Repeatable seed data for all 7 tables |
| `sql/cascade_demo.sql` | Demonstration of ON DELETE CASCADE, ON UPDATE CASCADE and SET NULL |

## How to run

Create an empty PostgreSQL database, then run in this order:

```bash
psql -d saas_db -f sql/schema.sql
psql -d saas_db -f sql/seed_data.sql
psql -d saas_db -f sql/cascade_demo.sql
```

The cascade demo is meant to be run part by part. See the comments in the file.

## Expected row counts after seeding

tenant 3, app_user 7, user_profile 7, project 5, task 11, tag 7, task_tag 9
