-- Reset: remove all rows and restart the ID counters
TRUNCATE task_tag, tag, task, project, user_profile, app_user, tenant
    RESTART IDENTITY CASCADE;

-- Tenants (companies)
INSERT INTO tenant (name, plan) VALUES
    ('Acme Logistics',       'enterprise'),
    ('BrightPath Education', 'pro'),
    ('GreenLeaf Clinic',     'free');

-- Users
INSERT INTO app_user (tenant_id, email, full_name, role)
SELECT t.tenant_id, v.email, v.full_name, v.role
FROM (VALUES
    ('Acme Logistics',       'priya@acme.example',        'Priya Nair',   'admin'),
    ('Acme Logistics',       'karthik@acme.example',      'Karthik Raj',  'member'),
    ('Acme Logistics',       'divya@acme.example',        'Divya S',      'viewer'),
    ('BrightPath Education', 'meena@brightpath.example',  'Meena Iyer',   'admin'),
    ('BrightPath Education', 'arjun@brightpath.example',  'Arjun Das',    'member'),
    ('GreenLeaf Clinic',     'farah@greenleaf.example',   'Farah Khan',   'admin'),
    ('GreenLeaf Clinic',     'john@greenleaf.example',    'John Mathew',  'member')
) AS v(tenant_name, email, full_name, role)
JOIN tenant t ON t.name = v.tenant_name;

-- User profiles (1:1, one per user)
INSERT INTO user_profile (user_id, phone, job_title, bio)
SELECT u.user_id, v.phone, v.job_title, v.bio
FROM (VALUES
    ('priya@acme.example',       '9840011223', 'Operations Head',    'Leads fleet and warehouse operations.'),
    ('karthik@acme.example',     '9841122334', 'Backend Developer',  'Builds the tracking services.'),
    ('divya@acme.example',       NULL,         'Finance Analyst',    NULL),
    ('meena@brightpath.example', '9444455667', 'Program Director',   'Owns the course catalogue.'),
    ('arjun@brightpath.example', NULL,         'Content Designer',   'Designs course material.'),
    ('farah@greenleaf.example',  '9003344556', 'Clinic Manager',     NULL),
    ('john@greenleaf.example',   '9003344557', 'Frontend Developer', 'Builds the patient-facing forms.')
) AS v(email, phone, job_title, bio)
JOIN app_user u ON u.email = v.email;

-- Projects
INSERT INTO project (tenant_id, name, status)
SELECT t.tenant_id, v.name, v.status
FROM (VALUES
    ('Acme Logistics',       'Fleet Tracking Portal',       'active'),
    ('Acme Logistics',       'Warehouse Automation',        'planned'),
    ('BrightPath Education', 'Online Course Platform',      'active'),
    ('BrightPath Education', 'Student Feedback Survey',     'completed'),
    ('GreenLeaf Clinic',     'Patient Appointment System',  'active')
) AS v(tenant_name, name, status)
JOIN tenant t ON t.name = v.tenant_name;

-- Tasks (assignee is optional)
INSERT INTO task (project_id, assignee_id, title, status, priority, due_date)
SELECT p.project_id, u.user_id, v.title, v.status, v.priority, v.due::date
FROM (VALUES
    ('Fleet Tracking Portal',      'karthik@acme.example',     'Design GPS data model',     'done',        1, '2026-12-05'),
    ('Fleet Tracking Portal',      'karthik@acme.example',     'Build live map view',       'in_progress', 2, '2026-12-28'),
    ('Fleet Tracking Portal',      'priya@acme.example',       'Review vendor contract',    'todo',        3, '2026-12-15'),
    ('Fleet Tracking Portal',      NULL,                       'Write user manual',         'todo',        4, NULL),
    ('Warehouse Automation',       'priya@acme.example',       'Survey warehouse layout',   'todo',        3, '2027-01-10'),
    ('Online Course Platform',     'arjun@brightpath.example', 'Create course templates',   'in_progress', 2, '2026-12-22'),
    ('Online Course Platform',     'meena@brightpath.example', 'Approve pricing plan',      'done',        2, '2026-12-01'),
    ('Online Course Platform',     NULL,                       'Set up payment gateway',    'todo',        1, '2027-01-05'),
    ('Student Feedback Survey',    'arjun@brightpath.example', 'Analyse survey results',    'done',        3, '2026-11-30'),
    ('Patient Appointment System', 'john@greenleaf.example',   'Build booking form',        'in_progress', 2, '2026-12-18'),
    ('Patient Appointment System', 'farah@greenleaf.example',  'Define clinic hours rules', 'todo',        3, '2026-12-12')
) AS v(project_name, assignee, title, status, priority, due)
JOIN project p ON p.name = v.project_name
LEFT JOIN app_user u ON u.email = v.assignee;

-- Tags (each company has its own; "urgent" exists in two companies)
INSERT INTO tag (tenant_id, name)
SELECT t.tenant_id, v.name
FROM (VALUES
    ('Acme Logistics',       'urgent'),
    ('Acme Logistics',       'backend'),
    ('Acme Logistics',       'documentation'),
    ('BrightPath Education', 'urgent'),
    ('BrightPath Education', 'content'),
    ('GreenLeaf Clinic',     'frontend'),
    ('GreenLeaf Clinic',     'compliance')
) AS v(tenant_name, name)
JOIN tenant t ON t.name = v.tenant_name;

-- Task-tag links (N:M); the tag is looked up inside the task's own company
INSERT INTO task_tag (task_id, tag_id)
SELECT tk.task_id, tg.tag_id
FROM (VALUES
    ('Design GPS data model',     'backend'),
    ('Build live map view',       'backend'),
    ('Build live map view',       'urgent'),
    ('Review vendor contract',    'urgent'),
    ('Write user manual',         'documentation'),
    ('Create course templates',   'content'),
    ('Set up payment gateway',    'urgent'),
    ('Build booking form',        'frontend'),
    ('Define clinic hours rules', 'compliance')
) AS v(task_title, tag_name)
JOIN task tk    ON tk.title = v.task_title
JOIN project p  ON p.project_id = tk.project_id
JOIN tag tg     ON tg.name = v.tag_name AND tg.tenant_id = p.tenant_id;
