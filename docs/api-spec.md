# 喜筹 Wedding OS 接口清单

## 1. 说明

本文档用于定义 P0 阶段用户端、AI、社区、Fork、择日和后台的核心接口范围。

约定：

- 接口前缀默认使用 `/api/v1`
- 鉴权方式默认使用 Bearer Token
- 返回格式默认使用 JSON
- 文件上传使用对象存储直传或服务端转存
- AI 类接口默认使用异步任务模式

统一返回示例：

```json
{
  "code": 0,
  "message": "ok",
  "data": {}
}
```

统一错误示例：

```json
{
  "code": 40001,
  "message": "invalid params",
  "data": null
}
```

## 2. 认证与用户域

### 2.1 登录注册

#### `POST /api/v1/auth/send-code`

用途：

- 发送手机验证码或邮箱验证码

请求体：

```json
{
  "channel": "phone",
  "target": "13800000000"
}
```

#### `POST /api/v1/auth/login`

用途：

- 验证码登录

请求体：

```json
{
  "channel": "phone",
  "target": "13800000000",
  "code": "123456"
}
```

返回：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "accessToken": "token",
    "refreshToken": "refresh-token",
    "user": {
      "id": 1001,
      "nickname": "林初"
    }
  }
}
```

#### `POST /api/v1/auth/refresh`

用途：

- 刷新 token

### 2.2 用户信息

#### `GET /api/v1/users/me`

用途：

- 获取当前登录用户信息

#### `PATCH /api/v1/users/me`

用途：

- 更新昵称、头像、城市等资料

请求体：

```json
{
  "nickname": "林初",
  "avatarUrl": "https://...",
  "city": "上海"
}
```

### 2.3 婚礼档案

#### `GET /api/v1/wedding-profile`

用途：

- 获取当前用户主档案

#### `POST /api/v1/wedding-profile`

用途：

- 创建或初始化婚礼档案

#### `PATCH /api/v1/wedding-profile/:profileId`

用途：

- 更新婚礼档案

请求体：

```json
{
  "city": "上海",
  "budget": 180000,
  "guestCount": 120,
  "styleTags": ["草坪", "电影感"],
  "weddingDateRange": {
    "startDate": "2026-10-01",
    "endDate": "2026-11-30"
  }
}
```

### 2.4 协作者

#### `POST /api/v1/plans/:planId/collaborators`

用途：

- 邀请协作者

#### `GET /api/v1/plans/:planId/collaborators`

用途：

- 获取计划协作者列表

#### `PATCH /api/v1/plans/:planId/collaborators/:collaboratorId`

用途：

- 更新协作者角色

## 3. 婚礼计划域

### 3.1 计划列表与详情

#### `GET /api/v1/plans`

用途：

- 获取我的计划列表

查询参数：

- `type=mine|forked|shared`
- `status=active|archived`

#### `POST /api/v1/plans`

用途：

- 手动创建婚礼计划

请求体：

```json
{
  "name": "林初&周叙的婚礼计划",
  "city": "上海",
  "budget": 180000,
  "guestCount": 120,
  "styleTags": ["草坪", "电影感"],
  "weddingDate": "2026-11-08"
}
```

#### `GET /api/v1/plans/:planId`

用途：

- 获取计划详情

#### `PATCH /api/v1/plans/:planId`

用途：

- 更新计划基础信息

请求体示例：

```json
{
  "weddingDate": "2026-10-18"
}
```

#### `DELETE /api/v1/plans/:planId`

用途：

- 归档或删除计划

### 3.2 计划总览

#### `GET /api/v1/plans/:planId/dashboard`

用途：

- 获取计划首页需要的聚合数据

返回字段建议：

- 当前阶段
- 完成率
- 本周重点任务
- 预算摘要
- 待采购摘要
- AI 风险提醒

### 3.3 阶段

#### `GET /api/v1/plans/:planId/stages`

#### `POST /api/v1/plans/:planId/stages`

#### `PATCH /api/v1/plans/:planId/stages/:stageId`

#### `DELETE /api/v1/plans/:planId/stages/:stageId`

用途：

- 计划阶段管理

### 3.4 任务

#### `GET /api/v1/plans/:planId/tasks`

查询参数：

- `stageId`
- `status`
- `assigneeId`
- `dueStart`
- `dueEnd`

#### `POST /api/v1/plans/:planId/tasks`

请求体：

```json
{
  "stageId": 2001,
  "title": "对比 3 家酒店",
  "description": "重点看档期、场地费和餐标",
  "status": "todo",
  "priority": "high",
  "dueDate": "2026-05-02",
  "assigneeId": 1001
}
```

#### `PATCH /api/v1/plans/:planId/tasks/:taskId`

#### `DELETE /api/v1/plans/:planId/tasks/:taskId`

#### `PATCH /api/v1/plans/:planId/tasks/:taskId/status`

用途：

- 更新单个任务状态

请求体：

```json
{
  "status": "doing"
}
```

### 3.5 子任务

#### `GET /api/v1/plans/:planId/tasks/:taskId/subtasks`

#### `POST /api/v1/plans/:planId/tasks/:taskId/subtasks`

#### `PATCH /api/v1/plans/:planId/tasks/:taskId/subtasks/:subtaskId`

#### `DELETE /api/v1/plans/:planId/tasks/:taskId/subtasks/:subtaskId`

### 3.6 记录与文件

#### `GET /api/v1/plans/:planId/records`

#### `POST /api/v1/plans/:planId/records`

用途：

- 发布计划内记录、纪要、备婚日记

#### `GET /api/v1/plans/:planId/files`

#### `POST /api/v1/plans/:planId/files`

用途：

- 获取和上传计划相关文件

## 4. 预算与采购域

### 4.1 预算

#### `GET /api/v1/plans/:planId/budget-items`

#### `POST /api/v1/plans/:planId/budget-items`

请求体：

```json
{
  "name": "场地宴会",
  "plannedAmount": 80000,
  "spentAmount": 62000,
  "category": "venue"
}
```

#### `PATCH /api/v1/plans/:planId/budget-items/:budgetItemId`

#### `DELETE /api/v1/plans/:planId/budget-items/:budgetItemId`

### 4.2 采购

#### `GET /api/v1/plans/:planId/purchase-items`

查询参数：

- `status=wishlist|todo|purchased`
- `category`

#### `POST /api/v1/plans/:planId/purchase-items`

#### `PATCH /api/v1/plans/:planId/purchase-items/:purchaseItemId`

#### `DELETE /api/v1/plans/:planId/purchase-items/:purchaseItemId`

#### `PATCH /api/v1/plans/:planId/purchase-items/:purchaseItemId/status`

用途：

- 更新采购状态

请求体：

```json
{
  "status": "purchased"
}
```

### 4.3 平台入口

#### `GET /api/v1/platforms`

用途：

- 获取采购平台配置

#### `GET /api/v1/platform-products/recommendations`

用途：

- 获取按阶段、类别、风格推荐的平台商品或服务入口

## 5. AI 域

## 5.1 AI 任务创建

#### `POST /api/v1/ai/jobs`

用途：

- 创建异步 AI 任务

请求体：

```json
{
  "jobType": "generate_plan",
  "sourceType": "form",
  "payload": {
    "city": "上海",
    "budget": 180000,
    "guestCount": 120,
    "styleTags": ["草坪", "电影感"],
    "weddingDateRange": {
      "startDate": "2026-10-01",
      "endDate": "2026-11-30"
    }
  }
}
```

支持的 `jobType`：

- `generate_plan`
- `optimize_plan`
- `transcribe_audio`
- `parse_file`
- `generate_almanac_recommendation`
- `plan_risk_scan`

#### `GET /api/v1/ai/jobs/:jobId`

用途：

- 轮询 AI 任务状态

返回字段建议：

- `status=pending|running|succeeded|failed`
- `progress`
- `result`
- `errorMessage`

### 5.2 AI 生成计划

#### `POST /api/v1/ai/plans/generate`

用途：

- 同步或轻异步地生成婚礼计划预览

输出：

- 阶段
- 任务
- 预算项
- 采购项
- 风险提示

#### `POST /api/v1/ai/plans/confirm`

用途：

- 将 AI 生成结果确认落为正式计划

请求体：

```json
{
  "jobId": "ai_job_123",
  "planName": "林初&周叙的婚礼计划"
}
```

### 5.3 AI 优化计划

#### `POST /api/v1/ai/plans/:planId/optimize`

用途：

- 对既有计划做增量优化

输入示例：

```json
{
  "reason": "budget_changed",
  "changes": {
    "budget": 150000
  }
}
```

### 5.4 语音与文件

#### `POST /api/v1/ai/uploads/audio`

用途：

- 上传待转写音频

#### `POST /api/v1/ai/uploads/file`

用途：

- 上传待解析文件

#### `POST /api/v1/ai/audio/transcribe`

用途：

- 将音频转写并抽取婚礼需求

#### `POST /api/v1/ai/files/parse`

用途：

- 从文件中抽取婚礼计划结构化信息

### 5.5 AI 助手

#### `POST /api/v1/ai/assistant/chat`

用途：

- 在计划上下文中做问答

请求体：

```json
{
  "planId": 3001,
  "question": "我应该先订酒店还是先试纱？"
}
```

## 6. 择日域

### 6.1 生辰档案

#### `POST /api/v1/almanac/profiles`

用途：

- 创建生辰档案

请求体：

```json
{
  "groomBirth": {
    "calendarType": "solar",
    "birthDate": "1995-08-10",
    "birthTime": "08:30"
  },
  "brideBirth": {
    "calendarType": "lunar",
    "birthDate": "1997-03-08",
    "birthTime": "10:15"
  }
}
```

#### `GET /api/v1/almanac/profiles/:profileId`

用途：

- 获取生辰档案

说明：

- 必须高敏感权限校验

### 6.2 候选日期计算

#### `POST /api/v1/almanac/recommendations`

用途：

- 获取候选婚期推荐

请求体：

```json
{
  "almanacProfileId": 9001,
  "city": "上海",
  "dateRange": {
    "startDate": "2026-10-01",
    "endDate": "2026-12-31"
  },
  "preferences": {
    "preferWeekend": true,
    "preferHoliday": false,
    "considerVenueAvailability": true,
    "considerGuestTravel": true
  }
}
```

#### `GET /api/v1/almanac/recommendations/:recommendationId`

用途：

- 获取择日结果详情

#### `POST /api/v1/almanac/recommendations/:recommendationId/apply`

用途：

- 将推荐日期应用到婚礼计划

## 7. 社区与分享域

### 7.1 社区内容

#### `GET /api/v1/posts`

查询参数：

- `type=template|case|note`
- `city`
- `budgetMin`
- `budgetMax`
- `styleTag`
- `sort=hot|latest|fork`

#### `POST /api/v1/posts`

用途：

- 发布经验内容或笔记

#### `GET /api/v1/posts/:postId`

#### `PATCH /api/v1/posts/:postId`

#### `DELETE /api/v1/posts/:postId`

### 7.2 评论、点赞、收藏

#### `POST /api/v1/posts/:postId/like`

#### `DELETE /api/v1/posts/:postId/like`

#### `POST /api/v1/posts/:postId/favorite`

#### `DELETE /api/v1/posts/:postId/favorite`

#### `GET /api/v1/posts/:postId/comments`

#### `POST /api/v1/posts/:postId/comments`

### 7.3 计划分享为模板

#### `POST /api/v1/plans/:planId/share`

用途：

- 将计划分享为模板或案例

请求体：

```json
{
  "shareType": "template",
  "title": "上海15万草坪婚礼模板",
  "description": "适合 100-140 人的自然风草坪婚礼",
  "visibility": "public",
  "copyOptions": {
    "includeStages": true,
    "includeTasks": true,
    "includeBudgetItems": true,
    "includePurchaseItems": true,
    "includeNotes": false
  }
}
```

#### `GET /api/v1/templates`

用途：

- 获取公开模板列表

#### `GET /api/v1/templates/:templateId`

用途：

- 获取模板详情

### 7.4 Fork

#### `POST /api/v1/templates/:templateId/fork`

用途：

- Fork 模板生成新计划

请求体：

```json
{
  "keepPhases": true,
  "keepTasks": true,
  "keepBudgetCategories": true,
  "keepShoppingList": true
}
```

返回建议：

- 返回新计划 ID
- 或直接返回新计划快照，便于客户端立即切换到新计划

#### `GET /api/v1/forks`

用途：

- 获取我的 Fork 记录

## 8. 首页与推荐域

### 8.1 首页聚合

#### `GET /api/v1/home`

返回内容建议：

- 当前主计划摘要
- AI 快捷入口
- 本周重点事项
- 推荐模板
- 热门经验内容

### 8.2 推荐流

#### `GET /api/v1/recommendations/templates`

#### `GET /api/v1/recommendations/posts`

用途：

- 按用户画像和当前计划推荐模板与帖子

## 9. 管理后台域

### 9.1 后台登录

#### `POST /api/v1/admin/auth/login`

### 9.2 用户管理

#### `GET /api/v1/admin/users`

#### `GET /api/v1/admin/users/:userId`

#### `PATCH /api/v1/admin/users/:userId/status`

### 9.3 模板审核

#### `GET /api/v1/admin/templates`

查询参数：

- `status=pending|approved|rejected`

#### `GET /api/v1/admin/templates/:templateId`

#### `POST /api/v1/admin/templates/:templateId/review`

请求体：

```json
{
  "status": "approved",
  "remark": "内容完整，可公开"
}
```

### 9.4 内容审核

#### `GET /api/v1/admin/posts`

#### `GET /api/v1/admin/posts/:postId`

#### `POST /api/v1/admin/posts/:postId/review`

### 9.5 AI 配置

#### `GET /api/v1/admin/ai/prompts`

#### `POST /api/v1/admin/ai/prompts`

#### `PATCH /api/v1/admin/ai/prompts/:promptId`

#### `GET /api/v1/admin/ai/jobs`

用途：

- 查看 AI 任务执行情况

### 9.6 黄历与择日规则

#### `GET /api/v1/admin/almanac/rules`

#### `POST /api/v1/admin/almanac/rules`

#### `PATCH /api/v1/admin/almanac/rules/:ruleId`

### 9.7 数据报表

#### `GET /api/v1/admin/dashboard`

#### `GET /api/v1/admin/reports/growth`

#### `GET /api/v1/admin/reports/fork-conversion`

#### `GET /api/v1/admin/reports/ai-usage`

## 10. 状态机建议

### 10.1 任务状态

- `todo`
- `in_progress`
- `done`
- `overdue`
- `archived`

### 10.2 模板审核状态

- `draft`
- `pending_review`
- `approved`
- `rejected`
- `offline`

### 10.3 AI 任务状态

- `pending`
- `running`
- `succeeded`
- `failed`
- `canceled`

## 11. 隐私与接口约束

- 生辰信息相关接口必须单独鉴权并记录审计日志
- Fork 接口严禁复制敏感信息字段
- AI 生成结果需要预览确认后再正式入库
- 后台审核接口需保留操作记录
