import http from "node:http";
import { config } from "./config.js";
import { createMemoryStore } from "./memory-store.js";
import { createPostgresStore } from "./postgres-store.js";

const store = createStore();

const server = http.createServer(async (req, res) => {
  try {
    await route(req, res);
  } catch (error) {
    if (error?.statusCode) {
      sendError(res, error.statusCode, error.message);
      return;
    }

    console.error(error);
    sendJSON(res, 500, {
      code: 50000,
      message: "internal server error",
      detail: error instanceof Error ? error.message : String(error)
    });
  }
});

server.listen(config.port, () => {
  console.log(`Xichou backend listening on http://localhost:${config.port} (${config.dataSourceMode})`);
});

async function route(req, res) {
  setCorsHeaders(res);

  if (req.method === "OPTIONS") {
    res.writeHead(204);
    res.end();
    return;
  }

  const url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
  const pathname = trimTrailingSlash(url.pathname);

  if (req.method === "GET" && pathname === "/health") {
    const health = await store.healthcheck();
    sendJSON(res, 200, {
      status: health.ok ? "ok" : "degraded",
      service: "xichou-backend",
      dataSourceMode: config.dataSourceMode,
      time: new Date().toISOString()
    });
    return;
  }

  if (req.method === "GET" && pathname === "/api/v1/mobile/bootstrap") {
    sendJSON(res, 200, await store.getBootstrapData());
    return;
  }

  if (req.method === "POST" && pathname === "/api/v1/plan-drafts") {
    const body = await readJSON(req);
    const prompt = normalizeString(body.prompt, "");
    const sourceLabel = normalizeString(body.source_label ?? body.sourceLabel, "表单输入");
    if (!prompt) {
      sendError(res, 400, "prompt is required");
      return;
    }
    sendJSON(res, 200, await store.previewGeneratedPlan(prompt, sourceLabel));
    return;
  }

  if (req.method === "POST" && pathname === "/api/v1/plans") {
    const body = await readJSON(req);
    const prompt = normalizeString(body.prompt, "");
    const sourceLabel = normalizeString(body.source_label ?? body.sourceLabel, "表单输入");
    if (!prompt) {
      sendError(res, 400, "prompt is required");
      return;
    }
    sendJSON(res, 201, await store.createGeneratedPlan(prompt, sourceLabel));
    return;
  }

  const taskStatusMatch = pathname.match(/^\/api\/v1\/plans\/([^/]+)\/tasks\/([^/]+)\/status$/);
  if (req.method === "PATCH" && taskStatusMatch) {
    const [, planId, taskId] = taskStatusMatch;
    const body = await readJSON(req);
    await store.updateTaskStatus(planId, taskId, normalizeString(body.status, "todo"));
    sendJSON(res, 200, { code: 0, message: "ok" });
    return;
  }

  const purchaseStatusMatch = pathname.match(/^\/api\/v1\/plans\/([^/]+)\/(?:purchases|purchase-items)\/([^/]+)\/status$/);
  if (req.method === "PATCH" && purchaseStatusMatch) {
    const [, planId, purchaseItemId] = purchaseStatusMatch;
    const body = await readJSON(req);
    await store.updatePurchaseStatus(planId, purchaseItemId, normalizeString(body.status, "notStarted"));
    sendJSON(res, 200, { code: 0, message: "ok" });
    return;
  }

  const planPatchMatch = pathname.match(/^\/api\/v1\/plans\/([^/]+)$/);
  if (req.method === "PATCH" && planPatchMatch) {
    const [, planId] = planPatchMatch;
    const body = await readJSON(req);
    const weddingDate = normalizeString(body.wedding_date ?? body.weddingDate, "");
    if (!weddingDate) {
      sendError(res, 400, "wedding_date is required");
      return;
    }
    await store.updateWeddingDate(planId, weddingDate);
    sendJSON(res, 200, { code: 0, message: "ok" });
    return;
  }

  const forkMatch = pathname.match(/^\/api\/v1\/templates\/([^/]+)\/fork$/);
  if (req.method === "POST" && forkMatch) {
    const [, templateId] = forkMatch;
    const body = await readJSON(req);
    const data = await store.forkTemplate(templateId, normalizeForkOptions(body));
    sendJSON(res, 201, {
      code: 0,
      message: "ok",
      data
    });
    return;
  }

  sendError(res, 404, "route not found");
}

function createStore() {
  if (config.dataSourceMode === "postgres") {
    if (!config.databaseUrl) {
      throw new Error("DATA_SOURCE_MODE=postgres but DATABASE_URL is missing.");
    }
    return createPostgresStore({
      connectionString: config.databaseUrl,
      logSql: config.logSql
    });
  }
  return createMemoryStore();
}

function normalizeForkOptions(body) {
  return {
    keep_phases: readBoolean(body.keep_phases ?? body.keepPhases, true),
    keep_tasks: readBoolean(body.keep_tasks ?? body.keepTasks, true),
    keep_budget_categories: readBoolean(body.keep_budget_categories ?? body.keepBudgetCategories, true),
    keep_shopping_list: readBoolean(body.keep_shopping_list ?? body.keepShoppingList, true)
  };
}

function normalizeString(value, fallback) {
  return typeof value === "string" && value.length > 0 ? value : fallback;
}

function readBoolean(value, fallback) {
  return typeof value === "boolean" ? value : fallback;
}

async function readJSON(req) {
  const chunks = [];
  for await (const chunk of req) {
    chunks.push(chunk);
  }
  const raw = Buffer.concat(chunks).toString("utf8");
  if (!raw) {
    return {};
  }
  return JSON.parse(raw);
}

function sendError(res, statusCode, message) {
  sendJSON(res, statusCode, {
    code: statusCode * 100,
    message
  });
}

function sendJSON(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(body)
  });
  res.end(body);
}

function setCorsHeaders(res) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET,POST,PATCH,DELETE,OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type,Authorization");
}

function trimTrailingSlash(pathname) {
  return pathname.length > 1 && pathname.endsWith("/") ? pathname.slice(0, -1) : pathname;
}
