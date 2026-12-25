-- Mithril project module: reference data model (PostgreSQL).
-- Map this onto the company OS. Reuse its user, client and file tables if they exist;
-- do not create a second copy. Names may follow the host conventions, but keep the rules:
--   * every status change, approval and permission change is written to audit_event
--   * issued revisions and gate decisions are never updated or deleted
--   * money is stored with its currency and is never added across currencies without a dated rate

CREATE SCHEMA IF NOT EXISTS pm;
SET search_path = pm;

-- People ---------------------------------------------------------------------
CREATE TABLE app_user (              -- replace with the company OS user table
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name text NOT NULL,
  email text UNIQUE,
  company_role text NOT NULL CHECK (company_role IN ('ceo','board','finance','bd','employee','external','admin')),
  capacity_hours_week numeric(5,1) NOT NULL DEFAULT 40 CHECK (capacity_hours_week >= 0),
  is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE client (                -- replace with the company OS client table
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (code ~ '^[A-Z0-9]{2,10}$'),
  name text NOT NULL,
  care_mode text NOT NULL DEFAULT 'brother' CHECK (care_mode IN ('brother','professional'))  -- MTH-QMS-STD-002
);

-- Gate templates -------------------------------------------------------------
CREATE TABLE gate_template (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_type text NOT NULL,
  version int NOT NULL,
  basis text NOT NULL,               -- for example MTH-QMS-STD-001
  approved boolean NOT NULL DEFAULT false,
  UNIQUE (project_type, version)
);
CREATE TABLE gate_template_step (
  template_id uuid NOT NULL REFERENCES gate_template ON DELETE CASCADE,
  seq int NOT NULL,
  code text NOT NULL,
  stage_name text NOT NULL,
  approver_role text NOT NULL,
  exit_criteria jsonb NOT NULL CHECK (jsonb_typeof(exit_criteria) = 'array'),
  PRIMARY KEY (template_id, seq)
);

-- Projects -------------------------------------------------------------------
CREATE TABLE project (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (code ~ '^[A-Z0-9]{2,12}$'),
  name text NOT NULL,
  business_unit text NOT NULL CHECK (business_unit IN ('engineering','manufacturing','corporate')),
  project_type text NOT NULL,
  client_id uuid REFERENCES client,  -- null only for internal projects
  parent_id uuid REFERENCES project, -- programme that holds this project
  gate_template_id uuid NOT NULL REFERENCES gate_template,
  lead_id uuid NOT NULL REFERENCES app_user,
  checker_id uuid REFERENCES app_user,
  status text NOT NULL DEFAULT 'proposed' CHECK (status IN ('proposed','active','on_hold','closing','closed','cancelled','not_won')),
  confidentiality text NOT NULL DEFAULT 'internal' CHECK (confidentiality IN ('internal','restricted')),
  start_date date, baseline_finish date, forecast_finish date,
  baseline_locked_at timestamptz,
  client_reference text,
  version int NOT NULL DEFAULT 1,    -- optimistic locking
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (parent_id IS DISTINCT FROM id),
  CHECK (checker_id IS DISTINCT FROM lead_id),
  CHECK (client_id IS NOT NULL OR business_unit = 'corporate')
);
CREATE TABLE project_member (
  project_id uuid NOT NULL REFERENCES project ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES app_user,
  project_role text NOT NULL CHECK (project_role IN ('lead','engineer','checker','bd','controller','viewer')),
  can_see_financials boolean NOT NULL DEFAULT false,
  budget_hours numeric(8,1) CHECK (budget_hours >= 0),
  access_until date,
  PRIMARY KEY (project_id, user_id, project_role)
);

CREATE TABLE gate (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project ON DELETE CASCADE,
  seq int NOT NULL, code text NOT NULL, stage_name text NOT NULL,
  target_date date,
  state text NOT NULL DEFAULT 'locked' CHECK (state IN ('locked','open','submitted','passed','passed_with_conditions','returned')),
  UNIQUE (project_id, seq)
);
CREATE TABLE gate_criterion (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gate_id uuid NOT NULL REFERENCES gate ON DELETE CASCADE,
  text text NOT NULL,
  result text NOT NULL DEFAULT 'open' CHECK (result IN ('open','met','waived')),
  evidence_file_id uuid, note text,
  waived_by uuid REFERENCES app_user,
  CHECK (result <> 'waived' OR (waived_by IS NOT NULL AND note IS NOT NULL))
);
CREATE TABLE gate_decision (          -- append only
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gate_id uuid NOT NULL REFERENCES gate,
  decision text NOT NULL CHECK (decision IN ('pass','pass_with_conditions','return')),
  reason text NOT NULL, conditions text,
  decided_by uuid NOT NULL REFERENCES app_user,
  decided_at timestamptz NOT NULL DEFAULT now(),
  CHECK (decision <> 'pass_with_conditions' OR conditions IS NOT NULL)
);

-- Work -----------------------------------------------------------------------
CREATE TABLE task (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project ON DELETE CASCADE,
  parent_id uuid REFERENCES task, gate_id uuid REFERENCES gate,
  kind text NOT NULL DEFAULT 'task' CHECK (kind IN ('task','milestone','deliverable')),
  title text NOT NULL, description text,
  owner_id uuid REFERENCES app_user,
  status text NOT NULL DEFAULT 'todo' CHECK (status IN ('todo','doing','blocked','review','done','cancelled')),
  blocked_reason text,
  priority text NOT NULL DEFAULT 'normal' CHECK (priority IN ('low','normal','high')),
  baseline_start date, baseline_finish date, start_date date, due_date date, done_at timestamptz,
  budget_hours numeric(8,1) CHECK (budget_hours >= 0),
  percent_complete int NOT NULL DEFAULT 0 CHECK (percent_complete BETWEEN 0 AND 100),
  sort_order numeric NOT NULL DEFAULT 0, version int NOT NULL DEFAULT 1,
  CHECK (due_date >= start_date),
  CHECK (status <> 'blocked' OR blocked_reason IS NOT NULL)
);
CREATE TABLE task_dependency (
  predecessor_id uuid NOT NULL REFERENCES task ON DELETE CASCADE,
  successor_id uuid NOT NULL REFERENCES task ON DELETE CASCADE,
  type text NOT NULL DEFAULT 'FS' CHECK (type IN ('FS','SS','FF','SF')),
  lag_days int NOT NULL DEFAULT 0,
  PRIMARY KEY (predecessor_id, successor_id), CHECK (predecessor_id <> successor_id)
);
CREATE TABLE time_entry (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES app_user, project_id uuid NOT NULL REFERENCES project,
  task_id uuid REFERENCES task, work_date date NOT NULL,
  hours numeric(4,2) NOT NULL CHECK (hours > 0 AND hours <= 24), note text,
  state text NOT NULL DEFAULT 'draft' CHECK (state IN ('draft','submitted','approved','returned')),
  approved_by uuid REFERENCES app_user, CHECK (approved_by IS DISTINCT FROM user_id)
);

-- Registers: one table, one ID sequence per project and type ------------------
CREATE TABLE register_item (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project ON DELETE CASCADE,
  type text NOT NULL CHECK (type IN ('DEP','CRS','RSK','ISS','DEC','ACT','DRQ','CHG','CAR','PRD')),
  number int NOT NULL,               -- shown as DEP-01
  title text NOT NULL, status text NOT NULL,
  owner_id uuid REFERENCES app_user, external_owner text, due_date date,
  data jsonb NOT NULL DEFAULT '{}',  -- type-specific fields, checked against seed/register_types.json
  linked_item_id uuid REFERENCES register_item,
  created_by uuid NOT NULL REFERENCES app_user, created_at timestamptz NOT NULL DEFAULT now(),
  version int NOT NULL DEFAULT 1, UNIQUE (project_id, type, number)
);

-- Files and controlled documents ---------------------------------------------
CREATE TABLE file_object (            -- replace with the company OS file table
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid REFERENCES project, folder text NOT NULL, file_name text NOT NULL,
  mime_type text NOT NULL, size_bytes bigint NOT NULL, sha256 char(64) NOT NULL, storage_key text NOT NULL UNIQUE,
  uploaded_by uuid NOT NULL REFERENCES app_user, uploaded_at timestamptz NOT NULL DEFAULT now(), deleted_at timestamptz
);
ALTER TABLE gate_criterion ADD FOREIGN KEY (evidence_file_id) REFERENCES file_object;
CREATE TABLE document_template (
  code text NOT NULL, version int NOT NULL, name text NOT NULL, file_id uuid REFERENCES file_object,
  tag_manifest jsonb NOT NULL, client_facing boolean NOT NULL, is_current boolean NOT NULL DEFAULT false,
  PRIMARY KEY (code, version)
);
CREATE UNIQUE INDEX one_current_template ON document_template (code) WHERE is_current;
CREATE TABLE document (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project,
  document_no text NOT NULL UNIQUE CHECK (document_no ~ '^MTH(-[A-Z0-9]+){2,6}$'),
  type_code text NOT NULL, title text NOT NULL,
  template_code text, template_version int,
  FOREIGN KEY (template_code, template_version) REFERENCES document_template (code, version)
);
CREATE TABLE document_revision (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  document_id uuid NOT NULL REFERENCES document,
  revision text NOT NULL CHECK (revision ~ '^([A-Z]|[0-9]{1,2})$'),
  route text NOT NULL DEFAULT 'controlled' CHECK (route IN ('controlled','internal')),  -- see 05_DOCUMENT_ENGINE.md
  state text NOT NULL DEFAULT 'draft' CHECK (state IN ('draft','in_check','checked','in_approval','issued','superseded','withdrawn')),
  prepared_by uuid NOT NULL REFERENCES app_user, checked_by uuid REFERENCES app_user, approved_by uuid REFERENCES app_user,
  source_file_id uuid REFERENCES file_object, pdf_file_id uuid REFERENCES file_object,
  merge_data jsonb, content_sha256 char(64), change_note text, issue_date date, issued_at timestamptz,
  UNIQUE (document_id, revision),
  CHECK (checked_by IS DISTINCT FROM prepared_by OR checked_by IS NULL),
  CHECK (state <> 'issued' OR route = 'internal' OR (checked_by IS NOT NULL AND approved_by IS NOT NULL)),
  CHECK (state <> 'issued' OR (pdf_file_id IS NOT NULL AND content_sha256 IS NOT NULL AND issue_date IS NOT NULL))
);
CREATE UNIQUE INDEX one_issued_revision ON document_revision (document_id) WHERE state = 'issued';
CREATE TABLE document_approval (      -- append only; ties the person to the exact content
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  revision_id uuid NOT NULL REFERENCES document_revision,
  step text NOT NULL CHECK (step IN ('check','approve')), decision text NOT NULL CHECK (decision IN ('accept','return')),
  user_id uuid NOT NULL REFERENCES app_user, content_sha256 char(64) NOT NULL, comment text,
  reauthenticated_at timestamptz NOT NULL, decided_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE document_counter (project_id uuid NOT NULL REFERENCES project, type_code text NOT NULL, last_no int NOT NULL, PRIMARY KEY (project_id, type_code));

-- Commercial: separate table so access can be denied as a whole ---------------
CREATE TABLE commercial_line (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('contract','change','milestone','invoice','receipt','cost')),
  description text NOT NULL, gate_id uuid REFERENCES gate,
  amount_minor bigint NOT NULL, currency char(3) NOT NULL, vat_included boolean NOT NULL DEFAULT false,
  due_date date, event_date date, settles_id uuid REFERENCES commercial_line
);

-- Reporting and control -------------------------------------------------------
CREATE TABLE health_report (          -- append only
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES project, period_end date NOT NULL,
  computed jsonb NOT NULL,           -- result of each rule in seed/health_rules.json with its inputs
  overall text NOT NULL CHECK (overall IN ('good','watch','bad','unknown')),
  override text CHECK (override IN ('good','watch','bad')), override_reason text,
  summary text NOT NULL, published_by uuid NOT NULL REFERENCES app_user, published_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (project_id, period_end), CHECK (override IS NULL OR override_reason IS NOT NULL)
);
CREATE TABLE comment (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), entity_type text NOT NULL, entity_id uuid NOT NULL,
  project_id uuid REFERENCES project, author_id uuid NOT NULL REFERENCES app_user, body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(), edited_at timestamptz, deleted_at timestamptz
);
CREATE TABLE audit_event (            -- append only
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, at timestamptz NOT NULL DEFAULT now(),
  actor_id uuid REFERENCES app_user, project_id uuid, action text NOT NULL,
  entity_type text NOT NULL, entity_id uuid, before jsonb, after jsonb, request_id text
);

-- Append-only and issued-document protection ----------------------------------
CREATE FUNCTION forbid_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION '% is append only', TG_TABLE_NAME; END $$;
CREATE TRIGGER t1 BEFORE UPDATE OR DELETE ON audit_event FOR EACH ROW EXECUTE FUNCTION forbid_change();
CREATE TRIGGER t1 BEFORE UPDATE OR DELETE ON gate_decision FOR EACH ROW EXECUTE FUNCTION forbid_change();
CREATE TRIGGER t1 BEFORE UPDATE OR DELETE ON document_approval FOR EACH ROW EXECUTE FUNCTION forbid_change();
CREATE TRIGGER t1 BEFORE UPDATE OR DELETE ON health_report FOR EACH ROW EXECUTE FUNCTION forbid_change();

CREATE FUNCTION protect_issued() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.state NOT IN ('issued','superseded','withdrawn') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  IF TG_OP = 'UPDATE' AND OLD.state = 'issued' AND NEW.state IN ('superseded','withdrawn')
     AND to_jsonb(NEW) - 'state' = to_jsonb(OLD) - 'state' THEN RETURN NEW; END IF;
  RAISE EXCEPTION 'issued revisions cannot be changed; create a new revision';
END $$;
CREATE TRIGGER t1 BEFORE UPDATE OR DELETE ON document_revision FOR EACH ROW EXECUTE FUNCTION protect_issued();

CREATE INDEX ON task (project_id, status); CREATE INDEX ON task (owner_id, due_date) WHERE status NOT IN ('done','cancelled');
CREATE INDEX ON register_item (project_id, type, status); CREATE INDEX ON register_item (owner_id, due_date);
CREATE INDEX ON project_member (user_id); CREATE INDEX ON time_entry (project_id, work_date);
CREATE INDEX ON audit_event (project_id, at DESC); CREATE INDEX ON comment (entity_type, entity_id);
