import { randomUUID } from "node:crypto";
import pg from "pg";
import { createEmptyBootstrapData } from "./demo-data.js";
import { generatePlanDraft } from "./plan-generator.js";

const { Pool, types } = pg;
const PG_DATE_OID = 1082;

types.setTypeParser(PG_DATE_OID, (value) => value);

export function createPostgresStore({ connectionString, logSql = false }) {
  const pool = new Pool({
    connectionString,
    ssl: false
  });

  pool.on("error", (error) => {
    console.error("Postgres pool error:", error);
  });

  return {
    async healthcheck() {
      await query(pool, "select 1", [], logSql);
      return { ok: true, mode: "postgres" };
    },

    async getBootstrapData() {
      const plan = await selectPrimaryPlan(pool, logSql);
      const [templates, posts, recommendations] = await Promise.all([
        listTemplatePreviews(pool, logSql),
        listCommunityPosts(pool, logSql),
        listAlmanacRecommendations(pool, plan?.id, logSql)
      ]);

      if (!plan) {
        return {
          ...createEmptyBootstrapData(),
          template_previews: templates,
          community_posts: posts,
          almanac_recommendations: recommendations
        };
      }

      const [stageRows, taskRows, budgetRows, purchaseRows] = await Promise.all([
        listStages(pool, plan.id, logSql),
        listTasks(pool, plan.id, logSql),
        listBudgetCategories(pool, plan.id, logSql),
        listPurchaseItems(pool, plan.id, logSql)
      ]);

      const tasksByStage = new Map();
      for (const task of taskRows) {
        const list = tasksByStage.get(task.stage_id) ?? [];
        list.push(mapTask(task));
        tasksByStage.set(task.stage_id, list);
      }

      const stages = stageRows.map((stage) => ({
        id: stage.id,
        title: stage.title,
        order: stage.sort_order,
        status: stage.status,
        start_date: formatDate(stage.start_date),
        due_date: formatDate(stage.due_date),
        summary: stage.summary,
        tasks: tasksByStage.get(stage.id) ?? []
      }));

      const budgetCategories = budgetRows.map((row) => ({
        id: row.id,
        name: row.name,
        planned_amount: decimal(row.planned_amount),
        spent_amount: decimal(row.spent_amount),
        currency_code: row.currency_code,
        accent_token: row.accent_token,
        notes: row.notes
      }));

      const purchaseItems = purchaseRows.map((row) => ({
        id: row.id,
        title: row.title,
        category_name: row.category_name,
        status: row.status,
        quantity: row.quantity,
        unit_price: decimal(row.unit_price),
        platform_name: row.platform_name,
        source_url: row.source_url,
        notes: row.notes,
        linked_budget_category_id: row.linked_budget_category_id
      }));

      const allTasks = stages.flatMap((stage) => stage.tasks);

      return {
        plan_summary: {
          id: plan.id,
          title: plan.title,
          wedding_date: formatDate(plan.wedding_date),
          city: plan.city,
          guest_count: plan.guest_count,
          budget_total: budgetCategories.reduce((sum, item) => sum + item.planned_amount, 0),
          budget_spent: budgetCategories.reduce((sum, item) => sum + item.spent_amount, 0),
          theme: plan.theme,
          cover_image_name: null,
          stage_count: stages.length,
          completed_task_count: allTasks.filter((task) => task.status === "done").length,
          total_task_count: allTasks.length
        },
        stages,
        budget_categories: budgetCategories,
        purchase_items: purchaseItems,
        template_previews: templates,
        community_posts: posts,
        almanac_recommendations: recommendations
      };
    },

    async updateTaskStatus(planId, taskId, status) {
      const result = await query(
        pool,
        `update plan_tasks
         set status = $3, updated_at = now()
         where plan_id = $1 and id = $2`,
        [planId, taskId, status],
        logSql
      );
      if (result.rowCount === 0) {
        throw notFound("task not found");
      }
    },

    async updatePurchaseStatus(planId, purchaseItemId, status) {
      const result = await query(
        pool,
        `update purchase_items
         set status = $3, updated_at = now()
         where plan_id = $1 and id = $2`,
        [planId, purchaseItemId, status],
        logSql
      );
      if (result.rowCount === 0) {
        throw notFound("purchase item not found");
      }
    },

    async updateWeddingDate(planId, weddingDate) {
      const result = await query(
        pool,
        `update wedding_plans
         set wedding_date = $2, updated_at = now()
         where id = $1`,
        [planId, weddingDate],
        logSql
      );
      if (result.rowCount === 0) {
        throw notFound("plan not found");
      }
    },

    async previewGeneratedPlan(prompt, sourceLabel) {
      return generatePlanDraft({ prompt, sourceLabel });
    },

    async createGeneratedPlan(prompt, sourceLabel) {
      const draft = generatePlanDraft({ prompt, sourceLabel });
      const client = await pool.connect();
      try {
        await client.query("begin");

        const ownerUserId = await resolveDefaultOwnerUserId(client);
        const newPlanId = randomUUID();

        await client.query(
          `update wedding_plans
           set is_primary = false, updated_at = now()
           where owner_user_id = $1`,
          [ownerUserId]
        );

        await client.query(
          `insert into wedding_plans (
             id, owner_user_id, title, city, guest_count, budget_total, theme,
             wedding_date, source_type, status, is_primary
           ) values ($1, $2, $3, $4, $5, $6, $7, null, 'generated', 'active', true)`,
          [
            newPlanId,
            ownerUserId,
            draft.title,
            draft.city,
            draft.guest_count,
            draft.budget_total,
            draft.theme
          ]
        );

        const budgetCategoryIdByName = new Map();
        for (const [index, budget] of draft.budget_categories.entries()) {
          const budgetId = randomUUID();
          budgetCategoryIdByName.set(budget.name, budgetId);
          await client.query(
            `insert into budget_categories (
               id, plan_id, name, planned_amount, spent_amount, currency_code, accent_token, notes, sort_order
             ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
            [
              budgetId,
              newPlanId,
              budget.name,
              budget.planned_amount,
              budget.spent_amount,
              budget.currency_code,
              budget.accent_token,
              budget.notes ?? null,
              index
            ]
          );
        }

        for (const [stageIndex, stage] of draft.stage_blueprints.entries()) {
          const stageId = randomUUID();
          await client.query(
            `insert into plan_stages (
               id, plan_id, title, sort_order, status, summary
             ) values ($1, $2, $3, $4, $5, $6)`,
            [stageId, newPlanId, stage.title, stageIndex + 1, stage.status ?? "notStarted", stage.summary ?? null]
          );

          for (const [taskIndex, task] of stage.tasks.entries()) {
            await client.query(
              `insert into plan_tasks (
                 id, plan_id, stage_id, title, detail, status, priority, checklist, notes,
                 source_type, ai_generated, sort_order
               ) values ($1, $2, $3, $4, $5, 'todo', $6, $7::jsonb, $8, 'generated', true, $9)`,
              [
                randomUUID(),
                newPlanId,
                stageId,
                task.title,
                task.detail ?? "",
                task.priority ?? "normal",
                JSON.stringify(task.checklist ?? []),
                sourceLabel,
                taskIndex
              ]
            );
          }
        }

        for (const item of draft.purchase_blueprints) {
          await client.query(
            `insert into purchase_items (
               id, plan_id, linked_budget_category_id, title, category_name, status, quantity,
               unit_price, platform_name, notes
             ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
            [
              randomUUID(),
              newPlanId,
              budgetCategoryIdByName.get(item.linked_budget_category_name) ?? null,
              item.title,
              item.category_name ?? null,
              item.status ?? "notStarted",
              item.quantity ?? 1,
              item.unit_price ?? 0,
              item.platform_name ?? null,
              item.notes ?? null
            ]
          );
        }

        await client.query("commit");
        return await buildBootstrapDataForPlan(pool, newPlanId, logSql);
      } catch (error) {
        await client.query("rollback");
        throw error;
      } finally {
        client.release();
      }
    },

    async forkTemplate(templateId, options) {
      const client = await pool.connect();
      try {
        await client.query("begin");

        const templateResult = await client.query(
          `select id, owner_user_id, title, city, template_snapshot
           from shared_templates
           where id = $1`,
          [templateId]
        );

        const template = templateResult.rows[0];
        if (!template) {
          throw notFound("template not found");
        }

        const snapshot = template.template_snapshot || {};
        const planTitle = snapshot.plan_summary?.title
          ? `${snapshot.plan_summary.title} · 我的版本`
          : `${template.title} · 我的版本`;
        const newPlanId = randomUUID();

        await client.query(
          `update wedding_plans
           set is_primary = false, updated_at = now()
           where owner_user_id = $1`,
          [template.owner_user_id]
        );

        await client.query(
          `insert into wedding_plans (
             id, owner_user_id, title, city, guest_count, budget_total, theme,
             wedding_date, source_type, source_template_id, status, is_primary
           ) values ($1, $2, $3, $4, $5, $6, $7, $8, 'fork', $9, 'active', true)`,
          [
            newPlanId,
            template.owner_user_id,
            planTitle,
            snapshot.plan_summary?.city ?? template.city,
            snapshot.plan_summary?.guest_count ?? 0,
            snapshot.plan_summary?.budget_total ?? 0,
            snapshot.plan_summary?.theme ?? null,
            snapshot.plan_summary?.wedding_date ?? null,
            templateId
          ]
        );

        const stageIdMap = new Map();

        if (options.keep_phases && Array.isArray(snapshot.stages)) {
          for (const stage of snapshot.stages) {
            const newStageId = randomUUID();
            stageIdMap.set(stage.id, newStageId);
            await client.query(
              `insert into plan_stages (
                 id, plan_id, title, sort_order, status, start_date, due_date, summary
               ) values ($1, $2, $3, $4, $5, $6, $7, $8)`,
              [
                newStageId,
                newPlanId,
                stage.title,
                stage.order ?? 0,
                stage.status ?? "notStarted",
                stage.start_date ?? null,
                stage.due_date ?? null,
                stage.summary ?? null
              ]
            );
          }
        }

        if (options.keep_tasks && Array.isArray(snapshot.stages)) {
          for (const stage of snapshot.stages) {
            const targetStageId = stageIdMap.get(stage.id) ?? null;
            for (const task of stage.tasks ?? []) {
              await client.query(
                `insert into plan_tasks (
                   id, plan_id, stage_id, title, detail, due_date, status, priority,
                   assignee_label, checklist, notes, linked_purchase_item_ids, source_type, sort_order
                 ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10::jsonb, $11, $12::uuid[], 'fork', $13)`,
                [
                  randomUUID(),
                  newPlanId,
                  targetStageId,
                  task.title,
                  task.detail ?? "",
                  task.due_date ?? null,
                  task.status ?? "todo",
                  task.priority ?? "normal",
                  task.assignee ?? null,
                  JSON.stringify(task.checklist ?? []),
                  task.notes ?? null,
                  task.linked_purchase_item_i_ds ?? [],
                  0
                ]
              );
            }
          }
        }

        if (options.keep_budget_categories && Array.isArray(snapshot.budget_categories)) {
          for (const budget of snapshot.budget_categories) {
            await client.query(
              `insert into budget_categories (
                 id, plan_id, name, planned_amount, spent_amount, currency_code, accent_token, notes, sort_order
               ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
              [
                randomUUID(),
                newPlanId,
                budget.name,
                budget.planned_amount ?? 0,
                budget.spent_amount ?? 0,
                budget.currency_code ?? "CNY",
                budget.accent_token ?? null,
                budget.notes ?? null,
                0
              ]
            );
          }
        }

        if (options.keep_shopping_list && Array.isArray(snapshot.purchase_items)) {
          for (const item of snapshot.purchase_items) {
            await client.query(
              `insert into purchase_items (
                 id, plan_id, title, category_name, status, quantity, unit_price, platform_name, source_url, notes
               ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
              [
                randomUUID(),
                newPlanId,
                item.title,
                item.category_name ?? null,
                item.status ?? "notStarted",
                item.quantity ?? 1,
                item.unit_price ?? 0,
                item.platform_name ?? null,
                item.source_url ?? null,
                item.notes ?? null
              ]
            );
          }
        }

        await client.query(
          `insert into fork_relations (
             id, source_template_id, source_plan_id, target_plan_id, operator_user_id
           ) values ($1, $2, $3, $4, $5)`,
          [randomUUID(), templateId, null, newPlanId, template.owner_user_id]
        );

        await client.query(
          `update shared_templates
           set fork_count = fork_count + 1, updated_at = now()
           where id = $1`,
          [templateId]
        );

        await client.query("commit");

        return {
          plan_id: newPlanId,
          source_template_id: templateId
        };
      } catch (error) {
        await client.query("rollback");
        throw error;
      } finally {
        client.release();
      }
    }
  };
}

async function selectPrimaryPlan(pool, logSql) {
  const result = await query(
    pool,
    `select id, owner_user_id, title, city, guest_count, theme, wedding_date, updated_at
     from wedding_plans
     where status = 'active'
     order by is_primary desc, updated_at desc
     limit 1`,
    [],
    logSql
  );
  return result.rows[0] ?? null;
}

async function buildBootstrapDataForPlan(pool, planId, logSql) {
  const [templates, posts, stageRows, taskRows, budgetRows, purchaseRows] = await Promise.all([
    listTemplatePreviews(pool, logSql),
    listCommunityPosts(pool, logSql),
    listStages(pool, planId, logSql),
    listTasks(pool, planId, logSql),
    listBudgetCategories(pool, planId, logSql),
    listPurchaseItems(pool, planId, logSql)
  ]);
  const plan = await selectPlanById(pool, planId, logSql);
  const recommendations = await listAlmanacRecommendations(pool, planId, logSql);

  const tasksByStage = new Map();
  for (const task of taskRows) {
    const list = tasksByStage.get(task.stage_id) ?? [];
    list.push(mapTask(task));
    tasksByStage.set(task.stage_id, list);
  }

  const stages = stageRows.map((stage) => ({
    id: stage.id,
    title: stage.title,
    order: stage.sort_order,
    status: stage.status,
    start_date: formatDate(stage.start_date),
    due_date: formatDate(stage.due_date),
    summary: stage.summary,
    tasks: tasksByStage.get(stage.id) ?? []
  }));

  const budgetCategories = budgetRows.map((row) => ({
    id: row.id,
    name: row.name,
    planned_amount: decimal(row.planned_amount),
    spent_amount: decimal(row.spent_amount),
    currency_code: row.currency_code,
    accent_token: row.accent_token,
    notes: row.notes
  }));

  const purchaseItems = purchaseRows.map((row) => ({
    id: row.id,
    title: row.title,
    category_name: row.category_name,
    status: row.status,
    quantity: row.quantity,
    unit_price: decimal(row.unit_price),
    platform_name: row.platform_name,
    source_url: row.source_url,
    notes: row.notes,
    linked_budget_category_id: row.linked_budget_category_id
  }));

  const allTasks = stages.flatMap((stage) => stage.tasks);

  return {
    plan_summary: {
      id: plan.id,
      title: plan.title,
      wedding_date: formatDate(plan.wedding_date),
      city: plan.city,
      guest_count: plan.guest_count,
      budget_total: budgetCategories.reduce((sum, item) => sum + item.planned_amount, 0),
      budget_spent: budgetCategories.reduce((sum, item) => sum + item.spent_amount, 0),
      theme: plan.theme,
      cover_image_name: null,
      stage_count: stages.length,
      completed_task_count: allTasks.filter((task) => task.status === "done").length,
      total_task_count: allTasks.length
    },
    stages,
    budget_categories: budgetCategories,
    purchase_items: purchaseItems,
    template_previews: templates,
    community_posts: posts,
    almanac_recommendations: recommendations
  };
}

async function selectPlanById(pool, planId, logSql) {
  const result = await query(
    pool,
    `select id, title, city, guest_count, theme, wedding_date
     from wedding_plans
     where id = $1
     limit 1`,
    [planId],
    logSql
  );
  const plan = result.rows[0];
  if (!plan) {
    throw notFound("plan not found");
  }
  return plan;
}

async function listStages(pool, planId, logSql) {
  const result = await query(
    pool,
    `select id, title, sort_order, status, start_date, due_date, summary
     from plan_stages
     where plan_id = $1
     order by sort_order asc, created_at asc`,
    [planId],
    logSql
  );
  return result.rows;
}

async function listTasks(pool, planId, logSql) {
  const result = await query(
    pool,
    `select id, stage_id, title, detail, due_date, status, priority,
            assignee_label, checklist, notes, linked_purchase_item_ids, sort_order
     from plan_tasks
     where plan_id = $1
     order by sort_order asc, created_at asc`,
    [planId],
    logSql
  );
  return result.rows;
}

async function listBudgetCategories(pool, planId, logSql) {
  const result = await query(
    pool,
    `select id, name, planned_amount, spent_amount, currency_code, accent_token, notes
     from budget_categories
     where plan_id = $1
     order by sort_order asc, created_at asc`,
    [planId],
    logSql
  );
  return result.rows;
}

async function listPurchaseItems(pool, planId, logSql) {
  const result = await query(
    pool,
    `select id, title, category_name, status, quantity, unit_price, platform_name,
            source_url, notes, linked_budget_category_id
     from purchase_items
     where plan_id = $1
     order by created_at asc`,
    [planId],
    logSql
  );
  return result.rows;
}

async function listTemplatePreviews(pool, logSql) {
  const result = await query(
    pool,
    `select id, title, subtitle, city, budget_range, guest_count_range, style_tags,
            stage_count, task_count, fork_count, visibility, author_name, cover_image_name, updated_at
     from shared_templates
     order by updated_at desc, created_at desc
     limit 12`,
    [],
    logSql
  );

  return result.rows.map((row) => ({
    id: row.id,
    title: row.title,
    subtitle: row.subtitle,
    city: row.city,
    budget_range: row.budget_range,
    guest_count_range: row.guest_count_range,
    style_tags: row.style_tags ?? [],
    stage_count: row.stage_count,
    task_count: row.task_count,
    fork_count: row.fork_count,
    visibility: row.visibility,
    author_name: row.author_name,
    cover_image_name: row.cover_image_name,
    updated_at: formatDate(row.updated_at)
  }));
}

async function listCommunityPosts(pool, logSql) {
  const result = await query(
    pool,
    `select id, title, excerpt, author_user_id, post_type, created_at, cover_image_name,
            like_count, comment_count, save_count, tags, related_template_id, related_plan_id
     from community_posts
     order by created_at desc
     limit 20`,
    [],
    logSql
  );

  return result.rows.map((row) => ({
    id: row.id,
    title: row.title,
    excerpt: row.excerpt,
    author_name: authorNameForPost(row.author_user_id),
    author_avatar_name: avatarNameForPost(row.author_user_id),
    type: row.post_type,
    created_at: formatDate(row.created_at),
    cover_image_name: row.cover_image_name,
    like_count: row.like_count,
    comment_count: row.comment_count,
    save_count: row.save_count,
    tags: row.tags ?? [],
    related_template_id: row.related_template_id,
    related_plan_id: row.related_plan_id
  }));
}

async function listAlmanacRecommendations(pool, planId, logSql) {
  const result = await query(
    pool,
    `select recommendation_result
     from almanac_recommendations
     where ($1::uuid is null or plan_id = $1)
     order by created_at desc
     limit 1`,
    [planId ?? null],
    logSql
  );
  if (result.rows[0]?.recommendation_result) {
    return result.rows[0].recommendation_result;
  }
  return createEmptyBootstrapData().almanac_recommendations;
}

function mapTask(row) {
  return {
    id: row.id,
    title: row.title,
    detail: row.detail,
    due_date: formatDate(row.due_date),
    status: row.status,
    priority: row.priority,
    assignee: row.assignee_label,
    checklist: row.checklist ?? [],
    notes: row.notes,
    linked_purchase_item_i_ds: row.linked_purchase_item_ids ?? []
  };
}

async function query(poolOrClient, sql, params, logSql) {
  if (logSql) {
    console.log("[sql]", sql, params);
  }
  return poolOrClient.query(sql, params);
}

function formatDate(value) {
  if (!value) {
    return null;
  }
  if (typeof value === "string") {
    return value.slice(0, 10);
  }
  return value.toISOString().slice(0, 10);
}

function decimal(value) {
  if (value == null) {
    return 0;
  }
  return Number(value);
}

async function resolveDefaultOwnerUserId(client) {
  const result = await client.query(
    `select id
     from users
     order by created_at asc
     limit 1`
  );
  const userId = result.rows[0]?.id;
  if (!userId) {
    throw new Error("no user record found for generated plan");
  }
  return userId;
}

function authorNameForPost(authorUserId) {
  if (!authorUserId) {
    return "匿名用户";
  }
  return {
    "01111111-1111-4111-8111-111111111111": "木木备婚"
  }[authorUserId] ?? "备婚用户";
}

function avatarNameForPost(authorUserId) {
  if (!authorUserId) {
    return null;
  }
  return {
    "01111111-1111-4111-8111-111111111111": "avatar-mumu"
  }[authorUserId] ?? null;
}

function notFound(message) {
  const error = new Error(message);
  error.statusCode = 404;
  return error;
}
