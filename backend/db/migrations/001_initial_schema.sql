create extension if not exists pgcrypto;
create extension if not exists vector;

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  phone varchar(32) unique,
  email varchar(128) unique,
  status varchar(32) not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (phone is not null or email is not null)
);

create table if not exists user_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references users(id) on delete cascade,
  nickname varchar(64) not null,
  avatar_url text,
  city varchar(64),
  bio text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists wedding_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references users(id) on delete cascade,
  partner_name varchar(128),
  city varchar(64),
  budget numeric(12, 2) not null default 0,
  guest_count integer not null default 0,
  style_tags jsonb not null default '[]'::jsonb,
  wedding_date_start date,
  wedding_date_end date,
  default_plan_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists wedding_plans (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references users(id),
  profile_id uuid references wedding_profiles(id),
  title varchar(128) not null,
  city varchar(64),
  guest_count integer not null default 0,
  budget_total numeric(12, 2) not null default 0,
  theme varchar(128),
  wedding_date date,
  source_type varchar(32) not null default 'manual',
  source_template_id uuid,
  status varchar(32) not null default 'active',
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_wedding_plans_owner_status
  on wedding_plans(owner_user_id, status, updated_at desc);

create table if not exists plan_stages (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  title varchar(128) not null,
  sort_order integer not null default 0,
  status varchar(32) not null default 'notStarted',
  start_date date,
  due_date date,
  summary text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_plan_stages_plan_sort
  on plan_stages(plan_id, sort_order);

create table if not exists plan_tasks (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  stage_id uuid references plan_stages(id) on delete cascade,
  title varchar(256) not null,
  detail text,
  due_date date,
  status varchar(32) not null default 'todo',
  priority varchar(32) not null default 'normal',
  assignee_user_id uuid references users(id),
  assignee_label varchar(64),
  checklist jsonb not null default '[]'::jsonb,
  notes text,
  linked_purchase_item_ids uuid[] not null default '{}',
  source_type varchar(32) not null default 'manual',
  ai_generated boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_plan_tasks_plan_stage_status_due
  on plan_tasks(plan_id, stage_id, status, due_date);

create table if not exists plan_subtasks (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references plan_tasks(id) on delete cascade,
  title varchar(256) not null,
  status varchar(32) not null default 'todo',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists plan_collaborators (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  role varchar(32) not null default 'viewer',
  status varchar(32) not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(plan_id, user_id)
);

create table if not exists budget_categories (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  name varchar(128) not null,
  planned_amount numeric(12, 2) not null default 0,
  spent_amount numeric(12, 2) not null default 0,
  currency_code varchar(8) not null default 'CNY',
  accent_token varchar(32),
  notes text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_budget_categories_plan
  on budget_categories(plan_id, sort_order);

create table if not exists purchase_items (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  task_id uuid references plan_tasks(id) on delete set null,
  linked_budget_category_id uuid references budget_categories(id) on delete set null,
  title varchar(128) not null,
  category_name varchar(64),
  status varchar(32) not null default 'notStarted',
  quantity integer not null default 1,
  unit_price numeric(12, 2) not null default 0,
  platform_name varchar(64),
  source_url text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_purchase_items_plan_status_category
  on purchase_items(plan_id, status, category_name);

create table if not exists plan_records (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  author_user_id uuid not null references users(id),
  record_type varchar(32) not null default 'note',
  title varchar(256) not null,
  content text not null,
  visibility varchar(32) not null default 'private',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists plan_files (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references wedding_plans(id) on delete cascade,
  uploader_user_id uuid not null references users(id),
  file_name varchar(256) not null,
  file_type varchar(64),
  storage_key text not null,
  file_size bigint not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists shared_templates (
  id uuid primary key default gen_random_uuid(),
  source_plan_id uuid not null references wedding_plans(id),
  owner_user_id uuid not null references users(id),
  title varchar(256) not null,
  subtitle text,
  city varchar(64),
  budget_range varchar(64),
  guest_count_range varchar(64),
  style_tags jsonb not null default '[]'::jsonb,
  stage_count integer not null default 0,
  task_count integer not null default 0,
  fork_count integer not null default 0,
  visibility varchar(32) not null default 'publicTemplate',
  review_status varchar(32) not null default 'pendingReview',
  author_name varchar(64),
  cover_image_name varchar(128),
  template_snapshot jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_shared_templates_review_visibility_fork
  on shared_templates(review_status, visibility, fork_count desc);

create table if not exists fork_relations (
  id uuid primary key default gen_random_uuid(),
  source_template_id uuid not null references shared_templates(id),
  source_plan_id uuid references wedding_plans(id),
  target_plan_id uuid not null references wedding_plans(id),
  operator_user_id uuid not null references users(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_fork_relations_operator
  on fork_relations(operator_user_id, created_at desc);

create table if not exists community_posts (
  id uuid primary key default gen_random_uuid(),
  author_user_id uuid not null references users(id),
  related_plan_id uuid references wedding_plans(id) on delete set null,
  related_template_id uuid references shared_templates(id) on delete set null,
  post_type varchar(32) not null default 'note',
  title varchar(256) not null,
  excerpt text,
  content text,
  cover_image_name varchar(128),
  visibility varchar(32) not null default 'public',
  review_status varchar(32) not null default 'pendingReview',
  like_count integer not null default 0,
  comment_count integer not null default 0,
  save_count integer not null default 0,
  tags jsonb not null default '[]'::jsonb,
  embedding vector(1536),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_community_posts_review_visibility_created
  on community_posts(review_status, visibility, created_at desc);

create table if not exists post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references community_posts(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  content text not null,
  status varchar(32) not null default 'visible',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists post_likes (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references community_posts(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(post_id, user_id)
);

create table if not exists post_favorites (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references community_posts(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(post_id, user_id)
);

create table if not exists ai_jobs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete set null,
  plan_id uuid references wedding_plans(id) on delete set null,
  job_type varchar(64) not null,
  source_type varchar(64) not null,
  status varchar(32) not null default 'pending',
  progress integer not null default 0,
  input_payload jsonb not null default '{}'::jsonb,
  output_payload jsonb,
  error_message text,
  prompt_version varchar(64),
  model_name varchar(128),
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_ai_jobs_user_status_created
  on ai_jobs(user_id, status, created_at desc);

create table if not exists ai_prompt_versions (
  id uuid primary key default gen_random_uuid(),
  scene_code varchar(64) not null,
  version_no varchar(64) not null,
  prompt_content text not null,
  status varchar(32) not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(scene_code, version_no)
);

create table if not exists almanac_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  encrypted_payload text not null,
  payload_digest varchar(128),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists almanac_recommendations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  plan_id uuid references wedding_plans(id) on delete set null,
  almanac_profile_id uuid references almanac_profiles(id) on delete set null,
  date_range_start date,
  date_range_end date,
  preferences jsonb not null default '{}'::jsonb,
  recommendation_result jsonb not null default '[]'::jsonb,
  selected_date date,
  created_at timestamptz not null default now()
);

create index if not exists idx_almanac_recommendations_user_created
  on almanac_recommendations(user_id, created_at desc);

create table if not exists almanac_rule_configs (
  id uuid primary key default gen_random_uuid(),
  rule_code varchar(64) not null,
  rule_name varchar(128) not null,
  rule_content jsonb not null default '{}'::jsonb,
  status varchar(32) not null default 'active',
  version_no varchar(64) not null default '1',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(rule_code, version_no)
);

create table if not exists review_tasks (
  id uuid primary key default gen_random_uuid(),
  biz_type varchar(64) not null,
  biz_id uuid not null,
  review_status varchar(32) not null default 'pendingReview',
  reviewer_user_id uuid references users(id) on delete set null,
  remark text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists audit_logs (
  id uuid primary key default gen_random_uuid(),
  operator_user_id uuid references users(id) on delete set null,
  biz_type varchar(64) not null,
  biz_id uuid,
  action varchar(64) not null,
  request_payload jsonb,
  created_at timestamptz not null default now()
);
