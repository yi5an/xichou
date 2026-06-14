# 喜筹 Wedding OS 数据模型

## 1. 设计目标

P0 数据模型需要满足以下目标：

- 支撑婚礼筹备计划为核心对象
- 支撑阶段、任务、预算、采购和记录的完整闭环
- 支撑计划分享、模板化和 Fork
- 支撑社区内容和计划的联动
- 支撑 AI 生成、优化和异步任务记录
- 支撑黄历与生辰八字择日
- 明确高敏感数据的隔离边界

## 2. 核心实体总览

```text
User
 ├─ UserProfile
 ├─ WeddingProfile
 ├─ WeddingPlan
 │   ├─ PlanStage
 │   ├─ PlanTask
 │   ├─ PlanSubtask
 │   ├─ BudgetItem
 │   ├─ PurchaseItem
 │   ├─ PlanRecord
 │   ├─ PlanFile
 │   └─ PlanCollaborator
 ├─ SharedTemplate
 ├─ ForkRelation
 ├─ CommunityPost
 ├─ PostComment
 ├─ PostLike
 ├─ PostFavorite
 ├─ AIJob
 ├─ AlmanacProfile
 └─ AlmanacRecommendation
```

## 3. 表设计

## 3.1 用户域

### `users`

用途：

- 账户主表

关键字段：

- `id`
- `user_no`
- `phone`
- `email`
- `status`
- `created_at`
- `updated_at`

说明：

- `phone` 和 `email` 至少保留一个

### `user_profiles`

用途：

- 用户资料表

关键字段：

- `id`
- `user_id`
- `nickname`
- `avatar_url`
- `city`
- `bio`

### `wedding_profiles`

用途：

- 用户婚礼主档案

关键字段：

- `id`
- `user_id`
- `partner_name`
- `city`
- `budget`
- `guest_count`
- `style_tags_json`
- `wedding_date_start`
- `wedding_date_end`
- `default_plan_id`

## 3.2 计划域

### `wedding_plans`

用途：

- 婚礼计划主表

关键字段：

- `id`
- `owner_user_id`
- `profile_id`
- `name`
- `city`
- `budget`
- `guest_count`
- `style_tags_json`
- `wedding_date`
- `status`
- `source_type`
- `source_template_id`
- `is_primary`
- `created_at`
- `updated_at`

字段说明：

- `source_type`：`manual | ai_form | ai_voice | ai_file | fork`
- `source_template_id`：当计划来自 Fork 时记录模板来源

### `plan_stages`

用途：

- 计划阶段表

关键字段：

- `id`
- `plan_id`
- `title`
- `description`
- `sort_order`
- `status`
- `start_date`
- `end_date`

### `plan_tasks`

用途：

- 任务表

关键字段：

- `id`
- `plan_id`
- `stage_id`
- `title`
- `description`
- `priority`
- `status`
- `assignee_user_id`
- `due_date`
- `source_type`
- `ai_generated`
- `sort_order`

字段说明：

- `source_type`：`system | manual | ai | fork`

### `plan_subtasks`

用途：

- 子任务表

关键字段：

- `id`
- `task_id`
- `title`
- `status`
- `sort_order`

### `plan_collaborators`

用途：

- 计划协作者表

关键字段：

- `id`
- `plan_id`
- `user_id`
- `role`
- `status`

角色建议：

- `owner`
- `partner`
- `family`
- `assistant`
- `viewer`

## 3.3 预算与采购域

### `budget_items`

用途：

- 预算项表

关键字段：

- `id`
- `plan_id`
- `name`
- `category_code`
- `planned_amount`
- `spent_amount`
- `currency`
- `sort_order`

### `purchase_items`

用途：

- 采购项表

关键字段：

- `id`
- `plan_id`
- `task_id`
- `name`
- `category_code`
- `status`
- `planned_amount`
- `actual_amount`
- `platform_code`
- `external_url`
- `note`

状态建议：

- `wishlist`
- `todo`
- `purchased`
- `canceled`

## 3.4 记录与文件域

### `plan_records`

用途：

- 计划内记录、备婚日记、会议纪要

关键字段：

- `id`
- `plan_id`
- `author_user_id`
- `record_type`
- `title`
- `content`
- `visibility`

类型建议：

- `note`
- `diary`
- `meeting`
- `decision`

### `plan_files`

用途：

- 计划附件表

关键字段：

- `id`
- `plan_id`
- `uploader_user_id`
- `file_name`
- `file_type`
- `storage_key`
- `file_size`

## 3.5 社区与分享域

### `shared_templates`

用途：

- 计划公开模板主表

关键字段：

- `id`
- `source_plan_id`
- `owner_user_id`
- `title`
- `description`
- `share_type`
- `visibility`
- `review_status`
- `fork_count`
- `favorite_count`
- `template_snapshot_json`
- `created_at`

字段说明：

- `share_type`：`template | case`
- `template_snapshot_json`：模板快照，避免后续原计划变更影响公开模板

### `fork_relations`

用途：

- Fork 来源关系表

关键字段：

- `id`
- `source_template_id`
- `source_plan_id`
- `target_plan_id`
- `operator_user_id`
- `created_at`

### `community_posts`

用途：

- 社区经验内容主表

关键字段：

- `id`
- `author_user_id`
- `related_plan_id`
- `related_template_id`
- `post_type`
- `title`
- `summary`
- `content`
- `cover_url`
- `visibility`
- `review_status`
- `like_count`
- `favorite_count`
- `comment_count`

类型建议：

- `note`
- `guide`
- `review`
- `story`

### `post_comments`

关键字段：

- `id`
- `post_id`
- `user_id`
- `content`
- `status`

### `post_likes`

关键字段：

- `id`
- `post_id`
- `user_id`

唯一约束建议：

- `uniq_post_user_like(post_id, user_id)`

### `post_favorites`

关键字段：

- `id`
- `post_id`
- `user_id`

## 3.6 AI 域

### `ai_jobs`

用途：

- AI 异步任务记录

关键字段：

- `id`
- `user_id`
- `plan_id`
- `job_type`
- `source_type`
- `input_payload_json`
- `output_payload_json`
- `status`
- `error_message`
- `started_at`
- `finished_at`

任务类型建议：

- `generate_plan`
- `optimize_plan`
- `transcribe_audio`
- `parse_file`
- `risk_scan`
- `generate_almanac_recommendation`

### `ai_prompt_versions`

用途：

- 后台管理提示词版本

关键字段：

- `id`
- `scene_code`
- `version_no`
- `prompt_content`
- `status`

## 3.7 择日域

### `almanac_profiles`

用途：

- 生辰信息档案

关键字段：

- `id`
- `user_id`
- `groom_birth_calendar_type`
- `groom_birth_date`
- `groom_birth_time`
- `bride_birth_calendar_type`
- `bride_birth_date`
- `bride_birth_time`
- `encrypted_payload`
- `created_at`

说明：

- 敏感原始信息建议加密存储

### `almanac_recommendations`

用途：

- 择日结果表

关键字段：

- `id`
- `user_id`
- `plan_id`
- `almanac_profile_id`
- `date_range_start`
- `date_range_end`
- `preferences_json`
- `recommendation_result_json`
- `selected_date`
- `created_at`

### `almanac_rule_configs`

用途：

- 黄历与择日规则配置

关键字段：

- `id`
- `rule_code`
- `rule_name`
- `rule_content_json`
- `status`
- `version_no`

## 3.8 后台与审计域

### `review_tasks`

用途：

- 模板和内容审核记录

关键字段：

- `id`
- `biz_type`
- `biz_id`
- `review_status`
- `reviewer_user_id`
- `remark`
- `created_at`
- `updated_at`

### `audit_logs`

用途：

- 关键敏感操作审计

关键字段：

- `id`
- `operator_user_id`
- `biz_type`
- `biz_id`
- `action`
- `request_payload_json`
- `created_at`

## 4. 关键关系说明

### 4.1 计划与模板关系

```text
WeddingPlan 1 ----- n SharedTemplate
SharedTemplate 1 ----- n ForkRelation
ForkRelation n ----- 1 WeddingPlan(target)
```

说明：

- 一个计划可以多次分享
- 一个模板可以被多次 Fork
- Fork 生成的新计划与原模板独立

### 4.2 计划与社区关系

```text
WeddingPlan 1 ----- n CommunityPost
SharedTemplate 1 ----- n CommunityPost
```

说明：

- 一篇社区内容可挂在计划或模板下
- 便于“内容反哺计划”

### 4.3 计划与 AI 关系

```text
WeddingPlan 1 ----- n AIJob
User        1 ----- n AIJob
```

说明：

- AI 结果必须保留中间过程，便于追查生成质量

## 5. 隐私分级建议

### P1 级高敏感

- 生辰八字原始信息
- 联系方式
- 宾客名单
- 实际支出明细

处理要求：

- 加密存储
- 独立权限控制
- 审计日志
- 不参与模板 Fork

### P2 级中敏感

- 婚礼计划内容
- 文件附件
- 协作者信息

处理要求：

- 按计划权限控制
- 支持私密/共享控制

### P3 级普通内容

- 公开模板
- 社区公开帖子
- 公开标签和基础摘要

## 6. 索引建议

### 查询高频索引

- `wedding_plans(owner_user_id, status)`
- `plan_tasks(plan_id, stage_id, status, due_date)`
- `purchase_items(plan_id, status, category_code)`
- `shared_templates(review_status, visibility, fork_count)`
- `community_posts(review_status, visibility, created_at)`
- `ai_jobs(user_id, job_type, status, created_at)`
- `almanac_recommendations(user_id, created_at)`

## 7. 数据边界规则

### Fork 禁止复制字段

- `almanac_profiles.*`
- `budget_items.spent_amount`
- `purchase_items.actual_amount`
- `plan_collaborators`
- `plan_files`
- 私密 `plan_records`

### AI 确认入库规则

- AI 输出先写入 `ai_jobs.output_payload_json`
- 用户确认后再写入正式业务表
- 未确认结果可过期清理

## 8. 推荐的实体枚举

### 计划状态

- `active`
- `archived`
- `deleted`

### 分享可见性

- `private`
- `public`

### 审核状态

- `draft`
- `pending_review`
- `approved`
- `rejected`
- `offline`

## 9. 后续可扩展表

- `vendors`
- `vendor_quotes`
- `guest_lists`
- `guest_tables`
- `orders`
- `plan_version_histories`

这些表不建议进入 P0 主体数据库实现，但模型上要预留扩展空间。
