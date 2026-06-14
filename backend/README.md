# 喜筹后端服务

这是喜筹 iOS App 的后端起步目录。当前已经支持两种运行模式：

- `memory`：内存 mock 数据，适合纯前端联调。
- `postgres`：连接远程 PostgreSQL，适合真实接口联调。

## 本地启动

```bash
cd backend
npm run dev
```

默认监听：

```text
http://127.0.0.1:3000
```

健康检查：

```bash
curl http://127.0.0.1:3000/health
```

首屏接口：

```bash
curl http://127.0.0.1:3000/api/v1/mobile/bootstrap
```

## 本地配置

复制一份环境变量模板：

```bash
cp .env.example .env
```

如果你要连接已经部署好的远程数据库，请把 `.env` 配成：

```text
PORT=3000
DATA_SOURCE_MODE=postgres
DATABASE_URL=postgresql://xichou_app:<password>@192.168.0.103:15432/xichou
REDIS_URL=redis://:<password>@192.168.0.103:16379/0
```

如果只是走本地 mock：

```text
PORT=3000
DATA_SOURCE_MODE=memory
```

## 初始化演示数据

连接 PostgreSQL 后，可用下面命令把演示数据写入数据库：

```bash
npm run seed
```

## iOS 联调

在 Xcode Scheme 环境变量里设置：

```text
XICHOU_USE_LIVE_API=1
XICHOU_API_BASE_URL=http://127.0.0.1:3000
```

如果模拟器无法访问 `localhost`，可以换成 Mac 局域网 IP，例如：

```text
XICHOU_API_BASE_URL=http://192.168.x.x:3000
```

## 当前已实现接口

```text
GET   /health
GET   /api/v1/mobile/bootstrap
PATCH /api/v1/plans/:planId/tasks/:taskId/status
PATCH /api/v1/plans/:planId/purchases/:purchaseItemId/status
PATCH /api/v1/plans/:planId/purchase-items/:purchaseItemId/status
PATCH /api/v1/plans/:planId
POST  /api/v1/templates/:templateId/fork
```

## 目录说明

```text
backend/
  src/server.js                 API 入口
  src/postgres-store.js         PostgreSQL 数据实现
  src/memory-store.js           内存 mock 数据实现
  src/seed.js                   演示数据写库脚本
  db/migrations/001_initial_schema.sql
  docs/api-contract.md          P0 API 契约
  docs/database-schema.md       数据库落地设计
  docs/implementation-plan.md   后端开发计划
```

## 后续演进

当前服务已经可以直连 PostgreSQL，后续建议按以下顺序演进：

1. 接入用户认证和计划权限。
2. 补齐计划 CRUD、预算 CRUD、社区 CRUD。
3. 接入 AI Job 和黄历择日。
4. 增加管理后台 API 和审核流。
5. 按需升级到 NestJS/Fastify 分层架构。

## 远程数据库

当前已经在 Ubuntu 机器 `192.168.0.103` 上为喜筹部署了独立数据库环境：

```text
PostgreSQL: 192.168.0.103:15432
Database:   xichou
User:       xichou_app
Redis:      192.168.0.103:16379
```

真实密码保存在远程机器：

```text
/home/yi5an/xichou-infra/.env
```

不要把远程 `.env` 提交进仓库。本地后端接库时，使用：

```text
DATABASE_URL=postgresql://xichou_app:<password>@192.168.0.103:15432/xichou
REDIS_URL=redis://:<password>@192.168.0.103:16379/0
```

重新应用数据库迁移：

```bash
scp backend/db/migrations/001_initial_schema.sql yi5an@192.168.0.103:~/xichou-infra/migrations/
ssh yi5an@192.168.0.103 'cd ~/xichou-infra && docker exec -i xichou-postgres sh -lc '\''psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'\'' < migrations/001_initial_schema.sql'
```
