export function generatePlanDraft({ prompt, sourceLabel }) {
  const normalizedPrompt = (prompt ?? "").trim();
  const city = detectCity(normalizedPrompt);
  const guestCount = detectGuestCount(normalizedPrompt);
  const budgetTotal = detectBudgetTotal(normalizedPrompt);
  const theme = detectTheme(normalizedPrompt);
  const stageBlueprints = buildStageBlueprints();
  const purchaseBlueprints = buildPurchaseBlueprints(guestCount);

  const draft = {
    prompt: normalizedPrompt,
    source_label: sourceLabel,
    city,
    guest_count: guestCount,
    budget_total: budgetTotal,
    theme,
    title: city === "待设置" ? "我的婚礼计划" : `${city}婚礼计划`,
    stage_count: stageBlueprints.length,
    task_count: stageBlueprints.reduce((sum, stage) => sum + stage.tasks.length, 0),
    budget_text: formatBudgetText(budgetTotal),
    stages: stageBlueprints.map((stage) => stage.title),
    risks: buildRiskNotes({ city, sourceLabel, prompt: normalizedPrompt }),
    budget_categories: buildBudgetCategories(budgetTotal),
    stage_blueprints: stageBlueprints,
    purchase_blueprints: purchaseBlueprints
  };

  return draft;
}

function buildStageBlueprints() {
  return [
    {
      title: "择日定档",
      summary: "先锁定婚期与核心约束，再倒排整个筹备路径。",
      status: "inProgress",
      tasks: [
        task("整理双方婚期偏好", "把周末偏好、长辈意见和酒店档期先统一出来。", "high", ["确认日期范围", "记录家人限制"]),
        task("筛选 3 个候选婚期", "结合黄历和现实档期做第一轮筛选。", "high", ["生成候选日期", "对比酒店档期"]),
        task("确认主婚期", "主婚期一旦确认，后续场地和团队才能开始锁档。", "urgent", ["和家人确认", "同步更新计划"])
      ]
    },
    {
      title: "场地与团队",
      summary: "围绕风格和预算筛选场地、策划与影像团队。",
      status: "notStarted",
      tasks: [
        task("筛选 3 家场地", "重点看档期、雨备方案、餐标和交通。", "urgent", ["问档期", "问餐标", "问雨备"]),
        task("确认摄影摄像套餐", "优先锁定你们喜欢的影像风格。", "high", ["看案例", "问交付周期"]),
        task("联系策划或统筹", "把执行边界和物料范围问清楚。", "high", ["确认档期", "确认服务边界"])
      ]
    },
    {
      title: "礼服与影像",
      summary: "试纱、婚纱照和妆造灵感同步推进。",
      status: "notStarted",
      tasks: [
        task("确定礼服方向", "先决定草坪、酒店还是轻仪式风格的穿着路线。", "normal", ["收藏灵感", "预约试纱"]),
        task("安排婚纱照拍摄", "将拍摄档期和后期交付时间提前锁定。", "normal", ["定风格", "确定拍摄日期"]),
        task("确认婚礼妆造", "尽量和当天影像风格保持统一。", "normal", ["试妆", "确认妆发节奏"])
      ]
    },
    {
      title: "宾客与纸品",
      summary: "把邀请、纸品和宾客体验集中收口。",
      status: "notStarted",
      tasks: [
        task("整理宾客名单", "先出核心宾客版本，再做长辈确认版。", "normal", ["初稿", "双方确认"]),
        task("确认请柬与席位卡", "视觉上尽量和婚礼整体风格统一。", "normal", ["文案", "设计", "打样"]),
        task("准备流程相关纸品", "誓言卡、桌卡、迎宾牌建议一起推进。", "low", ["列出物料清单", "安排打印"])
      ]
    },
    {
      title: "婚礼冲刺",
      summary: "婚礼前一周完成彩排、付款和当天执行流确认。",
      status: "notStarted",
      tasks: [
        task("确认最终流程单", "主持、摄影、策划和家人都需要拿到统一版本。", "urgent", ["统一时间轴", "确认责任人"]),
        task("准备婚礼应急物资", "提前一周整理，避免临时补买。", "high", ["应急包", "备用鞋", "针线包"]),
        task("完成婚礼彩排", "把关键环节和站位走一遍。", "urgent", ["流程彩排", "确认音乐"])
      ]
    }
  ];
}

function buildBudgetCategories(totalBudget) {
  return [
    budget("场地", totalBudget * 0.42, "sage", "酒店、草坪、餐标和雨备空间。"),
    budget("摄影摄像", totalBudget * 0.14, "amber", "双机位、快剪和精修交付。"),
    budget("礼服", totalBudget * 0.12, "rose", "主纱、敬酒服、婚鞋和配饰。"),
    budget("花艺布置", totalBudget * 0.20, "ivory", "仪式区、迎宾区、桌花和灯光。"),
    budget("伴手礼", totalBudget * 0.12, "gold", "喜糖、纸品、伴手礼和应急物料。")
  ];
}

function buildPurchaseBlueprints(guestCount) {
  return [
    purchase("喜糖礼盒", "伴手礼", "notStarted", guestCount, 18, "天猫", "先收藏 3 个候选款式再比价。", "伴手礼"),
    purchase("婚鞋", "礼服", "researching", 1, 1500, "小红书种草", "草坪婚礼优先舒适和稳定。", "礼服"),
    purchase("誓言卡", "纸品", "notStarted", 2, 48, "淘宝", "和请柬视觉保持一致。", "伴手礼"),
    purchase("婚礼应急包", "婚礼物资", "readyToBuy", 1, 320, "京东", "婚礼前一个月完成采购。", "花艺布置")
  ];
}

function buildRiskNotes({ city, sourceLabel, prompt }) {
  const notes = [];
  if (sourceLabel === "表单输入") {
    notes.push("输入信息比较完整，可以直接生成阶段和预算结构。");
  } else if (sourceLabel === "语音导入") {
    notes.push("语音需求已整理为任务，建议再补充预算上限。");
  } else {
    notes.push("文件需求已提炼成计划，建议重点核对服务边界和报价项。");
  }

  if (city === "上海") {
    notes.push("上海热门档期竞争高，场地和摄影建议优先锁定。");
  } else if (city === "杭州") {
    notes.push("杭州旺季周末档期紧张，建议同步确认酒店和住宿交通。");
  } else {
    notes.push("城市档期和交通条件需要在场地阶段补充确认。");
  }

  if (prompt.includes("户外") || prompt.includes("草坪")) {
    notes.push("户外婚礼需要同时准备雨备方案和防风物料。");
  } else {
    notes.push("采购项会先进入预算中心，不会自动下单。");
  }

  return notes;
}

function detectCity(prompt) {
  if (prompt.includes("上海")) {
    return "上海";
  }
  if (prompt.includes("杭州")) {
    return "杭州";
  }
  if (prompt.includes("北京")) {
    return "北京";
  }
  if (prompt.includes("深圳")) {
    return "深圳";
  }
  return "待设置";
}

function detectGuestCount(prompt) {
  const match = prompt.match(/(\d{2,3})\s*人/);
  if (match) {
    return Number(match[1]);
  }
  if (prompt.includes("小型")) {
    return 60;
  }
  return 100;
}

function detectBudgetTotal(prompt) {
  const wanMatch = prompt.match(/(\d{1,3}(?:\.\d+)?)\s*万/);
  if (wanMatch) {
    return Math.round(Number(wanMatch[1]) * 10000);
  }

  const qianMatch = prompt.match(/(\d{3,6})\s*元/);
  if (qianMatch) {
    return Number(qianMatch[1]);
  }

  return 150000;
}

function detectTheme(prompt) {
  if (prompt.includes("草坪") || prompt.includes("户外")) {
    return "草坪 / 电影感";
  }
  if (prompt.includes("极简")) {
    return "极简 / 现代";
  }
  if (prompt.includes("酒店")) {
    return "酒店 / 仪式感";
  }
  return "婚礼风格待细化";
}

function formatBudgetText(totalBudget) {
  const wan = totalBudget / 10000;
  if (Number.isInteger(wan)) {
    return `约 ¥${wan}0k`;
  }
  return `约 ¥${wan.toFixed(1)}万`;
}

function task(title, detail, priority, checklist) {
  return {
    title,
    detail,
    priority,
    checklist
  };
}

function budget(name, plannedAmount, accentToken, notes) {
  return {
    name,
    planned_amount: Math.round(plannedAmount),
    spent_amount: 0,
    currency_code: "CNY",
    accent_token: accentToken,
    notes
  };
}

function purchase(title, categoryName, status, quantity, unitPrice, platformName, notes, linkedBudgetCategoryName) {
  return {
    title,
    category_name: categoryName,
    status,
    quantity,
    unit_price: unitPrice,
    platform_name: platformName,
    notes,
    linked_budget_category_name: linkedBudgetCategoryName
  };
}
