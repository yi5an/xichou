import { existsSync, readFileSync } from "node:fs";
import path from "node:path";

loadDotenvIfPresent();

export const config = {
  port: Number(process.env.PORT || 3000),
  dataSourceMode: resolveDataSourceMode(),
  databaseUrl: process.env.DATABASE_URL || buildDatabaseUrl(),
  redisUrl: process.env.REDIS_URL || "",
  logSql: process.env.LOG_SQL === "1"
};

function loadDotenvIfPresent() {
  const envPath = path.join(process.cwd(), ".env");
  if (!existsSync(envPath)) {
    return;
  }

  const raw = readFileSync(envPath, "utf8");
  for (const line of raw.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#")) {
      continue;
    }

    const separatorIndex = trimmed.indexOf("=");
    if (separatorIndex <= 0) {
      continue;
    }

    const key = trimmed.slice(0, separatorIndex).trim();
    const value = trimmed.slice(separatorIndex + 1).trim();
    if (!(key in process.env)) {
      process.env[key] = stripWrappingQuotes(value);
    }
  }
}

function stripWrappingQuotes(value) {
  if (value.length >= 2) {
    const first = value[0];
    const last = value[value.length - 1];
    if ((first === "\"" && last === "\"") || (first === "'" && last === "'")) {
      return value.slice(1, -1);
    }
  }
  return value;
}

function resolveDataSourceMode() {
  const explicitMode = process.env.DATA_SOURCE_MODE;
  if (explicitMode === "memory" || explicitMode === "postgres") {
    return explicitMode;
  }
  return process.env.DATABASE_URL || process.env.DATABASE_HOST ? "postgres" : "memory";
}

function buildDatabaseUrl() {
  const host = process.env.DATABASE_HOST;
  const port = process.env.DATABASE_PORT;
  const database = process.env.DATABASE_NAME;
  const user = process.env.DATABASE_USER;
  const password = process.env.DATABASE_PASSWORD;

  if (!host || !port || !database || !user || !password) {
    return "";
  }

  return `postgresql://${encodeURIComponent(user)}:${encodeURIComponent(password)}@${host}:${port}/${database}`;
}
