# 喜筹基础设施部署

当前远程 Ubuntu 机器：

```text
Host: 192.168.0.103
User: yi5an
Docker: available
```

## 端口规划

这台机器已有其他项目占用默认端口：

```text
5432  smartmarket_postgres
6379  smartmarket_redis
5433  openclaw-postgres
6380  openclaw-redis
```

喜筹使用独立端口，避免影响现有服务：

```text
PostgreSQL: 15432 -> 5432
Redis:      16379 -> 6379
```

## 远程目录

```text
/home/yi5an/xichou-infra
```

## 服务

```text
xichou-postgres  pgvector/pgvector:pg16
xichou-redis     redis:7-alpine
```

PostgreSQL 使用 `pgvector` 镜像，方便后续做 AI 生成内容、社区内容和模板的向量检索。

## 当前部署状态

已在 `192.168.0.103` 部署：

```text
xichou-postgres  healthy  0.0.0.0:15432->5432
xichou-redis     healthy  0.0.0.0:16379->6379
```

已应用迁移：

```text
backend/db/migrations/001_initial_schema.sql
```

当前数据库已启用扩展：

```text
pgcrypto
vector
```

## 连接方式

后端服务的环境变量建议配置为：

```text
DATABASE_HOST=192.168.0.103
DATABASE_PORT=15432
DATABASE_NAME=xichou
DATABASE_USER=xichou_app
DATABASE_PASSWORD=<remote .env 中的 POSTGRES_PASSWORD>
REDIS_HOST=192.168.0.103
REDIS_PORT=16379
REDIS_PASSWORD=<remote .env 中的 REDIS_PASSWORD>
```

如果使用标准连接串：

```text
DATABASE_URL=postgresql://xichou_app:<password>@192.168.0.103:15432/xichou
REDIS_URL=redis://:<password>@192.168.0.103:16379/0
```

## 运维命令

```bash
ssh yi5an@192.168.0.103
cd ~/xichou-infra
docker compose -f docker-compose.db.yml ps
docker compose -f docker-compose.db.yml logs -f
docker compose -f docker-compose.db.yml down
docker compose -f docker-compose.db.yml up -d
```
