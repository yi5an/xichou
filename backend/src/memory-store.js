import { randomUUID } from "node:crypto";
import { createSeedState } from "./demo-data.js";
import { generatePlanDraft } from "./plan-generator.js";

export function createMemoryStore() {
  const state = structuredClone(createSeedState());

  return {
    async healthcheck() {
      return { ok: true, mode: "memory" };
    },

    async getBootstrapData() {
      return buildBootstrapResponse(state);
    },

    async updateTaskStatus(planId, taskId, status) {
      assertPlan(state, planId);
      const task = state.stages.flatMap((stage) => stage.tasks).find((item) => item.id === taskId);
      if (!task) {
        throw notFound("task not found");
      }
      task.status = status;
    },

    async updatePurchaseStatus(planId, purchaseItemId, status) {
      assertPlan(state, planId);
      const item = state.purchase_items.find((purchase) => purchase.id === purchaseItemId);
      if (!item) {
        throw notFound("purchase item not found");
      }
      item.status = status;
    },

    async updateWeddingDate(planId, weddingDate) {
      assertPlan(state, planId);
      state.plan_summary.wedding_date = weddingDate;
    },

    async previewGeneratedPlan(prompt, sourceLabel) {
      return generatePlanDraft({ prompt, sourceLabel });
    },

    async createGeneratedPlan(prompt, sourceLabel) {
      const draft = generatePlanDraft({ prompt, sourceLabel });
      state.plan_summary = {
        id: randomUUID(),
        title: draft.title,
        wedding_date: null,
        city: draft.city,
        guest_count: draft.guest_count,
        budget_total: draft.budget_total,
        budget_spent: 0,
        theme: draft.theme,
        cover_image_name: null,
        stage_count: draft.stage_count,
        completed_task_count: 0,
        total_task_count: draft.task_count
      };
      state.stages = draft.stage_blueprints.map((stage, stageIndex) => ({
        id: randomUUID(),
        title: stage.title,
        order: stageIndex + 1,
        status: stage.status,
        start_date: null,
        due_date: null,
        summary: stage.summary,
        tasks: stage.tasks.map((taskBlueprint) => ({
          id: randomUUID(),
          title: taskBlueprint.title,
          detail: taskBlueprint.detail,
          due_date: null,
          status: "todo",
          priority: taskBlueprint.priority,
          assignee: null,
          checklist: taskBlueprint.checklist,
          notes: sourceLabel,
          linked_purchase_item_i_ds: []
        }))
      }));
      state.budget_categories = draft.budget_categories.map((budget) => ({
        id: randomUUID(),
        ...budget
      }));
      state.purchase_items = draft.purchase_blueprints.map((item) => {
        const linkedBudget = state.budget_categories.find((budget) => budget.name === item.linked_budget_category_name);
        return {
          id: randomUUID(),
          title: item.title,
          category_name: item.category_name,
          status: item.status,
          quantity: item.quantity,
          unit_price: item.unit_price,
          platform_name: item.platform_name,
          source_url: null,
          notes: item.notes,
          linked_budget_category_id: linkedBudget?.id ?? null
        };
      });
      return buildBootstrapResponse(state);
    },

    async forkTemplate(templateId) {
      const template = state.template_previews.find((item) => item.id === templateId);
      if (!template) {
        throw notFound("template not found");
      }
      template.fork_count += 1;
      state.plan_summary = {
        ...state.plan_summary,
        id: randomUUID(),
        title: `${template.title} · 我的版本`,
        city: template.city,
        theme: template.style_tags.joined(" / ") || state.plan_summary.theme,
        budget_total: state.budget_categories.reduce((sum, item) => sum + item.planned_amount, 0),
        budget_spent: 0
      };
      return {
        plan_id: randomUUID(),
        source_template_id: templateId
      };
    }
  };
}

function buildBootstrapResponse(state) {
  const allTasks = state.stages.flatMap((stage) => stage.tasks);
  state.plan_summary.stage_count = state.stages.length;
  state.plan_summary.completed_task_count = allTasks.filter((task) => task.status === "done").length;
  state.plan_summary.total_task_count = allTasks.length;
  state.plan_summary.budget_total = state.budget_categories.reduce((sum, item) => sum + item.planned_amount, 0);
  state.plan_summary.budget_spent = state.budget_categories.reduce((sum, item) => sum + item.spent_amount, 0);

  return {
    plan_summary: state.plan_summary,
    stages: state.stages,
    budget_categories: state.budget_categories,
    purchase_items: state.purchase_items,
    template_previews: state.template_previews,
    community_posts: state.community_posts,
    almanac_recommendations: state.almanac_recommendations
  };
}

function assertPlan(state, planId) {
  if (state.plan_summary.id !== planId) {
    throw notFound(`plan not found: ${planId}`);
  }
}

function notFound(message) {
  const error = new Error(message);
  error.statusCode = 404;
  return error;
}
