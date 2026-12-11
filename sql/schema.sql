CREATE TABLE tenant (
    tenant_id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        text NOT NULL UNIQUE,
    plan        text NOT NULL DEFAULT 'free',
    created_at  timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_tenant_plan CHECK (plan IN ('free', 'pro', 'enterprise'))
);

------------------------------------------------------------------------------------------------------------------

CREATE TABLE app_user (
    user_id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id  integer NOT NULL
               REFERENCES tenant (tenant_id)
               ON DELETE CASCADE ON UPDATE CASCADE,
    email      text NOT NULL,
    full_name  text NOT NULL,
    role       text NOT NULL DEFAULT 'member',
    CONSTRAINT chk_user_role CHECK (role IN ('admin', 'member', 'viewer')),
    CONSTRAINT uq_user_email_per_tenant UNIQUE (tenant_id, email)
);

-------------------------------------------------------------------------------------------------------------------

CREATE TABLE user_profile (
    user_id    integer PRIMARY KEY
               REFERENCES app_user (user_id)
               ON DELETE CASCADE ON UPDATE CASCADE,
    phone      text,
    job_title  text NOT NULL,
    bio        text,
    CONSTRAINT chk_profile_phone CHECK (char_length(phone) >= 7)
);

---------------------------------------------------------------------------------------------------------------------

CREATE TABLE project (
    project_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id   integer NOT NULL
                REFERENCES tenant (tenant_id)
                ON DELETE CASCADE ON UPDATE CASCADE,
    name        text NOT NULL,
    status      text NOT NULL DEFAULT 'planned',
    CONSTRAINT chk_project_status
        CHECK (status IN ('planned', 'active', 'completed', 'archived')),
    CONSTRAINT uq_project_name_per_tenant UNIQUE (tenant_id, name)
);

------------------------------------------------------------------------------------------------------------------------

CREATE TABLE task (
    task_id      integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id   integer NOT NULL
                 REFERENCES project (project_id)
                 ON DELETE CASCADE ON UPDATE CASCADE,
    assignee_id  integer
                 REFERENCES app_user (user_id)
                 ON DELETE SET NULL ON UPDATE CASCADE,
    title        text NOT NULL,
    status       text NOT NULL DEFAULT 'todo',
    priority     integer NOT NULL DEFAULT 3,
    due_date     date,
    CONSTRAINT chk_task_status
        CHECK (status IN ('todo', 'in_progress', 'done')),
    CONSTRAINT chk_task_priority
        CHECK (priority BETWEEN 1 AND 5)
);

------------------------------------------------------------------------------------------------------------------------

CREATE TABLE tag (
    tag_id     integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id  integer NOT NULL
               REFERENCES tenant (tenant_id)
               ON DELETE CASCADE ON UPDATE CASCADE,
    name       text NOT NULL,
    CONSTRAINT chk_tag_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT uq_tag_name_per_tenant UNIQUE (tenant_id, name)
);

CREATE TABLE task_tag (
    task_id  integer NOT NULL
             REFERENCES task (task_id)
             ON DELETE CASCADE ON UPDATE CASCADE,
    tag_id   integer NOT NULL
             REFERENCES tag (tag_id)
             ON DELETE CASCADE ON UPDATE CASCADE,
    PRIMARY KEY (task_id, tag_id)
);

-----------------------------------------------------------------------------------------------------------------------

