-- 喜筹 Wedding OS
-- P0 数据库建表 SQL 草案
-- 假设数据库为 PostgreSQL 15+

create extension if not exists pgcrypto;

create table if not exists users (
  id bigserial primary key,
  user_no varchar(64) not null unique,
  phone varchar(32) unique,
  email varchar(128) unique,
  status varchar(32) not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (phone is not null or email is not null)
);

create table if not exists user_profiles (
  id bigserial primary key,
  user_id bigint not null unique references users(id),
  nickname varchar(64) not null,
  avatar_url text,
  city varchar(64),
  bio text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists wedding_profiles (
  id bigserial primary key,
  user_id bigint not null unique references users(id),
  partner_name varchar(128),
  city varchar(64),
  budget numeric(12, 2) not null default 0,
  guest_count integer not null default 0,
  style_tags_json jsonb not null default '[]'::jsonb,
  wedding_date_start date,
  wedding_date_end date,
  default_plan_id bigint,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists wedding_plans (
  id bigserial primary key,
  owner_user_id bigint not null references users(id),
  profile_id bigint references wedding_profiles(id),
  name varchar(128) not null,
  city varchar(64),
  budget numeric(12, 2) not null default 0,
  guest_count integer not null default 0,
  style_tags_json jsonb not null default '[]'::jsonb,
  wedding_date date,
  status varchar(32) not null default 'active',
  source_type varchar(32) not null default 'manual',
  source_template_id bigint,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_wedding_plans_owner_status
  on wedding_plans(owner_user_id, status);

create table if not exists plan_stages (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  title varchar(128) not null,
  description text,
  sort_order integer not null default 0,
  status varchar(32) not null default 'todo',
  start_date date,
  end_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_plan_stages_plan_sort
  on plan_stages(plan_id, sort_order);

create table if not exists plan_tasks (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  stage_id bigint references plan_stages(id) on delete set null,
  title varchar(256) not null,
  description text,
  priority varchar(32) not null default 'medium',
  status varchar(32) not null default 'todo',
  assignee_user_id bigint references users(id),
  due_date date,
  source_type varchar(32) not null default 'manual',
  ai_generated boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_plan_tasks_plan_stage_status_due
  on plan_tasks(plan_id, stage_id, status, due_date);

create table if not exists plan_subtasks (
  id bigserial primary key,
  task_id bigint not null references plan_tasks(id) on delete cascade,
  title varchar(256) not null,
  status varchar(32) not null default 'todo',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists plan_collaborators (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  user_id bigint not null references users(id),
  role varchar(32) not null default 'viewer',
  status varchar(32) not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(plan_id, user_id)
);

create table if not exists budget_items (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  name varchar(128) not null,
  category_code varchar(64),
  planned_amount numeric(12, 2) not null default 0,
  spent_amount numeric(12, 2) not null default 0,
  currency varchar(8) not null default 'CNY',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_budget_items_plan
  on budget_items(plan_id);

create table if not exists purchase_items (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  task_id bigint references plan_tasks(id) on delete set null,
  name varchar(128) not null,
  category_code varchar(64),
  status varchar(32) not null default 'wishlist',
  planned_amount numeric(12, 2) not null default 0,
  actual_amount numeric(12, 2) not null default 0,
  platform_code varchar(64),
  external_url text,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_purchase_items_plan_status_category
  on purchase_items(plan_id, status, category_code);

create table if not exists plan_records (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  author_user_id bigint not null references users(id),
  record_type varchar(32) not null default 'note',
  title varchar(256) not null,
  content text not null,
  visibility varchar(32) not null default 'private',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists plan_files (
  id bigserial primary key,
  plan_id bigint not null references wedding_plans(id) on delete cascade,
  uploader_user_id bigint not null references users(id),
  file_name varchar(256) not null,
  file_type varchar(64),
  storage_key text not null,
  file_size bigint not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists shared_templates (
  id bigserial primary key,
  source_plan_id bigint not null references wedding_plans(id),
  owner_user_id bigint not null references users(id),
  title varchar(256) not null,
  description text,
  share_type varchar(32) not null default 'template',
  visibility varchar(32) not null default 'public',
  review_status varchar(32) not null default 'pending_review',
  fork_count integer not null default 0,
  favorite_count integer not null default 0,
  template_snapshot_json jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_shared_templates_review_visibility_fork
  on shared_templates(review_status, visibility, fork_count desc);

create table if not exists fork_relations (
  id bigserial primary key,
  source_template_id bigint not null references shared_templates(id),
  source_plan_id bigint references wedding_plans(id),
  target_plan_id bigint not null references wedding_plans(id),
  operator_user_id bigint not null references users(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_fork_relations_operator
  on fork_relations(operator_user_id, created_at desc);

create table if not exists community_posts (
  id bigserial primary key,
  author_user_id bigint not null references users(id),
  related_plan_id bigint references wedding_plans(id) on delete set null,
  related_template_id bigint references shared_templates(id) on delete set null,
  post_type varchar(32) not null default 'note',
  title varchar(256) not null,
  summary text,
  content text not null,
  cover_url text,
  visibility varchar(32) not null default 'public',
  review_status varchar(32) not null default 'pending_review',
  like_count integer not null default 0,
  favorite_count integer not null default 0,
  comment_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_community_posts_review_visibility_created
  on community_posts(review_status, visibility, created_at desc);

create table if not exists post_comments (
  id bigserial primary key,
  post_id bigint not null references community_posts(id) on delete cascade,
  user_id bigint not null references users(id),
  content text not null,
  status varchar(32) not null default 'visible',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists post_likes (
  id bigserial primary key,
  post_id bigint not null references community_posts(id) on delete cascade,
  user_id bigint not null references users(id),
  created_at timestamptz not null default now(),
  unique(post_id, user_id)
);

create table if not exists post_favorites (
  id bigserial primary key,
  post_id bigint not null references community_posts(id) on delete cascade,
  user_id bigint not null references users(id),
  created_at timestamptz not null default now(),
  unique(post_id, user_id)
);

create table if not exists ai_jobs (
  id bigserial primary key,
  user_id bigint not null references users(id),
  plan_id bigint references wedding_plans(id) on delete set null,
  job_type varchar(64) not null,
  source_type varchar(32) not null,
  input_payload_json jsonb not null default '{}'::jsonb,
  output_payload_json jsonb,
  status varchar(32) not null default 'pending',
  error_message text,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_ai_jobs_user_type_status_created
  on ai_jobs(user_id, job_type, status, created_at desc);

create table if not exists ai_prompt_versions (
  id bigserial primary key,
  scene_code varchar(64) not null,
  version_no integer not null,
  prompt_content text not null,
  status varchar(32) not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(scene_code, version_no)
);

create table if not exists almanac_profiles (
  id bigserial primary key,
  user_id bigint not null references users(id),
  groom_birth_calendar_type varchar(16) not null,
  groom_birth_date date not null,
  groom_birth_time varchar(16),
  bride_birth_calendar_type varchar(16) not null,
  bride_birth_date date not null,
  bride_birth_time varchar(16),
  encrypted_payload bytea,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_almanac_profiles_user
  on almanac_profiles(user_id, created_at desc);

create table if not exists almanac_recommendations (
  id bigserial primary key,
  user_id bigint not null references users(id),
  plan_id bigint references wedding_plans(id) on delete set null,
  almanac_profile_id bigint not null references almanac_profiles(id),
  date_range_start date not null,
  date_range_end date not null,
  preferences_json jsonb not null default '{}'::jsonb,
  recommendation_result_json jsonb not null default '{}'::jsonb,
  selected_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_almanac_recommendations_user_created
  on almanac_recommendations(user_id, created_at desc);

create table if not exists almanac_rule_configs (
  id bigserial primary key,
  rule_code varchar(64) not null unique,
  rule_name varchar(128) not null,
  rule_content_json jsonb not null default '{}'::jsonb,
  status varchar(32) not null default 'active',
  version_no integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists review_tasks (
  id bigserial primary key,
  biz_type varchar(32) not null,
  biz_id bigint not null,
  review_status varchar(32) not null default 'pending_review',
  reviewer_user_id bigint references users(id),
  remark text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_review_tasks_biz_status
  on review_tasks(biz_type, review_status, created_at desc);

create table if not exists audit_logs (
  id bigserial primary key,
  operator_user_id bigint references users(id),
  biz_type varchar(32) not null,
  biz_id bigint,
  action varchar(64) not null,
  request_payload_json jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_audit_logs_operator_biz
  on audit_logs(operator_user_id, biz_type, created_at desc);

alter table wedding_profiles
  add constraint fk_wedding_profiles_default_plan
  foreign key (default_plan_id) references wedding_plans(id) deferrable initially deferred;

alter table wedding_plans
  add constraint fk_wedding_plans_source_template
  foreign key (source_template_id) references shared_templates(id) deferrable initially deferred;

-- 说明：
-- 1. almanac_profiles 建议在应用层做字段加密，encrypted_payload 可存完整密文。
-- 2. Fork 时禁止复制：实际支出、生辰信息、私密记录、协作者、附件。
-- 3. 若后续引入 RLS，可按 plan_id / owner_user_id 做行级权限控制。
