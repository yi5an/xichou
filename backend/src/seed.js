import pg from "pg";
import { config } from "./config.js";
import { createSeedState, createTemplateSnapshot, ids } from "./demo-data.js";

const { Pool } = pg;

if (!config.databaseUrl) {
  console.error("Missing DATABASE_URL or DATABASE_* configuration.");
  process.exit(1);
}

const pool = new Pool({
  connectionString: config.databaseUrl,
  ssl: false
});

const seedState = createSeedState();

try {
  await seed();
  console.log("Seed completed.");
} catch (error) {
  console.error("Seed failed:", error);
  process.exitCode = 1;
} finally {
  await pool.end();
}

async function seed() {
  const client = await pool.connect();
  try {
    await client.query("begin");
    await clearDatabase(client);
    await insertUserGraph(client);
    await insertPlanGraph(client);
    await insertTemplates(client);
    await insertPosts(client);
    await insertAlmanac(client);
    await client.query("commit");
  } catch (error) {
    await client.query("rollback");
    throw error;
  } finally {
    client.release();
  }
}

async function clearDatabase(client) {
  await client.query(`
    truncate table
      post_favorites,
      post_likes,
      post_comments,
      community_posts,
      fork_relations,
      shared_templates,
      plan_files,
      plan_records,
      purchase_items,
      budget_categories,
      plan_subtasks,
      plan_tasks,
      plan_stages,
      plan_collaborators,
      almanac_recommendations,
      almanac_profiles,
      ai_jobs,
      ai_prompt_versions,
      review_tasks,
      audit_logs,
      wedding_plans,
      wedding_profiles,
      user_profiles,
      users
    cascade
  `);
}

async function insertUserGraph(client) {
  await client.query(
    `insert into users (id, phone, email, status)
     values ($1, $2, $3, 'active')`,
    [ids.user, "13800000000", "mumu@example.com"]
  );

  await client.query(
    `insert into user_profiles (id, user_id, nickname, avatar_url, city, bio)
     values ($1, $2, $3, $4, $5, $6)`,
    [ids.userProfile, ids.user, "木木备婚", "avatar-mumu", "上海", "记录真实备婚过程。"]
  );

  await client.query(
    `insert into wedding_profiles (
       id, user_id, partner_name, city, budget, guest_count, style_tags,
       wedding_date_start, wedding_date_end
     ) values ($1, $2, $3, $4, $5, $6, $7::jsonb, $8, $9)`,
    [
      ids.weddingProfile,
      ids.user,
      "周叙",
      "上海",
      180000,
      120,
      JSON.stringify(["草坪", "电影感", "自然光"]),
      "2026-10-01",
      "2026-11-30"
    ]
  );
}

async function insertPlanGraph(client) {
  const summary = seedState.plan_summary;

  await client.query(
    `insert into wedding_plans (
       id, owner_user_id, profile_id, title, city, guest_count, budget_total,
       theme, wedding_date, source_type, status, is_primary
     ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, 'manual', 'active', true)`,
    [
      ids.plan,
      ids.user,
      ids.weddingProfile,
      summary.title,
      summary.city,
      summary.guest_count,
      summary.budget_total,
      summary.theme,
      summary.wedding_date
    ]
  );

  await client.query(
    `update wedding_profiles
     set default_plan_id = $2
     where id = $1`,
    [ids.weddingProfile, ids.plan]
  );

  for (const stage of seedState.stages) {
    await client.query(
      `insert into plan_stages (
         id, plan_id, title, sort_order, status, start_date, due_date, summary
       ) values ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [
        stage.id,
        ids.plan,
        stage.title,
        stage.order,
        stage.status,
        stage.start_date,
        stage.due_date,
        stage.summary
      ]
    );

    let taskSortOrder = 0;
    for (const task of stage.tasks) {
      await client.query(
        `insert into plan_tasks (
           id, plan_id, stage_id, title, detail, due_date, status, priority,
           assignee_label, checklist, notes, linked_purchase_item_ids, source_type, sort_order
         ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10::jsonb, $11, $12::uuid[], 'manual', $13)`,
        [
          task.id,
          ids.plan,
          stage.id,
          task.title,
          task.detail,
          task.due_date,
          task.status,
          task.priority,
          task.assignee,
          JSON.stringify(task.checklist ?? []),
          task.notes,
          task.linked_purchase_item_i_ds ?? [],
          taskSortOrder++
        ]
      );
    }
  }

  let budgetSortOrder = 0;
  for (const budget of seedState.budget_categories) {
    await client.query(
      `insert into budget_categories (
         id, plan_id, name, planned_amount, spent_amount, currency_code, accent_token, notes, sort_order
       ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
      [
        budget.id,
        ids.plan,
        budget.name,
        budget.planned_amount,
        budget.spent_amount,
        budget.currency_code,
        budget.accent_token,
        budget.notes,
        budgetSortOrder++
      ]
    );
  }

  for (const item of seedState.purchase_items) {
    await client.query(
      `insert into purchase_items (
         id, plan_id, linked_budget_category_id, title, category_name, status,
         quantity, unit_price, platform_name, source_url, notes
       ) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)`,
      [
        item.id,
        ids.plan,
        item.linked_budget_category_id,
        item.title,
        item.category_name,
        item.status,
        item.quantity,
        item.unit_price,
        item.platform_name,
        item.source_url,
        item.notes
      ]
    );
  }
}

async function insertTemplates(client) {
  for (const template of seedState.template_previews) {
    await client.query(
      `insert into shared_templates (
         id, source_plan_id, owner_user_id, title, subtitle, city, budget_range,
         guest_count_range, style_tags, stage_count, task_count, fork_count,
         visibility, review_status, author_name, cover_image_name, template_snapshot
       ) values (
         $1, $2, $3, $4, $5, $6, $7, $8, $9::jsonb, $10, $11, $12,
         $13, 'approved', $14, $15, $16::jsonb
       )`,
      [
        template.id,
        ids.plan,
        ids.user,
        template.title,
        template.subtitle,
        template.city,
        template.budget_range,
        template.guest_count_range,
        JSON.stringify(template.style_tags ?? []),
        template.stage_count,
        template.task_count,
        template.fork_count,
        template.visibility,
        template.author_name,
        template.cover_image_name,
        JSON.stringify(createTemplateSnapshot(seedState, template.id))
      ]
    );
  }
}

async function insertPosts(client) {
  for (const post of seedState.community_posts) {
    await client.query(
      `insert into community_posts (
         id, author_user_id, related_plan_id, related_template_id, post_type, title,
         excerpt, content, cover_image_name, visibility, review_status,
         like_count, comment_count, save_count, tags, created_at
       ) values (
         $1, $2, $3, $4, $5, $6, $7, $8, $9, 'public', 'approved',
         $10, $11, $12, $13::jsonb, $14
       )`,
      [
        post.id,
        ids.user,
        post.related_plan_id,
        post.related_template_id,
        post.type,
        post.title,
        post.excerpt,
        post.excerpt,
        post.cover_image_name,
        post.like_count,
        post.comment_count,
        post.save_count,
        JSON.stringify(post.tags ?? []),
        `${post.created_at}T09:00:00Z`
      ]
    );
  }
}

async function insertAlmanac(client) {
  await client.query(
    `insert into almanac_recommendations (
       id, user_id, plan_id, preferences, recommendation_result, selected_date
     ) values ($1, $2, $3, $4::jsonb, $5::jsonb, $6)`,
    [
      ids.almanacRecord,
      ids.user,
      ids.plan,
      JSON.stringify({
        preferWeekend: true,
        preferHoliday: false,
        considerVenueAvailability: true,
        considerGuestTravel: true
      }),
      JSON.stringify(seedState.almanac_recommendations),
      seedState.almanac_recommendations[0].wedding_date
    ]
  );
}
