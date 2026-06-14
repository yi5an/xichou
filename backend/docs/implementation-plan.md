# 后端实施计划

目标：把喜筹从 iOS mock 原型推进到可真实联调、可持续扩展的后端系统。

## 阶段 0：本地联调服务

状态：已开始。

交付：

```text
backend/src/server.js
GET /api/v1/mobile/bootstrap
PATCH 任务状态
PATCH 采购状态
PATCH 婚期
POST 模板 Fork
```

价值：

- iOS 可以切 `XICHOU_USE_LIVE_API=1` 测真实 HTTP。
- 提前暴露 DTO 命名、日期、枚举、路径不一致问题。
- 为正式后端提供 seed 数据和接口样例。

## 阶段 1：正式后端基础

建议技术选型：

```text
Runtime: Node.js 20+
Framework: NestJS 或 Fastify
Database: PostgreSQL 15+
ORM: Prisma
Queue: Redis + BullMQ
Storage: S3 / OSS / COS
Auth: JWT access token + refresh token
```

交付：

```text
项目脚手架
配置系统
数据库迁移
统一错误处理
请求日志
健康检查
种子数据
Docker Compose
```

## 阶段 2：iOS 核心闭环

交付：

```text
认证登录
用户资料
婚礼档案
计划 CRUD
阶段/任务/子任务 CRUD
预算/采购 CRUD
Mobile Bootstrap 聚合
```

验收：

- 新用户能创建空计划。
- 老用户能看到真实计划。
- 任务状态、采购状态、婚期修改可持久化。
- iOS 重启后数据仍保留。

## 阶段 3：社区与 Fork

交付：

```text
Feed 列表
帖子详情
点赞/评论/收藏
计划分享为模板
模板审核
模板 Fork
Fork 关系追踪
```

验收：

- 用户可以把自己的婚礼计划分享为模板。
- 审核通过后模板进入社区。
- 其他用户可以 Fork 为自己的计划。
- Fork 不复制敏感信息。

## 阶段 4：AI 任务系统

交付：

```text
AI Job 创建
AI Job 轮询
表单生成计划
语音转写生成计划
文件解析生成计划
计划优化
任务深拆
风险扫描
AI 结果确认入库
```

设计原则：

- AI 输出先作为草案，不直接写正式计划。
- 每个 AI Job 记录输入、输出、模型、Prompt 版本、错误信息。
- 失败可重试，结果可追踪。

## 阶段 5：黄历与八字择日

交付：

```text
生辰档案加密存储
黄历规则配置
候选婚期计算
现实约束筛选
结果解释
应用到计划
后台规则管理
敏感访问审计
```

验收：

- 用户可录入双方生辰。
- 系统输出多个候选日期和解释。
- 用户可将日期应用到当前计划。
- 生辰信息不会被 Fork 或公开分享。

## 阶段 6：管理后台

交付：

```text
管理员登录
用户管理
帖子审核
模板审核
AI Prompt 版本管理
AI Job 监控
黄历规则管理
采购平台配置
数据看板
```

## 最近三步

1. 用当前 `backend/src/server.js` 启动本地 API。
2. 将 iOS Scheme 切到 `XICHOU_USE_LIVE_API=1` 和 `XICHOU_API_BASE_URL=http://localhost:3000`。
3. 若 iOS 能正常加载首屏，再进入正式后端脚手架和 PostgreSQL 迁移。
