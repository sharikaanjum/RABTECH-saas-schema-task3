# Normalization and Referential Integrity

## Relationships

| Relationship | Type | How it is implemented |
|---|---|---|
| app_user - user_profile | 1:1 | `user_profile.user_id` is both primary key and foreign key |
| tenant - app_user, project, tag | 1:N | `tenant_id` foreign key in each child table |
| project - task | 1:N | `task.project_id` foreign key |
| app_user - task (assignee) | 1:N, optional | `task.assignee_id`, nullable |
| task - tag | N:M | link table `task_tag` with composite primary key (task_id, tag_id) |

## Normal forms

**1NF:** Every column holds a single atomic value, and every table has a primary key. There are no repeating groups. Tags, for example, are separate rows in `task_tag`, not a comma-separated list in `task`.

**2NF:** There are no partial dependencies. Every table except `task_tag` has a single-column primary key, so a partial dependency is impossible. `task_tag` has no columns beyond its two key columns.

**3NF:** There are no transitive dependencies, so every column depends on its own table's key and nothing else. For example:
- `project` stores only `tenant_id`, never the company name. The name lives once in `tenant`.
- `task` stores `project_id` but not `tenant_id`, because the tenant is already reachable through the project.
- `user_profile` stores no tenant or user name, which are reachable through `app_user`.

## Referential actions

| Foreign key | ON DELETE | ON UPDATE | Reason |
|---|---|---|---|
| app_user.tenant_id, project.tenant_id, tag.tenant_id | CASCADE | CASCADE | Deleting a company removes all of its data |
| user_profile.user_id | CASCADE | CASCADE | A profile cannot exist without its user |
| task.project_id | CASCADE | CASCADE | Tasks belong to a project |
| task.assignee_id | SET NULL | CASCADE | Work must not disappear when a user leaves |
| task_tag.task_id, task_tag.tag_id | CASCADE | CASCADE | Removing a task or tag removes only the link |

The demonstration is in `sql/cascade_demo.sql`.

## Known trade-off

Strict 3NF means `task` does not repeat `tenant_id`, so the foreign keys alone cannot stop a task from being assigned to a user from a different company. Two ways to close that gap are a trigger that compares the tenants, or a denormalized `tenant_id` column in `task` with composite foreign keys. The second one would break strict 3NF, so this design leaves the check to the application layer.
