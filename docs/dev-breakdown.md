# 喜筹 Wedding OS 开发拆解

## 1. 目标

本文档用于把现有 PRD、接口和数据模型继续收敛成研发可执行视角，重点回答 3 个问题：

- 前端到底要做哪些页面和组件
- 后端接口优先级怎么排
- P0 应该按什么顺序交付

## 2. 前端页面清单

## 2.1 用户端页面

### P0-A 必做

#### `01 登录页`

功能：

- 验证码登录
- 协议勾选
- 首次登录进入婚礼档案创建

依赖：

- `/auth/send-code`
- `/auth/login`

#### `02 婚礼档案初始化页`

功能：

- 城市、预算、人数、风格、婚期范围
- 进入 AI 生成计划

依赖：

- `/wedding-profile`
- `/ai/plans/generate`

#### `03 首页 / AI 总控台`

功能：

- 当前主计划摘要
- AI 快捷入口
- 本周重点任务
- 风险提醒
- 推荐模板
- 热门内容

依赖：

- `/home`
- `/plans/:planId/dashboard`
- `/recommendations/templates`
- `/recommendations/posts`

#### `04 我的计划列表页`

功能：

- 我的主计划
- Fork 来的计划
- 新建计划
- 进入计划详情

依赖：

- `/plans`

#### `05 计划详情页`

功能：

- 总览
- 阶段任务 Tab
- 预算采购 Tab
- 记录文件 Tab
- 分享、设为模板、AI 优化

依赖：

- `/plans/:planId`
- `/plans/:planId/dashboard`
- `/plans/:planId/stages`
- `/plans/:planId/tasks`
- `/plans/:planId/budget-items`
- `/plans/:planId/purchase-items`
- `/plans/:planId/records`
- `/plans/:planId/files`

#### `06 AI 生成计划页`

功能：

- 表单生成
- 输出预览
- 确认保存

依赖：

- `/ai/plans/generate`
- `/ai/plans/confirm`

#### `07 语音生成页`

功能：

- 录音
- 上传
- 转写结果预览
- 生成计划

依赖：

- `/ai/uploads/audio`
- `/ai/audio/transcribe`
- `/ai/jobs`

#### `08 文件生成页`

功能：

- 上传文件
- 解析结果预览
- 生成计划

依赖：

- `/ai/uploads/file`
- `/ai/files/parse`
- `/ai/jobs`

#### `09 择日页`

功能：

- 生辰录入
- 黄历与八字结果
- 推荐日期
- 加入计划

依赖：

- `/almanac/profiles`
- `/almanac/recommendations`
- `/almanac/recommendations/:id/apply`

#### `10 社区首页`

功能：

- 模板流
- 内容流
- 条件筛选

依赖：

- `/templates`
- `/posts`

#### `11 模板详情页`

功能：

- 模板介绍
- 结构预览
- Fork

依赖：

- `/templates/:templateId`
- `/templates/:templateId/fork`

#### `12 内容详情页`

功能：

- 帖子内容
- 评论
- 点赞收藏
- 加入计划

依赖：

- `/posts/:postId`
- `/posts/:postId/comments`
- `/posts/:postId/like`
- `/posts/:postId/favorite`

#### `13 发布页`

功能：

- 发笔记
- 计划分享为模板
- 计划分享为案例

依赖：

- `/posts`
- `/plans/:planId/share`

#### `14 我的页`

功能：

- 用户资料
- 收藏
- Fork 记录
- 设置

依赖：

- `/users/me`
- `/forks`

### P0-B 推荐增强

- 协作者管理页
- 通知中心
- 我的文件页
- 搜索结果页

## 2.2 管理后台页面

### P0 必做

#### `A01 后台登录页`

#### `A02 后台首页`

功能：

- 核心指标
- 待审核事项
- AI 异常概览

#### `A03 用户管理页`

#### `A04 模板审核页`

#### `A05 内容审核页`

#### `A06 AI 配置页`

#### `A07 黄历规则页`

#### `A08 数据报表页`

## 3. 前端组件清单

### 核心业务组件

- `PlanSummaryCard`
- `StageTabs`
- `TaskList`
- `TaskEditorDrawer`
- `BudgetCard`
- `PurchaseList`
- `TemplateCard`
- `PostCard`
- `ForkDialog`
- `AIResultPreview`
- `AlmanacRecommendationCard`

### 通用组件

- 上传组件
- 音频录制组件
- 筛选栏
- 评论列表
- 富文本输入框
- 空状态
- 错误状态

## 4. 后端接口优先级

## 4.1 P0-A 第一批

目标：

- 先打通“登录 -> 建计划 -> 看计划 -> 改计划”的主流程

接口：

- `/auth/*`
- `/users/me`
- `/wedding-profile`
- `/plans`
- `/plans/:planId`
- `/plans/:planId/dashboard`
- `/plans/:planId/stages`
- `/plans/:planId/tasks`
- `/plans/:planId/budget-items`
- `/plans/:planId/purchase-items`

## 4.2 P0-B 第二批

目标：

- 打通 AI 生成与优化

接口：

- `/ai/jobs`
- `/ai/plans/generate`
- `/ai/plans/confirm`
- `/ai/plans/:planId/optimize`
- `/ai/uploads/audio`
- `/ai/audio/transcribe`
- `/ai/uploads/file`
- `/ai/files/parse`
- `/ai/assistant/chat`

## 4.3 P0-C 第三批

目标：

- 打通社区、模板和 Fork

接口：

- `/posts`
- `/posts/:postId`
- `/posts/:postId/comments`
- `/posts/:postId/like`
- `/posts/:postId/favorite`
- `/plans/:planId/share`
- `/templates`
- `/templates/:templateId`
- `/templates/:templateId/fork`
- `/forks`

## 4.4 P0-D 第四批

目标：

- 打通择日和后台运营

接口：

- `/almanac/profiles`
- `/almanac/recommendations`
- `/almanac/recommendations/:id/apply`
- `/admin/*`

## 5. 开发顺序建议

## 5.1 第一阶段：核心计划闭环

前端：

- 登录页
- 婚礼档案初始化页
- 首页基础版
- 我的计划列表页
- 计划详情页

后端：

- 认证
- 用户
- 婚礼档案
- 计划 CRUD
- 阶段/任务/预算/采购

验收：

- 用户可完成从 0 到 1 建立一份计划，并进行编辑

## 5.2 第二阶段：AI 闭环

前端：

- AI 生成计划页
- 语音生成页
- 文件生成页
- AI 预览确认弹层

后端：

- AI 任务
- 音频文件上传
- 文件解析
- 结构化输出

验收：

- AI 生成结果可预览并确认落库

## 5.3 第三阶段：社区与 Fork

前端：

- 社区首页
- 模板详情页
- 内容详情页
- 发布页
- Fork 弹窗

后端：

- 帖子
- 模板
- Fork
- 点赞评论收藏

验收：

- 用户可以分享计划，并被其他用户 Fork

## 5.4 第四阶段：择日与后台

前端：

- 择日页
- 后台页面

后端：

- 生辰档案
- 择日计算
- 后台审核
- AI/黄历规则配置

验收：

- 用户可基于生辰和黄历得到候选婚期，并加入计划

## 6. 接口依赖关系

```text
登录 -> 用户档案 -> 婚礼档案 -> 创建计划 -> 计划详情
                               |
                               +-> AI生成计划 -> 预览确认 -> 正式计划

计划详情 -> 分享模板 -> 模板列表 -> 模板详情 -> Fork -> 新计划

婚礼档案/生辰档案 -> 择日推荐 -> 应用到计划
```

## 7. 联调建议

### 第一轮联调

- 登录
- 创建婚礼档案
- 创建计划
- 查看计划详情
- 更新任务与预算

### 第二轮联调

- AI 生成计划
- 语音转写
- 文件解析
- 结果确认入库

### 第三轮联调

- 分享计划
- 社区浏览
- Fork 模板
- 评论点赞收藏

### 第四轮联调

- 生辰录入
- 择日推荐
- 后台审核与配置

## 8. 研发人天粗估

以下为单人理想工作日估算，实际会受团队熟悉度、设计成熟度和 AI 方案选型影响。

### 前端

- 用户端基础页：12-16 人天
- 计划详情与编辑：10-14 人天
- AI 生成相关页：6-8 人天
- 社区与 Fork：8-10 人天
- 择日页：4-6 人天
- 后台：8-10 人天

前端合计：

- `48-64 人天`

### 后端

- 用户与认证：4-6 人天
- 计划中心：10-14 人天
- 社区与 Fork：8-12 人天
- AI 任务与编排：10-15 人天
- 择日服务：6-10 人天
- 后台与审核：6-8 人天

后端合计：

- `44-65 人天`

### QA

- 回归、接口、权限、AI 场景验证：12-16 人天

### 产品与设计

- PRD、交互、高保真、评审：12-18 人天

### 总体参考

如果按较小团队配置：

- 产品 1
- 设计 1
- 前端 2
- 后端 2
- QA 1

P0 到可上线测试版，参考周期可按：

- `8-12 周`

## 9. 开工前最后确认项

- AI 方案选择和成本预算
- 八字/黄历规则来源与口径
- 模板审核策略
- 隐私合规口径
- 用户端优先形态：H5 / App / 小程序
