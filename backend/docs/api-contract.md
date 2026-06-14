# P0 API 契约

本文档定义 iOS App 第一阶段从 mock 切到真实后端需要优先稳定的接口。P0 原则是：先保证核心链路跑通，再补全管理后台、AI 队列、社区互动和搜索。

## 通用约定

- Base URL：`/api/v1`
- 鉴权：P0 本地联调可跳过，正式环境使用 `Authorization: Bearer <token>`
- 时间：日期使用 `yyyy-MM-dd`，时间戳使用 ISO 8601
- 金额：使用数字，单位为人民币元，数据库使用 `numeric(12,2)`
- iOS 当前 `GET /mobile/bootstrap` 直接解 DTO 根对象，不包 `{ code, message, data }`
- 写接口可返回 `{ "code": 0, "message": "ok" }`

## 首屏聚合

### `GET /api/v1/mobile/bootstrap`

用途：返回 iOS 首页、计划、预算、社区、择日页需要的首屏聚合数据。

返回字段：

```text
plan_summary
stages
budget_categories
purchase_items
template_previews
community_posts
almanac_recommendations
```

关键兼容点：

- `PlanTaskDTO.linkedPurchaseItemIDs` 在 Swift `convertFromSnakeCase` 下需要返回 `linked_purchase_item_i_ds`，否则无法解码为大写缩写属性。
- 后续建议 iOS 显式声明 `CodingKeys`，再统一改为标准 `linked_purchase_item_ids`。

## 计划

### `PATCH /api/v1/plans/:planId`

用途：更新计划基础信息。P0 先支持婚期。

请求体：

```json
{
  "wedding_date": "2026-10-18"
}
```

兼容 iOS 当前编码后字段：

```json
{
  "wedding_date": "2026-10-18"
}
```

## 任务

### `PATCH /api/v1/plans/:planId/tasks/:taskId/status`

用途：更新任务状态。

请求体：

```json
{
  "status": "doing"
}
```

状态枚举：

```text
todo
doing
done
blocked
```

## 采购

### `PATCH /api/v1/plans/:planId/purchases/:purchaseItemId/status`

用途：兼容 iOS 当前代码里的路径。

### `PATCH /api/v1/plans/:planId/purchase-items/:purchaseItemId/status`

用途：建议长期统一使用的路径。

请求体：

```json
{
  "status": "purchased"
}
```

状态枚举：

```text
notStarted
researching
readyToBuy
purchased
delivered
```

## 模板 Fork

### `POST /api/v1/templates/:templateId/fork`

用途：将公开模板 Fork 为当前用户自己的计划。

iOS 当前请求体会按 `convertToSnakeCase` 编码：

```json
{
  "keep_phases": true,
  "keep_tasks": true,
  "keep_budget_categories": true,
  "keep_shopping_list": true
}
```

返回建议：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "plan_id": "uuid",
    "source_template_id": "uuid"
  }
}
```

## P1 接口补齐

认证与用户：

```text
POST /api/v1/auth/send-code
POST /api/v1/auth/login
POST /api/v1/auth/refresh
GET  /api/v1/users/me
PATCH /api/v1/users/me
```

计划 CRUD：

```text
GET    /api/v1/plans
POST   /api/v1/plans
GET    /api/v1/plans/:planId
DELETE /api/v1/plans/:planId
```

AI：

```text
POST /api/v1/ai/jobs
GET  /api/v1/ai/jobs/:jobId
POST /api/v1/ai/jobs/:jobId/confirm
```

社区：

```text
GET    /api/v1/posts
POST   /api/v1/posts
GET    /api/v1/posts/:postId
POST   /api/v1/posts/:postId/like
DELETE /api/v1/posts/:postId/like
POST   /api/v1/posts/:postId/comments
```

择日：

```text
POST /api/v1/almanac/profiles
POST /api/v1/almanac/recommendations
POST /api/v1/almanac/recommendations/:recommendationId/apply
```
