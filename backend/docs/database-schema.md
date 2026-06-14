# 数据库落地设计

P0 使用 PostgreSQL。当前仓库已有 `docs/schema-sql-draft.sql`，正式实现时建议在此基础上做一次字段命名对齐，避免 iOS 枚举和数据库枚举长期分叉。

## 核心表

用户域：

```text
users
user_profiles
wedding_profiles
```

计划域：

```text
wedding_plans
plan_stages
plan_tasks
plan_subtasks
plan_collaborators
```

预算采购：

```text
budget_categories
purchase_items
purchase_platforms
```

社区与分享：

```text
community_posts
post_comments
post_likes
post_favorites
shared_templates
fork_relations
```

AI 与择日：

```text
ai_jobs
ai_prompt_versions
almanac_profiles
almanac_recommendations
almanac_rule_configs
```

后台与审计：

```text
admin_users
review_tasks
audit_logs
```

## 命名对齐建议

当前 iOS 枚举：

```text
TaskStatus: todo | doing | done | blocked
PlanStageStatus: notStarted | inProgress | blocked | completed
PurchaseItemStatus: notStarted | researching | readyToBuy | purchased | delivered
TemplateVisibility: privateTemplate | publicTemplate
CommunityPostType: note | planTemplate | review | checklist | question
AlmanacRecommendationLevel: excellent | good | fair
```

数据库应直接保存这些枚举值，或者在 API 层做显式映射。P0 推荐直接保存 iOS 枚举值，减少联调成本。

## 关键表字段

### `wedding_plans`

```text
id uuid primary key
owner_user_id uuid not null
profile_id uuid
title varchar(128) not null
city varchar(64)
guest_count int not null default 0
budget_total numeric(12,2) not null default 0
theme varchar(128)
wedding_date date
source_type varchar(32) not null default 'manual'
source_template_id uuid
status varchar(32) not null default 'active'
created_at timestamptz not null default now()
updated_at timestamptz not null default now()
```

### `plan_tasks`

```text
id uuid primary key
plan_id uuid not null
stage_id uuid not null
title varchar(256) not null
detail text
due_date date
status varchar(32) not null
priority varchar(32) not null
assignee_user_id uuid
assignee_label varchar(64)
checklist_json jsonb not null default '[]'
notes text
linked_purchase_item_ids uuid[] not null default '{}'
source_type varchar(32) not null default 'manual'
created_at timestamptz not null default now()
updated_at timestamptz not null default now()
```

### `shared_templates`

```text
id uuid primary key
source_plan_id uuid not null
owner_user_id uuid not null
title varchar(256) not null
subtitle text
city varchar(64)
budget_range varchar(64)
guest_count_range varchar(64)
style_tags_json jsonb not null default '[]'
visibility varchar(32) not null default 'publicTemplate'
review_status varchar(32) not null default 'pendingReview'
fork_count int not null default 0
template_snapshot_json jsonb not null
created_at timestamptz not null default now()
updated_at timestamptz not null default now()
```

`template_snapshot_json` 必须保存可复制内容快照。Fork 时从快照复制，而不是读取原计划当前状态。

### `almanac_profiles`

```text
id uuid primary key
user_id uuid not null
encrypted_payload text not null
payload_digest varchar(128)
created_at timestamptz not null default now()
updated_at timestamptz not null default now()
```

生辰八字属于高敏感信息，不建议拆成明文字段长期保存。查询、查看、导出都要写 `audit_logs`。

## 索引

```text
wedding_plans(owner_user_id, status, updated_at desc)
plan_stages(plan_id, sort_order)
plan_tasks(plan_id, stage_id, status, due_date)
purchase_items(plan_id, status, category_name)
community_posts(review_status, visibility, created_at desc)
shared_templates(review_status, visibility, fork_count desc)
fork_relations(operator_user_id, created_at desc)
ai_jobs(user_id, status, created_at desc)
almanac_recommendations(user_id, created_at desc)
```

## 隐私边界

Fork 不复制：

```text
生辰八字原始信息
联系方式
宾客名单
合同文件
实际支付凭证
私密记录
协作者信息
```

可复制：

```text
阶段
任务
子任务
预算分类
采购清单
公开说明
风格标签
```
