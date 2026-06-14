export const ids = {
  user: "01111111-1111-4111-8111-111111111111",
  userProfile: "02111111-1111-4111-8111-111111111111",
  weddingProfile: "03111111-1111-4111-8111-111111111111",
  plan: "11111111-1111-4111-8111-111111111111",
  stages: [
    "21111111-1111-4111-8111-111111111111",
    "21111111-1111-4111-8111-111111111112",
    "21111111-1111-4111-8111-111111111113",
    "21111111-1111-4111-8111-111111111114",
    "21111111-1111-4111-8111-111111111115"
  ],
  tasks: [
    "31111111-1111-4111-8111-111111111111",
    "31111111-1111-4111-8111-111111111112",
    "31111111-1111-4111-8111-111111111113",
    "31111111-1111-4111-8111-111111111114",
    "31111111-1111-4111-8111-111111111115",
    "31111111-1111-4111-8111-111111111116",
    "31111111-1111-4111-8111-111111111117",
    "31111111-1111-4111-8111-111111111118",
    "31111111-1111-4111-8111-111111111119",
    "31111111-1111-4111-8111-11111111111a"
  ],
  budgets: {
    venue: "41111111-1111-4111-8111-111111111111",
    photo: "41111111-1111-4111-8111-111111111112",
    dress: "41111111-1111-4111-8111-111111111113",
    decoration: "41111111-1111-4111-8111-111111111114",
    gift: "41111111-1111-4111-8111-111111111115"
  },
  purchases: [
    "51111111-1111-4111-8111-111111111111",
    "51111111-1111-4111-8111-111111111112",
    "51111111-1111-4111-8111-111111111113",
    "51111111-1111-4111-8111-111111111114"
  ],
  templates: [
    "61111111-1111-4111-8111-111111111111",
    "61111111-1111-4111-8111-111111111112"
  ],
  posts: [
    "71111111-1111-4111-8111-111111111111",
    "71111111-1111-4111-8111-111111111112",
    "71111111-1111-4111-8111-111111111113"
  ],
  almanacRecord: "81111111-1111-4111-8111-111111111110",
  almanacRecommendations: [
    "81111111-1111-4111-8111-111111111111",
    "81111111-1111-4111-8111-111111111112",
    "81111111-1111-4111-8111-111111111113"
  ]
};

export function createSeedState() {
  return {
    plan_summary: {
      id: ids.plan,
      title: "林初 & 周叙的婚礼计划",
      wedding_date: "2026-10-18",
      city: "上海",
      guest_count: 120,
      budget_total: 180000,
      budget_spent: 58400,
      theme: "草坪 / 电影感",
      cover_image_name: "wedding-preview-cover",
      stage_count: 5,
      completed_task_count: 3,
      total_task_count: 10
    },
    stages: [
      {
        id: ids.stages[0],
        title: "择日定档",
        order: 1,
        status: "completed",
        start_date: "2025-12-01",
        due_date: "2026-02-15",
        summary: "先锁定婚期，再倒排全部筹备节点。",
        tasks: [
          task(0, "输入双方生辰信息", "用于生成候选婚期和黄历说明。", "2026-01-08", "done", "high", "双方", ["确认公历/农历", "确认时辰"], "信息已私密保存。"),
          task(1, "生成候选婚期", "结合黄历、八字和场地档期筛出 3 个备选日期。", "2026-01-12", "done", "high", "系统", ["出候选日期", "做现实约束筛选"])
        ]
      },
      {
        id: ids.stages[1],
        title: "场地与团队",
        order: 2,
        status: "inProgress",
        start_date: "2026-02-16",
        due_date: "2026-05-30",
        summary: "锁定酒店、摄影、主持和化妆团队。",
        tasks: [
          task(2, "筛选 3 家酒店", "对比档期、餐标、草坪位置和雨天方案。", "2026-04-24", "done", "urgent", "新娘", ["问档期", "问餐标", "问场地费"], "已锁定备选 2 家。"),
          task(3, "确认摄影摄像套餐", "确定双机位、精修张数和出片周期。", "2026-04-28", "doing", "high", "双方", ["看案例", "确认风格", "确认排班"]),
          task(4, "联系婚礼策划", "确认执行团队、流程和现场统筹。", "2026-05-08", "todo", "high", "新郎", ["问档期", "看案例", "对流程"])
        ]
      },
      {
        id: ids.stages[2],
        title: "礼服与影像",
        order: 3,
        status: "inProgress",
        start_date: "2026-05-01",
        due_date: "2026-08-31",
        summary: "试纱、定妆、婚纱照和婚礼影像同步推进。",
        tasks: [
          task(5, "完成试纱并确定主纱", "以草坪婚礼动线和天气适配度为判断标准。", "2026-06-12", "todo", "high", "新娘", ["试 3 套主纱", "拍照比对", "确认修改周期"]),
          task(6, "婚纱照拍摄", "完成外景和室内双场景拍摄。", "2026-07-03", "todo", "normal", "双方", ["确认风格", "定妆造", "拍摄排期"])
        ]
      },
      {
        id: ids.stages[3],
        title: "宾客与纸品",
        order: 4,
        status: "notStarted",
        start_date: "2026-07-01",
        due_date: "2026-09-20",
        summary: "邀请名单、请柬和座位安排。",
        tasks: [
          task(7, "确认宾客名单", "区分核心宾客、同事和远亲。", "2026-08-10", "todo", "normal", "双方", ["初稿", "双方确认", "家长确认"]),
          task(8, "设计请柬与席位卡", "统一婚礼主题视觉。", "2026-08-25", "todo", "normal", "新娘", ["文案", "版式", "打样"])
        ]
      },
      {
        id: ids.stages[4],
        title: "婚礼冲刺",
        order: 5,
        status: "notStarted",
        start_date: "2026-10-01",
        due_date: "2026-10-17",
        summary: "最后一周确认所有执行细节。",
        tasks: [
          task(9, "婚礼彩排", "对流程、站位、音乐和致辞进行最后确认。", "2026-10-16", "todo", "urgent", "双方", ["站位", "音乐", "流程卡"])
        ]
      }
    ],
    budget_categories: [
      budget(ids.budgets.venue, "场地", 80000, 32000, "sage", "酒店与场地布置费用。"),
      budget(ids.budgets.photo, "摄影摄像", 18000, 12000, "amber", "含双机位和精修。"),
      budget(ids.budgets.dress, "礼服", 20000, 9800, "rose", "主纱、敬酒服和婚鞋。"),
      budget(ids.budgets.decoration, "花艺布置", 50000, 4600, "ivory", "舞台、迎宾区和桌花。"),
      budget(ids.budgets.gift, "伴手礼", 12000, 0, "gold", "喜糖、伴手礼和纸品。")
    ],
    purchase_items: [
      purchase(0, "喜糖礼盒", "伴手礼", "readyToBuy", 120, 18, "天猫", "https://example.com/happy-candy", "和请柬统一视觉。", ids.budgets.gift),
      purchase(1, "婚鞋", "礼服", "researching", 1, 1680, "小红书种草", null, "考虑舒适度和草坪婚礼适配。", ids.budgets.dress),
      purchase(2, "誓言卡", "纸品", "notStarted", 2, 48, "淘宝", null, "婚礼当天使用。", ids.budgets.gift),
      purchase(3, "应急包", "婚礼物资", "purchased", 1, 320, "京东", null, "已购买备用。", ids.budgets.decoration)
    ],
    template_previews: [
      {
        id: ids.templates[0],
        title: "15 万上海草坪婚礼计划",
        subtitle: "适合 100-140 人的轻松自然风格婚礼模板。",
        city: "上海",
        budget_range: "12-18 万",
        guest_count_range: "100-140 人",
        style_tags: ["草坪", "电影感", "自然光"],
        stage_count: 6,
        task_count: 42,
        fork_count: 1248,
        visibility: "publicTemplate",
        author_name: "木木备婚",
        cover_image_name: "template-lawn-wedding",
        updated_at: "2026-04-14"
      },
      {
        id: ids.templates[1],
        title: "极简酒店婚礼模板",
        subtitle: "适合预算中等、执行效率优先的城市婚礼。",
        city: "杭州",
        budget_range: "10-15 万",
        guest_count_range: "80-120 人",
        style_tags: ["极简", "酒店", "高效"],
        stage_count: 5,
        task_count: 31,
        fork_count: 866,
        visibility: "publicTemplate",
        author_name: "June",
        cover_image_name: "template-hotel-wedding",
        updated_at: "2026-04-10"
      }
    ],
    community_posts: [
      post(ids.posts[0], "我们把草坪婚礼预算压到 15 万的办法", "分享酒店对比、花艺压缩和摄影套餐的真实决策过程。", "木木备婚", "avatar-mumu", "planTemplate", "2026-04-08", "post-budget-cover", 3521, 186, 1248, ["预算", "草坪婚礼", "避坑"], ids.templates[0]),
      post(ids.posts[1], "试纱记录：如何选到一条真正适合草坪婚礼的主纱", "三家店、九套纱、最后留下来的判断标准。", "棠棠", "avatar-tangtang", "note", "2026-04-11", "post-dress-cover", 1834, 91, 622, ["试纱", "礼服", "记录"]),
      post(ids.posts[2], "上海婚礼黄历择日实录", "结合黄历、八字和酒店档期给出的三个候选日期，最后怎么定。", "周叙", "avatar-zhouxu", "review", "2026-04-13", "post-almanac-cover", 902, 54, 210, ["择日", "八字", "黄历"])
    ],
    almanac_recommendations: [
      almanac(ids.almanacRecommendations[0], "2026-10-18", "周日", "农历八月廿八", "excellent", 94, "宜嫁娶，五行协调度高。", "周末档期友好，亲友到场便利。", ["户外仪式", "草坪婚礼", "家庭聚会"], ["需要超早开场的流程"]),
      almanac(ids.almanacRecommendations[1], "2026-10-25", "周日", "农历九月初五", "good", 88, "宜订盟、纳采，适合做婚礼仪式。", "预算和档期平衡较好。", ["酒店婚礼", "中预算婚礼"], ["极端天气敏感型户外布置"]),
      almanac(ids.almanacRecommendations[2], "2026-11-08", "周日", "农历九月十九", "fair", 79, "可作为备选良日。", "长辈接受度高，行程安排宽松。", ["家庭型婚礼", "冬季前婚礼"], ["草坪落叶季的布置复杂度"])
    ]
  };
}

export function createEmptyBootstrapData() {
  const state = createSeedState();
  return {
    plan_summary: {
      id: null,
      title: "正在准备你的婚礼计划",
      wedding_date: null,
      city: "待设置",
      guest_count: 0,
      budget_total: 0,
      budget_spent: 0,
      theme: "婚礼风格待定",
      cover_image_name: null,
      stage_count: 0,
      completed_task_count: 0,
      total_task_count: 0
    },
    stages: [],
    budget_categories: [],
    purchase_items: [],
    template_previews: state.template_previews,
    community_posts: state.community_posts,
    almanac_recommendations: state.almanac_recommendations
  };
}

export function createTemplateSnapshot(seedState, templateId) {
  const template = seedState.template_previews.find((item) => item.id === templateId) ?? seedState.template_previews[0];
  return {
    template_meta: {
      template_id: template.id,
      title: template.title,
      subtitle: template.subtitle,
      city: template.city,
      budget_range: template.budget_range,
      guest_count_range: template.guest_count_range,
      style_tags: template.style_tags
    },
    plan_summary: {
      ...seedState.plan_summary,
      title: template.title,
      city: template.city
    },
    stages: seedState.stages,
    budget_categories: seedState.budget_categories,
    purchase_items: seedState.purchase_items
  };
}

function task(index, title, detail, dueDate, status, priority, assignee, checklist, notes = null) {
  return {
    id: ids.tasks[index],
    title,
    detail,
    due_date: dueDate,
    status,
    priority,
    assignee,
    checklist,
    notes,
    linked_purchase_item_i_ds: []
  };
}

function budget(id, name, plannedAmount, spentAmount, accentToken, notes) {
  return {
    id,
    name,
    planned_amount: plannedAmount,
    spent_amount: spentAmount,
    currency_code: "CNY",
    accent_token: accentToken,
    notes
  };
}

function purchase(index, title, categoryName, status, quantity, unitPrice, platformName, sourceURL, notes, linkedBudgetCategoryID) {
  return {
    id: ids.purchases[index],
    title,
    category_name: categoryName,
    status,
    quantity,
    unit_price: unitPrice,
    platform_name: platformName,
    source_url: sourceURL,
    notes,
    linked_budget_category_id: linkedBudgetCategoryID
  };
}

function post(id, title, excerpt, authorName, avatarName, type, createdAt, coverImageName, likeCount, commentCount, saveCount, tags, relatedTemplateID = null) {
  return {
    id,
    title,
    excerpt,
    author_name: authorName,
    author_avatar_name: avatarName,
    type,
    created_at: createdAt,
    cover_image_name: coverImageName,
    like_count: likeCount,
    comment_count: commentCount,
    save_count: saveCount,
    tags,
    related_template_id: relatedTemplateID,
    related_plan_id: null
  };
}

function almanac(id, weddingDate, weekdayText, lunarDateText, level, score, traditionalReason, practicalReason, suitableFor, avoid) {
  return {
    id,
    wedding_date: weddingDate,
    weekday_text: weekdayText,
    lunar_date_text: lunarDateText,
    level,
    score,
    traditional_reason: traditionalReason,
    practical_reason: practicalReason,
    suitable_for: suitableFor,
    avoid
  };
}
