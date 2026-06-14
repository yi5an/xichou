const STORAGE_KEY = "xi-chou-wedding-os-v1";

const STAGES = [
  {
    key: "vision",
    label: "愿景启动",
    window: "婚前 12-9 个月",
    summary: "确定婚期、预算、婚礼规模和整体风格。",
  },
  {
    key: "booking",
    label: "资源锁定",
    window: "婚前 8-5 个月",
    summary: "预订场地和核心团队，形成初步执行框架。",
  },
  {
    key: "style",
    label: "内容定型",
    window: "婚前 4-2 个月",
    summary: "礼服、影像、宾客与纸品进入细化阶段。",
  },
  {
    key: "launch",
    label: "婚礼冲刺",
    window: "婚前 45 天内",
    summary: "采购收尾、流程彩排、现场细节确认。",
  },
];

const TASK_TEMPLATES = [
  {
    id: "date",
    title: "确定婚礼日期与办礼形式",
    description: "和双方家庭确认婚期、婚礼规模与是否需要订婚/回门安排。",
    offsetDays: -330,
    stage: "vision",
    category: "策划",
    priority: "高优先级",
  },
  {
    id: "budget",
    title: "建立备婚预算与储蓄计划",
    description: "拆分场地、摄影、礼服、采购等大类预算，尽早建立财务边界。",
    offsetDays: -320,
    stage: "vision",
    category: "预算",
    priority: "高优先级",
  },
  {
    id: "venue",
    title: "锁定场地与宴会档期",
    description: "确认酒店/草坪/目的地婚礼场地，预估桌数和宴会流程。",
    offsetDays: -290,
    stage: "booking",
    category: "场地",
    priority: "高优先级",
  },
  {
    id: "planner",
    title: "筛选婚礼策划与四大金刚",
    description: "对比婚礼策划、主持、化妆、摄影摄像团队并完成初步预订。",
    offsetDays: -260,
    stage: "booking",
    category: "团队",
    priority: "高优先级",
  },
  {
    id: "dress",
    title: "确定主纱、敬酒服和西服方向",
    description: "安排试纱、试妆和西服定制，预留修改时间。",
    offsetDays: -180,
    stage: "style",
    category: "礼服",
    priority: "高优先级",
  },
  {
    id: "photoshoot",
    title: "安排婚纱照拍摄与修片",
    description: "预定拍摄档期，预留修片、相册和迎宾物料设计时间。",
    offsetDays: -160,
    stage: "style",
    category: "影像",
    priority: "中优先级",
  },
  {
    id: "guestlist",
    title: "确认宾客名单与住宿交通",
    description: "同步双方家庭的宾客名单，并梳理异地宾客的酒店和接驳需求。",
    offsetDays: -95,
    stage: "style",
    category: "宾客",
    priority: "高优先级",
  },
  {
    id: "invitation",
    title: "制作请柬、桌卡和流程纸品",
    description: "统一纸品视觉并准备电子请柬、席位卡、誓言卡等细节物料。",
    offsetDays: -75,
    stage: "style",
    category: "请柬纸品",
    priority: "中优先级",
  },
  {
    id: "favors",
    title: "采购喜糖、伴手礼和伴娘伴郎礼",
    description: "按宾客人数准备喜糖、回礼盒和婚房迎宾小物。",
    offsetDays: -50,
    stage: "launch",
    category: "喜糖伴手礼",
    priority: "高优先级",
  },
  {
    id: "ring",
    title: "确定婚戒、首饰和婚鞋包袋",
    description: "补齐造型搭配，留出试戴、刻字和尺寸修改时间。",
    offsetDays: -45,
    stage: "launch",
    category: "珠宝",
    priority: "中优先级",
  },
  {
    id: "decor",
    title: "确认现场布置与婚房布置清单",
    description: "最终核对花艺、背景板、桌花、迎宾区和婚房布置物料。",
    offsetDays: -30,
    stage: "launch",
    category: "场地布置",
    priority: "高优先级",
  },
  {
    id: "schedule",
    title: "锁定婚礼当天流程与时间表",
    description: "输出新人、伴郎伴娘、摄影师、主持和酒店的统一流程单。",
    offsetDays: -14,
    stage: "launch",
    category: "流程",
    priority: "高优先级",
  },
  {
    id: "rehearsal",
    title: "进行彩排并核对所有应急物品",
    description: "确认誓言卡、戒指盒、红包、纸巾、备用鞋和应急包。",
    offsetDays: -3,
    stage: "launch",
    category: "执行",
    priority: "高优先级",
  },
  {
    id: "thanks",
    title: "婚礼后整理照片并发送感谢回礼",
    description: "归档婚礼素材，感谢宾客与工作人员，沉淀复盘内容。",
    offsetDays: 5,
    stage: "launch",
    category: "复盘",
    priority: "中优先级",
  },
];

const MARKET_PRODUCTS = [
  {
    id: "dress-main",
    title: "缎面主纱试穿预约",
    category: "礼服",
    platform: "小红书",
    stage: "内容定型",
    price: 299,
    tags: ["试纱清单", "高定感", "轻奢"],
    matches: ["礼服"],
    url: "https://www.xiaohongshu.com/",
    description: "用于种草、筛店和记录试纱心得，适合在决策期做款式对比。",
  },
  {
    id: "toast-dress",
    title: "敬酒服与晚宴第二套",
    category: "礼服",
    platform: "天猫",
    stage: "内容定型",
    price: 1680,
    tags: ["敬酒服", "轻礼服", "到手快"],
    matches: ["礼服"],
    url: "https://www.tmall.com/",
    description: "适合预算可控的新娘第二造型采购，重点看尺码和退换政策。",
  },
  {
    id: "invite-kit",
    title: "电子请柬与纸品设计套装",
    category: "请柬纸品",
    platform: "淘宝",
    stage: "内容定型",
    price: 498,
    tags: ["请柬", "桌卡", "誓言卡"],
    matches: ["请柬纸品"],
    url: "https://www.taobao.com/",
    description: "包含统一视觉模板，方便快速落地电子请柬和现场纸品。",
  },
  {
    id: "favor-box",
    title: "喜糖伴手礼包装礼盒",
    category: "喜糖伴手礼",
    platform: "1688",
    stage: "婚礼冲刺",
    price: 6.8,
    tags: ["批量采购", "回礼盒", "高性价比"],
    matches: ["喜糖伴手礼"],
    url: "https://www.1688.com/",
    description: "适合大批量采购礼盒和包装辅料，适合伴手礼统一打包。",
  },
  {
    id: "wedding-candy",
    title: "喜糖与伴手礼零食组合",
    category: "喜糖伴手礼",
    platform: "京东",
    stage: "婚礼冲刺",
    price: 368,
    tags: ["喜糖", "送礼", "次日达"],
    matches: ["喜糖伴手礼"],
    url: "https://www.jd.com/",
    description: "适合做标准化礼盒内容搭配，适合冲刺阶段补货。",
  },
  {
    id: "ring-box",
    title: "婚戒对戒与刻字服务",
    category: "珠宝",
    platform: "天猫",
    stage: "婚礼冲刺",
    price: 8999,
    tags: ["对戒", "刻字", "仪式感"],
    matches: ["珠宝"],
    url: "https://www.tmall.com/",
    description: "适合确定婚戒预算后集中对比材质、款式和定制周期。",
  },
  {
    id: "shoe-set",
    title: "婚鞋与手包搭配",
    category: "珠宝",
    platform: "淘宝",
    stage: "婚礼冲刺",
    price: 699,
    tags: ["婚鞋", "手包", "替换鞋"],
    matches: ["珠宝", "礼服"],
    url: "https://www.taobao.com/",
    description: "便于完成整体造型搭配，也能同步采购备用平底鞋。",
  },
  {
    id: "decor-set",
    title: "迎宾区与桌花装饰套装",
    category: "场地布置",
    platform: "1688",
    stage: "婚礼冲刺",
    price: 1280,
    tags: ["花艺", "桌花", "迎宾牌"],
    matches: ["场地布置", "场地"],
    url: "https://www.1688.com/",
    description: "适合与策划方案配合采购装饰物料，降低临时补货风险。",
  },
  {
    id: "room-decor",
    title: "婚房布置与晨拍道具",
    category: "婚房布置",
    platform: "淘宝",
    stage: "婚礼冲刺",
    price: 458,
    tags: ["婚房", "晨拍", "拍照出片"],
    matches: ["场地布置", "执行"],
    url: "https://www.taobao.com/",
    description: "适用于接亲、晨拍和仪式前置空间的氛围搭建。",
  },
  {
    id: "emergency-kit",
    title: "婚礼当天应急包",
    category: "婚房布置",
    platform: "京东",
    stage: "婚礼冲刺",
    price: 188,
    tags: ["应急", "补妆", "安全感"],
    matches: ["执行"],
    url: "https://www.jd.com/",
    description: "包含针线、止痛贴、吸油纸、备用袜等高频应急物品。",
  },
];

const SEED_POSTS = [
  {
    id: "seed-1",
    title: "试纱日最值得记录的不是裙子，而是身体感受",
    body: "原本以为自己会喜欢重工华丽款，真正上身后反而更确定自己想要一条轻盈、行动自如的缎面主纱。当天把每一套的活动感、肩颈线条和长辈反馈都记下来，后面做决策快很多。",
    mood: "轻盈",
    visibility: "public",
    tags: ["礼服", "试纱", "决策笔记"],
    likes: 36,
    saves: 18,
    createdAt: "2026-04-08",
  },
  {
    id: "seed-2",
    title: "我们把预算会开成了一个超有效的双人例会",
    body: "把预算分成必须项、加分项和可延后项后，焦虑感明显下降。每周只看一次预算表，每次只做 2 个决定，既不会内耗，也能持续推进。",
    mood: "克制",
    visibility: "private",
    tags: ["预算", "双人协作", "备婚日记"],
    likes: 14,
    saves: 7,
    createdAt: "2026-04-05",
  },
  {
    id: "seed-3",
    title: "如果你也在准备伴手礼，先从打包体验开始想",
    body: "我们不是先挑礼物，而是先定义宾客拿到手的感觉：体积不要太大、颜色统一、打开就能闻到香气。最后反而更容易筛掉不合适的东西。",
    mood: "治愈",
    visibility: "public",
    tags: ["伴手礼", "采购", "婚礼灵感"],
    likes: 51,
    saves: 29,
    createdAt: "2026-03-30",
  },
];

const dom = {
  coupleNames: document.querySelector("#couple-names"),
  weddingDate: document.querySelector("#wedding-date"),
  city: document.querySelector("#city"),
  totalBudget: document.querySelector("#total-budget"),
  guestCount: document.querySelector("#guest-count"),
  styleTags: document.querySelector("#style-tags"),
  storyline: document.querySelector("#storyline"),
  plannerForm: document.querySelector("#planner-form"),
  timelineGrid: document.querySelector("#timeline-grid"),
  taskList: document.querySelector("#task-list"),
  taskForm: document.querySelector("#task-form"),
  taskFilter: document.querySelector("#task-filter"),
  taskSummary: document.querySelector("#task-summary"),
  budgetList: document.querySelector("#budget-list"),
  budgetForm: document.querySelector("#budget-form"),
  resetBudget: document.querySelector("#reset-budget"),
  budgetProgressBar: document.querySelector("#budget-progress-bar"),
  budgetTotal: document.querySelector("#budget-total"),
  budgetSpent: document.querySelector("#budget-spent"),
  budgetRemaining: document.querySelector("#budget-remaining"),
  platformFilter: document.querySelector("#platform-filter"),
  categoryFilter: document.querySelector("#category-filter"),
  marketplaceGrid: document.querySelector("#marketplace-grid"),
  marketplaceSummary: document.querySelector("#marketplace-summary"),
  insightList: document.querySelector("#insight-list"),
  shoppingBriefList: document.querySelector("#shopping-brief-list"),
  postForm: document.querySelector("#post-form"),
  postGrid: document.querySelector("#post-grid"),
  daysToWedding: document.querySelector("#days-to-wedding"),
  weddingPhase: document.querySelector("#wedding-phase"),
  completionRate: document.querySelector("#completion-rate"),
  taskProgressNote: document.querySelector("#task-progress-note"),
  budgetUsage: document.querySelector("#budget-usage"),
  budgetNote: document.querySelector("#budget-note"),
  postCount: document.querySelector("#post-count"),
  publicPostNote: document.querySelector("#public-post-note"),
  nextFocusTitle: document.querySelector("#next-focus-title"),
  nextFocusText: document.querySelector("#next-focus-text"),
};

const uiState = {
  taskFilter: "all",
  platformFilter: "all",
  categoryFilter: "all",
};

const state = loadState();

renderApp();
bindEvents();

function loadState() {
  const defaultState = createDefaultState();
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) {
      return defaultState;
    }

    const saved = JSON.parse(raw);
    return {
      profile: {
        ...defaultState.profile,
        ...(saved.profile || {}),
      },
      taskStatus: saved.taskStatus || {},
      customTasks: Array.isArray(saved.customTasks) ? saved.customTasks : [],
      budgets: Array.isArray(saved.budgets) && saved.budgets.length ? saved.budgets : defaultState.budgets,
      posts: Array.isArray(saved.posts) && saved.posts.length ? saved.posts : defaultState.posts,
      productSelections: {
        wishlist: Array.isArray(saved.productSelections?.wishlist) ? saved.productSelections.wishlist : [],
        purchased: Array.isArray(saved.productSelections?.purchased) ? saved.productSelections.purchased : [],
      },
    };
  } catch (error) {
    console.warn("Failed to load local state, using defaults.", error);
    return defaultState;
  }
}

function createDefaultState() {
  const totalBudget = 180000;
  return {
    profile: {
      coupleNames: "林初 & 周叙",
      weddingDate: getDefaultWeddingDate(),
      city: "上海",
      totalBudget,
      guestCount: 120,
      styleTags: "草坪, 电影感, 暖金, 极简",
      storyline: "想要一场松弛、真诚、能让双方家人都融入其中的婚礼，重点保留仪式感和好看的纪实照片。",
    },
    taskStatus: {},
    customTasks: [],
    budgets: createBudgetPlan(totalBudget),
    posts: SEED_POSTS,
    productSelections: {
      wishlist: ["dress-main", "favor-box"],
      purchased: [],
    },
  };
}

function createBudgetPlan(totalBudget) {
  const budget = toNumber(totalBudget);
  const ratios = [
    ["场地宴会", 0.35, "酒店、场地费、餐标与基础服务费"],
    ["摄影摄像", 0.14, "婚礼跟拍、摄像、快剪或晨拍需求"],
    ["礼服造型", 0.13, "主纱、敬酒服、西服、婚鞋和妆造"],
    ["婚礼策划", 0.11, "策划费、主持、花艺和现场执行"],
    ["喜糖伴手礼", 0.08, "喜糖、伴手礼、伴郎伴娘礼物"],
    ["纸品与布置", 0.07, "请柬、桌卡、迎宾牌和现场物料"],
    ["珠宝与配饰", 0.07, "婚戒、首饰、手包和配件"],
    ["预备金", 0.05, "临时加项、应急采购和超支缓冲"],
  ];

  return ratios.map(([name, ratio, note]) => ({
    id: slugify(name),
    name,
    planned: Math.round(budget * ratio),
    spent: 0,
    note,
    removable: false,
  }));
}

function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

function bindEvents() {
  dom.plannerForm.addEventListener("submit", (event) => {
    event.preventDefault();
    state.profile = {
      coupleNames: dom.coupleNames.value.trim() || "未命名新人",
      weddingDate: dom.weddingDate.value,
      city: dom.city.value.trim() || "未设置城市",
      totalBudget: toNumber(dom.totalBudget.value),
      guestCount: toNumber(dom.guestCount.value),
      styleTags: dom.styleTags.value.trim(),
      storyline: dom.storyline.value.trim(),
    };
    saveState();
    renderApp();
  });

  dom.taskForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    const title = String(formData.get("title") || "").trim();
    const dueDate = String(formData.get("dueDate") || "").trim();
    const category = String(formData.get("category") || "").trim() || "自定义";

    if (!title || !dueDate) {
      return;
    }

    state.customTasks.unshift({
      id: uid("task"),
      title,
      dueDate,
      category,
      description: "自定义补充事项，建议及时同步给另一半或家人协同推进。",
      priority: "自定义",
      stage: "launch",
      source: "custom",
    });

    event.currentTarget.reset();
    saveState();
    renderApp();
  });

  dom.taskFilter.addEventListener("change", (event) => {
    uiState.taskFilter = event.target.value;
    renderTasks();
  });

  dom.taskList.addEventListener("change", (event) => {
    const checkbox = event.target.closest("[data-task-toggle]");
    if (!checkbox) {
      return;
    }

    const taskId = checkbox.dataset.taskToggle;
    state.taskStatus[taskId] = checkbox.checked;
    saveState();
    renderApp();
  });

  dom.taskList.addEventListener("click", (event) => {
    const deleteButton = event.target.closest("[data-task-delete]");
    if (deleteButton) {
      const taskId = deleteButton.dataset.taskDelete;
      state.customTasks = state.customTasks.filter((task) => task.id !== taskId);
      delete state.taskStatus[taskId];
      saveState();
      renderApp();
    }
  });

  dom.resetBudget.addEventListener("click", () => {
    state.budgets = createBudgetPlan(state.profile.totalBudget || 180000);
    saveState();
    renderApp();
  });

  dom.budgetForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    const name = String(formData.get("name") || "").trim();
    const planned = toNumber(formData.get("planned"));
    const spent = toNumber(formData.get("spent"));

    if (!name || !planned) {
      return;
    }

    state.budgets.push({
      id: uid("budget"),
      name,
      planned,
      spent,
      note: "自定义预算项",
      removable: true,
    });

    event.currentTarget.reset();
    saveState();
    renderApp();
  });

  dom.budgetList.addEventListener("change", (event) => {
    const input = event.target.closest("[data-budget-id]");
    if (!input) {
      return;
    }

    const budgetItem = state.budgets.find((item) => item.id === input.dataset.budgetId);
    if (!budgetItem) {
      return;
    }

    if (input.dataset.field === "planned") {
      budgetItem.planned = toNumber(input.value);
    }

    if (input.dataset.field === "spent") {
      budgetItem.spent = toNumber(input.value);
    }

    saveState();
    renderApp();
  });

  dom.budgetList.addEventListener("click", (event) => {
    const button = event.target.closest("[data-budget-delete]");
    if (!button) {
      return;
    }

    state.budgets = state.budgets.filter((item) => item.id !== button.dataset.budgetDelete);
    saveState();
    renderApp();
  });

  dom.platformFilter.addEventListener("change", (event) => {
    uiState.platformFilter = event.target.value;
    renderMarketplace();
  });

  dom.categoryFilter.addEventListener("change", (event) => {
    uiState.categoryFilter = event.target.value;
    renderMarketplace();
  });

  dom.marketplaceGrid.addEventListener("click", (event) => {
    const button = event.target.closest("[data-product-action]");
    if (!button) {
      return;
    }

    const productId = button.dataset.productId;
    const action = button.dataset.productAction;

    if (action === "wishlist") {
      toggleArrayItem(state.productSelections.wishlist, productId);
    }

    if (action === "purchase") {
      toggleArrayItem(state.productSelections.purchased, productId);
    }

    saveState();
    renderMarketplace();
    renderInsights();
  });

  dom.postForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    const title = String(formData.get("title") || "").trim();
    const body = String(formData.get("body") || "").trim();

    if (!title || !body) {
      return;
    }

    state.posts.unshift({
      id: uid("post"),
      title,
      body,
      mood: String(formData.get("mood") || "轻盈"),
      visibility: String(formData.get("visibility") || "public"),
      tags: String(formData.get("tags") || "")
        .split(",")
        .map((tag) => tag.trim())
        .filter(Boolean),
      likes: 0,
      saves: 0,
      createdAt: toISODate(new Date()),
    });

    event.currentTarget.reset();
    saveState();
    renderApp();
  });

  dom.postGrid.addEventListener("click", (event) => {
    const button = event.target.closest("[data-post-action]");
    if (!button) {
      return;
    }

    const post = state.posts.find((item) => item.id === button.dataset.postId);
    if (!post) {
      return;
    }

    if (button.dataset.postAction === "like") {
      post.likes += 1;
    }

    if (button.dataset.postAction === "save") {
      post.saves += 1;
    }

    saveState();
    renderFeed();
    renderHero();
  });
}

function renderApp() {
  renderPlanner();
  renderHero();
  renderTimeline();
  renderTasks();
  renderBudget();
  renderMarketplace();
  renderFeed();
  renderInsights();
}

function renderPlanner() {
  dom.coupleNames.value = state.profile.coupleNames || "";
  dom.weddingDate.value = state.profile.weddingDate || "";
  dom.city.value = state.profile.city || "";
  dom.totalBudget.value = state.profile.totalBudget || "";
  dom.guestCount.value = state.profile.guestCount || "";
  dom.styleTags.value = state.profile.styleTags || "";
  dom.storyline.value = state.profile.storyline || "";
}

function renderHero() {
  const tasks = getAllTasks();
  const completedTasks = tasks.filter((task) => isTaskCompleted(task.id)).length;
  const completionRate = tasks.length ? Math.round((completedTasks / tasks.length) * 100) : 0;
  const publicPosts = state.posts.filter((post) => post.visibility === "public").length;
  const spent = state.budgets.reduce((sum, item) => sum + toNumber(item.spent), 0);
  const nextTask = getPendingTasks()[0];
  const daysToWedding = getDateDiffInDays(new Date(), parseDate(state.profile.weddingDate));

  dom.daysToWedding.textContent = Number.isFinite(daysToWedding)
    ? daysToWedding >= 0
      ? `${daysToWedding} 天`
      : `+${Math.abs(daysToWedding)} 天`
    : "-";
  dom.weddingPhase.textContent = getPhaseLabel(daysToWedding);
  dom.completionRate.textContent = `${completionRate}%`;
  dom.taskProgressNote.textContent = `${completedTasks} / ${tasks.length} 已完成`;
  dom.budgetUsage.textContent = formatCurrency(spent);
  dom.budgetNote.textContent = `总预算 ${formatCurrency(state.profile.totalBudget)}`;
  dom.postCount.textContent = String(state.posts.length);
  dom.publicPostNote.textContent = `${publicPosts} 篇公开笔记`;

  if (nextTask) {
    dom.nextFocusTitle.textContent = nextTask.title;
    dom.nextFocusText.textContent = `${formatDate(nextTask.dueDate)} 前建议推进，分类：${nextTask.category}。${nextTask.description}`;
  } else {
    dom.nextFocusTitle.textContent = "筹备节点推进顺畅";
    dom.nextFocusText.textContent = "当前系统任务已基本完成，可以把重点放在体验优化和婚礼当天的情绪准备上。";
  }
}

function renderTimeline() {
  const systemTasks = getSystemTasks();
  const pendingTaskIds = new Set(getPendingTasks().map((task) => task.id));

  dom.timelineGrid.innerHTML = STAGES.map((stage) => {
    const stageTasks = systemTasks.filter((task) => task.stage === stage.key);
    const total = stageTasks.length;
    const completed = stageTasks.filter((task) => isTaskCompleted(task.id)).length;
    const progress = total ? Math.round((completed / total) * 100) : 0;
    const nextTask = stageTasks.find((task) => pendingTaskIds.has(task.id));

    return `
      <article class="timeline-card ${nextTask ? "is-active" : ""}">
        <span class="stage-chip">${stage.window}</span>
        <div>
          <h3>${stage.label}</h3>
          <p>${stage.summary}</p>
        </div>
        <div class="timeline-meta">
          <span>${completed}/${total} 已完成</span>
          <span>${nextTask ? `下个节点 ${formatDate(nextTask.dueDate)}` : "阶段已完成"}</span>
        </div>
        <div class="progress-track">
          <span style="width: ${progress}%"></span>
        </div>
      </article>
    `;
  }).join("");
}

function renderTasks() {
  const allTasks = getAllTasks();
  const pendingTasks = allTasks.filter((task) => !isTaskCompleted(task.id));
  const overdueCount = pendingTasks.filter((task) => getTaskTone(task) === "overdue").length;
  const dueSoonCount = pendingTasks.filter((task) => getTaskTone(task) === "upcoming").length;

  dom.taskSummary.innerHTML = `
    <div class="summary-chip">
      <span class="pill">待办</span>
      <strong>${pendingTasks.length}</strong>
    </div>
    <div class="summary-chip">
      <span class="pill sage">14 天内</span>
      <strong>${dueSoonCount}</strong>
    </div>
    <div class="summary-chip">
      <span class="pill gold">逾期</span>
      <strong>${overdueCount}</strong>
    </div>
  `;

  const tasks = getFilteredTasks();
  if (!tasks.length) {
    dom.taskList.innerHTML = `<div class="empty-state">当前筛选条件下没有任务，试试切换筛选或新增一个自定义事项。</div>`;
    return;
  }

  dom.taskList.innerHTML = tasks.map((task) => {
    const completed = isTaskCompleted(task.id);
    const tone = completed ? "completed" : getTaskTone(task);
    const dueText = completed ? "已完成" : getTimingText(task);

    return `
      <article class="task-card ${tone}">
        <label class="task-check">
          <input type="checkbox" ${completed ? "checked" : ""} data-task-toggle="${task.id}" />
          <span></span>
        </label>
        <div>
          <div class="task-top">
            <div>
              <h3>${escapeHtml(task.title)}</h3>
              <div class="tag-row">
                <span class="pill">${escapeHtml(task.category)}</span>
                <span class="pill sage">${escapeHtml(task.priority)}</span>
                <span class="pill gold">${task.source === "custom" ? "自定义" : "系统生成"}</span>
              </div>
            </div>
          </div>
          <p>${escapeHtml(task.description)}</p>
          <div class="task-bottom">
            <span>${formatDate(task.dueDate)}</span>
            <span class="${tone === "overdue" ? "danger" : ""}">${dueText}</span>
            ${
              task.source === "custom"
                ? `<div class="task-actions"><button class="text-button" type="button" data-task-delete="${task.id}">删除</button></div>`
                : ""
            }
          </div>
        </div>
      </article>
    `;
  }).join("");
}

function renderBudget() {
  const totalBudget = toNumber(state.profile.totalBudget);
  const spent = state.budgets.reduce((sum, item) => sum + toNumber(item.spent), 0);
  const remaining = totalBudget - spent;
  const progress = totalBudget ? Math.min(100, Math.round((spent / totalBudget) * 100)) : 0;

  dom.budgetTotal.textContent = formatCurrency(totalBudget);
  dom.budgetSpent.textContent = formatCurrency(spent);
  dom.budgetRemaining.textContent = formatCurrency(remaining);
  dom.budgetProgressBar.style.width = `${Math.max(0, progress)}%`;

  dom.budgetList.innerHTML = state.budgets.map((item) => {
    const usedRate = item.planned ? Math.round((toNumber(item.spent) / toNumber(item.planned)) * 100) : 0;
    const safeUsedRate = Math.max(0, Math.min(100, usedRate));
    const delta = toNumber(item.planned) - toNumber(item.spent);

    return `
      <article class="budget-row">
        <div class="budget-row-title">
          <strong>${escapeHtml(item.name)}</strong>
          <small>${escapeHtml(item.note || "预算项")}</small>
          <div class="mini-progress"><span style="width: ${safeUsedRate}%"></span></div>
        </div>
        <label>
          计划
          <input type="number" min="0" step="100" value="${item.planned}" data-budget-id="${item.id}" data-field="planned" />
        </label>
        <label>
          已花
          <input type="number" min="0" step="100" value="${item.spent}" data-budget-id="${item.id}" data-field="spent" />
        </label>
        <div class="budget-side">
          <strong class="${delta < 0 ? "danger" : ""}">${formatCurrency(delta)}</strong>
          <small>${usedRate}% 已使用</small>
          ${item.removable ? `<button class="text-button" type="button" data-budget-delete="${item.id}">删除</button>` : ""}
        </div>
      </article>
    `;
  }).join("");
}

function renderMarketplace() {
  const products = getFilteredProducts();
  const wishlistCount = state.productSelections.wishlist.length;
  const purchasedCount = state.productSelections.purchased.length;

  dom.marketplaceSummary.innerHTML = `
    <div class="summary-chip">
      <span class="pill">采购清单</span>
      <strong>${wishlistCount}</strong>
    </div>
    <div class="summary-chip">
      <span class="pill sage">已购入</span>
      <strong>${purchasedCount}</strong>
    </div>
  `;

  if (!products.length) {
    dom.marketplaceGrid.innerHTML = `<div class="empty-state">没有匹配的采购项，试试切换平台或品类筛选。</div>`;
    return;
  }

  dom.marketplaceGrid.innerHTML = products.map((product) => {
    const isSaved = state.productSelections.wishlist.includes(product.id);
    const isPurchased = state.productSelections.purchased.includes(product.id);
    const gradient = getProductGradient(product.platform);

    return `
      <article class="market-card ${isSaved ? "is-saved" : ""}">
        <div class="market-cover" style="background: ${gradient};">
          <span class="platform-badge">${escapeHtml(product.platform)}</span>
          <span class="status-badge">${escapeHtml(product.stage)}</span>
        </div>
        <div class="market-body">
          <div class="market-header">
            <h3>${escapeHtml(product.title)}</h3>
            <strong>${formatCurrency(product.price)}</strong>
          </div>
          <p>${escapeHtml(product.description)}</p>
          <div class="tag-row">
            <span class="tag">${escapeHtml(product.category)}</span>
            ${product.tags.map((tag) => `<span class="tag">${escapeHtml(tag)}</span>`).join("")}
          </div>
          <div class="card-actions">
            <button type="button" data-product-action="wishlist" data-product-id="${product.id}">
              ${isSaved ? "已在采购清单" : "加入采购清单"}
            </button>
            <button type="button" data-product-action="purchase" data-product-id="${product.id}">
              ${isPurchased ? "已标记购入" : "标记已购"}
            </button>
            <a href="${product.url}" target="_blank" rel="noreferrer">查看平台</a>
          </div>
        </div>
      </article>
    `;
  }).join("");
}

function renderFeed() {
  const posts = [...state.posts].sort((left, right) => right.createdAt.localeCompare(left.createdAt));
  dom.postGrid.innerHTML = posts.map((post) => {
    const gradient = getMoodGradient(post.mood);
    const visibilityLabel = post.visibility === "public" ? "公开分享" : "私密记录";

    return `
      <article class="post-card">
        <div class="post-cover" style="background: ${gradient};">
          <span class="visibility-badge">${visibilityLabel}</span>
          <span class="status-badge">${escapeHtml(post.mood)}</span>
        </div>
        <div class="post-body">
          <div class="post-meta">
            <span>${formatDate(post.createdAt)}</span>
            <span>${post.visibility === "public" ? "社区可见" : "仅自己可见"}</span>
          </div>
          <div class="post-header">
            <h3>${escapeHtml(post.title)}</h3>
          </div>
          <p>${escapeHtml(post.body)}</p>
          <div class="tag-row">
            ${post.tags.map((tag) => `<span class="tag">${escapeHtml(tag)}</span>`).join("")}
          </div>
          <div class="post-actions">
            <button type="button" data-post-action="like" data-post-id="${post.id}">喜欢 ${post.likes}</button>
            <button type="button" data-post-action="save" data-post-id="${post.id}">收藏 ${post.saves}</button>
          </div>
        </div>
      </article>
    `;
  }).join("");
}

function renderInsights() {
  const pendingTasks = getPendingTasks();
  const overdueTasks = pendingTasks.filter((task) => getTaskTone(task) === "overdue");
  const dueSoonTasks = pendingTasks.filter((task) => getTaskTone(task) === "upcoming");
  const wishlistProducts = MARKET_PRODUCTS.filter((product) => state.productSelections.wishlist.includes(product.id));
  const recommendations = getRecommendedProducts().slice(0, 3);

  dom.insightList.innerHTML = [
    {
      title: pendingTasks[0] ? `下一件最值得推进的事：${pendingTasks[0].title}` : "系统任务已基本完成",
      text: pendingTasks[0]
        ? `${formatDate(pendingTasks[0].dueDate)} 前完成会更从容。你可以从相关预算、沟通人和采购清单一起推进。`
        : "可以开始重点沉淀分享内容，或者做婚礼后纪念和感谢回礼准备。",
    },
    {
      title: overdueTasks.length ? `有 ${overdueTasks.length} 项任务已逾期` : "当前没有逾期任务",
      text: overdueTasks.length
        ? "建议先把逾期项和 14 天内事项打包成一个周计划，避免临近婚期连锁压力。"
        : "节奏稳定，可以把精力放在内容细节和体验优化上。",
    },
    {
      title: wishlistProducts.length ? `采购清单里有 ${wishlistProducts.length} 项待决策` : "采购清单还很轻",
      text: wishlistProducts.length
        ? "优先比较退款政策、到货周期和是否支持批量补单，减少最后一周风险。"
        : "可以根据系统推荐补齐礼服、伴手礼和应急物资的采购动作。",
    },
    {
      title: dueSoonTasks.length ? `未来 14 天有 ${dueSoonTasks.length} 个关键节点` : "近期节点压力可控",
      text: dueSoonTasks.length
        ? "适合拉上另一半或家人一起开个 20 分钟对齐会，把执行人和截止日期拆清楚。"
        : "留出空间做内容记录和婚礼情绪准备，是很好的阶段。",
    },
  ].map((item) => {
    return `
      <article class="insight-item">
        <h3>${escapeHtml(item.title)}</h3>
        <p>${escapeHtml(item.text)}</p>
      </article>
    `;
  }).join("");

  if (!recommendations.length) {
    dom.shoppingBriefList.innerHTML = `<div class="empty-state">先设置婚礼信息后，这里会出现按阶段推荐的采购建议。</div>`;
    return;
  }

  dom.shoppingBriefList.innerHTML = recommendations.map((product) => {
    return `
      <article class="shopping-item">
        <h3>${escapeHtml(product.title)}</h3>
        <p>${escapeHtml(product.description)}</p>
      </article>
    `;
  }).join("");
}

function getSystemTasks() {
  return TASK_TEMPLATES.map((task) => {
    const weddingDate = parseDate(state.profile.weddingDate);
    const dueDate = addDays(weddingDate, task.offsetDays);

    return {
      ...task,
      id: `sys-${task.id}`,
      dueDate: toISODate(dueDate),
      source: "system",
    };
  }).sort((left, right) => left.dueDate.localeCompare(right.dueDate));
}

function getAllTasks() {
  return [...getSystemTasks(), ...state.customTasks].sort((left, right) => left.dueDate.localeCompare(right.dueDate));
}

function getPendingTasks() {
  return getAllTasks().filter((task) => !isTaskCompleted(task.id));
}

function getFilteredTasks() {
  const tasks = getAllTasks();
  switch (uiState.taskFilter) {
    case "pending":
      return tasks.filter((task) => !isTaskCompleted(task.id));
    case "upcoming":
      return tasks.filter((task) => !isTaskCompleted(task.id) && getTaskTone(task) === "upcoming");
    case "overdue":
      return tasks.filter((task) => !isTaskCompleted(task.id) && getTaskTone(task) === "overdue");
    case "completed":
      return tasks.filter((task) => isTaskCompleted(task.id));
    default:
      return tasks;
  }
}

function getFilteredProducts() {
  const recommendedIds = new Set(getRecommendedProducts().map((item) => item.id));
  return [...MARKET_PRODUCTS]
    .filter((product) => uiState.platformFilter === "all" || product.platform === uiState.platformFilter)
    .filter((product) => uiState.categoryFilter === "all" || product.category === uiState.categoryFilter)
    .sort((left, right) => {
      const leftScore = recommendedIds.has(left.id) ? 1 : 0;
      const rightScore = recommendedIds.has(right.id) ? 1 : 0;
      return rightScore - leftScore;
    });
}

function getRecommendedProducts() {
  const pendingCategories = new Set(getPendingTasks().slice(0, 6).map((task) => task.category));
  const matched = MARKET_PRODUCTS.filter((product) => product.matches.some((match) => pendingCategories.has(match)));
  return matched.length ? matched : MARKET_PRODUCTS.slice(0, 4);
}

function isTaskCompleted(taskId) {
  return Boolean(state.taskStatus[taskId]);
}

function getTaskTone(task) {
  const dueDiff = getDateDiffInDays(new Date(), parseDate(task.dueDate));
  if (dueDiff < 0) {
    return "overdue";
  }
  if (dueDiff <= 14) {
    return "upcoming";
  }
  return "steady";
}

function getTimingText(task) {
  const dueDiff = getDateDiffInDays(new Date(), parseDate(task.dueDate));
  if (dueDiff < 0) {
    return `已逾期 ${Math.abs(dueDiff)} 天`;
  }
  if (dueDiff === 0) {
    return "今天截止";
  }
  if (dueDiff <= 14) {
    return `${dueDiff} 天后截止`;
  }
  return "按计划推进中";
}

function getPhaseLabel(daysToWedding) {
  if (!Number.isFinite(daysToWedding)) {
    return "待设置婚期";
  }
  if (daysToWedding > 240) {
    return "愿景启动期";
  }
  if (daysToWedding > 120) {
    return "资源锁定期";
  }
  if (daysToWedding > 45) {
    return "内容定型期";
  }
  if (daysToWedding >= 0) {
    return "婚礼冲刺期";
  }
  return "婚礼已完成";
}

function getMoodGradient(mood) {
  const palette = {
    轻盈: "linear-gradient(135deg, rgba(255, 227, 214, 0.95), rgba(252, 244, 232, 0.98))",
    雀跃: "linear-gradient(135deg, rgba(205, 123, 98, 0.88), rgba(240, 192, 126, 0.9))",
    治愈: "linear-gradient(135deg, rgba(168, 185, 153, 0.9), rgba(238, 244, 233, 0.95))",
    克制: "linear-gradient(135deg, rgba(224, 214, 202, 0.96), rgba(250, 245, 239, 0.98))",
  };
  return palette[mood] || palette["轻盈"];
}

function getProductGradient(platform) {
  const palette = {
    淘宝: "linear-gradient(135deg, rgba(255, 205, 158, 0.95), rgba(255, 242, 220, 0.95))",
    天猫: "linear-gradient(135deg, rgba(216, 147, 127, 0.95), rgba(247, 221, 214, 0.98))",
    京东: "linear-gradient(135deg, rgba(224, 120, 112, 0.92), rgba(247, 211, 205, 0.98))",
    1688: "linear-gradient(135deg, rgba(235, 187, 133, 0.92), rgba(249, 235, 214, 0.98))",
    小红书: "linear-gradient(135deg, rgba(222, 170, 178, 0.94), rgba(249, 231, 233, 0.98))",
  };
  return palette[platform] || palette["淘宝"];
}

function toggleArrayItem(items, value) {
  const index = items.indexOf(value);
  if (index >= 0) {
    items.splice(index, 1);
  } else {
    items.push(value);
  }
}

function addDays(date, offsetDays) {
  const next = new Date(date);
  next.setDate(next.getDate() + offsetDays);
  return next;
}

function parseDate(value) {
  if (!value) {
    return new Date();
  }
  const [year, month, day] = value.split("-").map(Number);
  return new Date(year, month - 1, day);
}

function getDefaultWeddingDate() {
  const date = new Date();
  date.setMonth(date.getMonth() + 8);
  date.setDate(Math.min(date.getDate(), 18));
  return toISODate(date);
}

function getDateDiffInDays(fromDate, toDate) {
  if (!(fromDate instanceof Date) || !(toDate instanceof Date)) {
    return Number.NaN;
  }
  const start = new Date(fromDate.getFullYear(), fromDate.getMonth(), fromDate.getDate());
  const end = new Date(toDate.getFullYear(), toDate.getMonth(), toDate.getDate());
  return Math.round((end - start) / 86400000);
}

function toISODate(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function formatDate(value) {
  const date = parseDate(value);
  return new Intl.DateTimeFormat("zh-CN", {
    month: "short",
    day: "numeric",
  }).format(date);
}

function formatCurrency(value) {
  return new Intl.NumberFormat("zh-CN", {
    style: "currency",
    currency: "CNY",
    maximumFractionDigits: value % 1 === 0 ? 0 : 2,
  }).format(toNumber(value));
}

function toNumber(value) {
  const number = Number(value);
  return Number.isFinite(number) ? number : 0;
}

function uid(prefix) {
  return `${prefix}-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

function slugify(value) {
  return String(value)
    .trim()
    .toLowerCase()
    .replace(/\s+/g, "-");
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}
