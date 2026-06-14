# iOS 开发说明

当前目录包含喜筹的 iOS SwiftUI 源码骨架，优先面向 iPhone 端体验设计。

## 当前内容

- `XichouApp/App`：应用入口和 Tab 导航
- `XichouApp/Features/Home`：首页 / AI 总控台
- `XichouApp/Features/AICreate`：AI 创建婚礼计划
- `XichouApp/Features/Plan`：婚礼计划工作台
- `XichouApp/Features/Budget`：预算中心与采购工作台
- `XichouApp/Features/Almanac`：黄历与八字择日页
- `XichouApp/Features/Community`：社区与模板模块
- `XichouApp/Features/Profile`：我的页面
- `XichouApp/Models`：核心数据模型
- `XichouApp/Networking`：API Client、DTO 与接口解码
- `XichouApp/Support`：AppModel、Repository、Store 状态编排
- `XichouApp/PreviewData`：仅供 SwiftUI 预览使用的数据
- `XichouApp/Shared`：设计系统和通用视图

## 说明

当前目录已经补充了 `XcodeGen` 工程配置和可生成的 Xcode 工程：

- `project.yml`
- `XichouApp.xcodeproj`

## 当前验证结果

- `xcodegen generate` 已通过
- `xcodebuild -list -project XichouApp.xcodeproj` 已通过
- Swift 源码 `typecheck` 已通过
- 2026-04-17 本机 `xcodebuild` 暂时无法识别可用 destination，提示需要安装 iOS 26.4 平台；已改用 `swiftc -typecheck` 验证 Swift 源码通过

## 当前已接入的交互链路

- 首页支持 AI 创建计划、语音生成、文件生成、预算中心跳转和黄历择日弹层
- 首页新增端到端路径引导，串起 AI 生成、计划执行、预算采购和社区复盘
- AI 创建计划支持生成草案预览，展示阶段、任务、预算和风险提示后再应用；应用后会生成新的阶段、任务、预算分类和采购清单
- 所有主滚动页面支持下拉刷新
- 社区支持动态 / 计划 / 经验 / 问答 Feed、发布入口、AI 润色发布弹层和互动按钮
- 社区帖子支持点赞、评论计数、收藏和加入计划灵感，并写入本地快照
- 社区模板支持 `Fork -> 生成我的计划 -> 自动切到计划页`
- 择日页支持录入双方生辰、选择公历 / 农历、输入现实约束，并把候选婚期直接应用到当前计划
- 计划页支持直接修改任务状态、查看任务详情、查看子清单和 AI 深拆建议，任务完成后可记录或发布到社区
- 记录与文件区支持把复盘一键发布到社区，或加入当前计划灵感
- 预算中心支持采购状态更新、预算风险提示、平台入口和预算方案 Fork 弹层
- 全局 AI 操作提示会自动收起，减少旧状态干扰
- 运行时默认只展示真实接口数据，不再自动回退到样例数据
- 我的页支持清理本地缓存快照，避免设备残留旧界面状态

## 实时接口配置

运行时默认连接本地真实接口。若需要覆盖接口地址，在运行 Scheme 的环境变量里增加：

```bash
XICHOU_API_BASE_URL=https://your-api-host.com
```

命令行示例：

```bash
XICHOU_API_BASE_URL=https://your-api-host.com \
xcodebuild -project XichouApp.xcodeproj -scheme XichouApp -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

当前已预留的接口入口：

- `GET /api/v1/mobile/bootstrap`
- `PATCH /api/v1/plans/:planId/tasks/:taskId/status`
- `PATCH /api/v1/plans/:planId/purchase-items/:purchaseItemId/status`
- `PATCH /api/v1/plans/:planId`
- `POST /api/v1/templates/:templateId/fork`

其中：

- `bootstrap` 返回首页、计划、预算、社区、择日和我的页面需要的首屏聚合数据
- `PATCH /plans/:planId` 当前在 iOS 端用于更新婚期
- 写接口都已经在 iOS 端接成真实请求，失败会自动回滚本地 UI 状态

## 建议下一步

1. 接真实后端 `bootstrap` 接口，先完成首屏联调
2. 对齐 `任务状态更新 / 采购状态更新 / 模板 Fork / 婚期更新` 的返回约定
3. 接入登录态和用户计划 ID，替换现在的单计划上下文
4. 让 Fork 和婚期更新返回最新计划快照，减少前端推导逻辑
