erDiagram
    TENANT ||--o{ APP_USER : employs
    TENANT ||--o{ PROJECT : owns
    TENANT ||--o{ TAG : defines
    APP_USER ||--|| USER_PROFILE : has
    PROJECT ||--o{ TASK : contains
    APP_USER |o--o{ TASK : "assigned to"
    TASK ||--o{ TASK_TAG : has
    TAG ||--o{ TASK_TAG : labels

    TENANT {
        int tenant_id PK
        text name UK
        text plan
        timestamptz created_at
    }
    APP_USER {
        int user_id PK
        int tenant_id FK
        text email
        text full_name
        text role
    }
    USER_PROFILE {
        int user_id PK, FK
        text phone
        text job_title
        text bio
    }
    PROJECT {
        int project_id PK
        int tenant_id FK
        text name
        text status
    }
    TASK {
        int task_id PK
        int project_id FK
        int assignee_id FK
        text title
        text status
        int priority
        date due_date
    }
    TAG {
        int tag_id PK
        int tenant_id FK
        text name
    }
    TASK_TAG {
        int task_id PK, FK
        int tag_id PK, FK
    }
