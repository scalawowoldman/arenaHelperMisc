# ArenaHelper 需求文档（v2）

最终插件组合：**ArenaHelper + FrameSort + sArena + Shackled + AsIntendedCDs + myDRs**。
被替换：BetterBlizzPlates、MiniAuras、SweepyBoop、PVP_Sound。

## 0. 技术前提（Midnight 12.x）

- 不在 Lua 读 aura 数据。所有图标统一用 Blizzard `AuraContainer`（`CustomAuraContainerTemplate`），靠分类 flag 过滤：`CROWD_CONTROL` / `BIG_DEFENSIVE` / `EXTERNAL_DEFENSIVE` / `IMPORTANT` / 可驱散。
- `includeSpellIDs` 只对「友方 buff」和「敌方 debuff」生效，敌方身上的 buff 不能按技能 ID 过滤。
- 语音统一用 `C_UnitAuras.AddAuraSound`，可以指定任意 unit 和 spellID。只在进场时注册。
- 递减：寄生在 Blizzard `SpellDiminishStatusTray` 上（CVar `spellDiminishPVPEnemiesEnabled`）。
- 姓名板和 arena1-3 的对应：用 `UnitName`+realm 匹配，每局缓存一次。
- 竞技场内不能改样式。改设置后出战斗或 `/reload` 生效。
- 不使用任何破解 secret value 的侧信道（StatusBar / IsMouseOver 解码），这类功能继续交给 Shackled 和 AsIntendedCDs。
- 不复制别人的代码，只参考用到的 Blizzard API。PVP_Sound 的 ogg 素材只供自用，插件不公开发布。

## 1. 姓名板 —— 敌方

默认值取自你当前 BBP、MiniAuras、SweepyBoop 的实际设置。

| # | 功能 | 默认值 | 来源 |
|---|---|---|---|
| E1 | 基础外观：经典材质 `UI-TargetingFrame-BarFill`，职业色血条和名字，去掉服务器名，字体 ARKai_T 9 号 | 宽 172，血条高 10.8；缩放 CVar 沿用（横 1.4 / 纵 2.7，选中 1.87，最小/最大 1.29） | BBP |
| E2 | 竞技场里把名字换成「专精 + 编号」 | 编号缩放 1.9，专精缩写 | BBP（mode 5） |
| E3 | 职业图标，放在头顶 | 缩放 1.0 | BBP |
| E4 | 目标指示 Checkered，显示目标的目标名字 | 缩放 1.46 | BBP |
| E5 | 血量数字（单位为百万，粗描边） | — | BBP |
| E6 | 施法条：保留原生样式，隐藏施法文字 | 高 8 | BBP |
| E7 | **大图标一行：被控 / 大防御 / 外部减伤 / 重要爆发**，带驱散类型颜色和高亮 | 尺寸 39，最多 5 个 | SweepyBoop BigDebuffs 和 MiniAuras Bar1 **之前两个都开着，属于重复**，合并成一个 |
| E8 | **递减（含沉默）** | 新功能 | — |
| E9 | 敌方 NPC 的 debuff 行：小于 1 分钟，CC 和重要 buff 放大，时间变色 | 最多 12 个，每行 5 个 | BBP |
| E10 | 图腾指示：图标、冷却转圈、名字和血条变色。**图腾和灵能魔保持正常大小，点击区域不缩** | 缩放 1.25 | BBP（修复 small pets） |
| E11 | 小宠物缩小（只缩真正的宠物，**不缩图腾和召唤物**） | — | BBP |
| E12 | 敌方生命绽放：语音提示 + 实验（见 §4） | — | 新功能 |

## 2. 姓名板 —— 友方

| # | 功能 | 默认值 | 来源 |
|---|---|---|---|
| F1 | 只显示名字，不显示血条。名字绿色，显示公会名 | — | BBP |
| F2 | 职业图标（**保留点击区域**） | 缩放 1.27 | SweepyBoop |
| F3 | 友方被控图标 | 尺寸 33，最多 4 个 | MiniAuras Bar1 |
| F4 | 隐藏友方 NPC、宠物、图腾 | — | BBP CVar |

## 3. 非姓名板功能（替换后必须接过来的）

| # | 功能 | 默认值 |
|---|---|---|
| N1 | **治疗被控**（只看自己队的治疗）：屏幕中央大图标 + 文字 + 语音 | 图标 45，CENTER Y -200，语音**夏一可 1.5x**。之前 SweepyBoop、MiniAuras、PVP_Sound **三个同时在播**，合并成一个 |
| N2 | **语音播报**：君王之灾、巨人打击 / 战争践踏者（落到己方身上时）；敌方佯攻；敌方时光倒流结束（你在 PVP_Sound 自定义过） | 只开这几条，其他全部关 |
| N3 | **团队框架 HoT 倒计时**：方案 A 打开 Blizzard 原生 buff 图标的倒计时数字；不行就用方案 B，自己画一组 `HELPFUL\|PLAYER` 的完整小德 HoT 列表 | — |
| N4 | `/ah cpu`：列出所有插件的 CPU 占用 | — |

## 4. 生命绽放（E12）

1. 语音：用 `AddAuraSound` 监听 arena1-3 身上的 33763，确定可行。
2. 实验：如果 `C_Secrets.GetSpellAuraSecrecy(33763)` 返回 NeverSecret，就能单独显示图标。
3. 保底：增加一行"可驱散的魔法 buff"。

## 5. 其他功能（已确认）

要：
- **缺失职业 buff 提示**（友方 buff，可以按 ID 过滤）
- **头像上的被控和防御图标**：玩家、目标、焦点、宠物
- **个人 buff 提示**：预知 377362、无效化护罩 378464、能量灌注 10060，播放气泡音（用 PVP_Sound 的 PS_Pop.ogg）
- **sArena 竞技场框体上的敌方爆发图标**（`HELPFUL|IMPORTANT`，和姓名板 E7 用的是同一个分类；姓名板在屏幕外时也能看到）

不要：宠物被控、敌方饰品、屏幕中央图标条、团队框架队友饰品。
团队框架上的被控、防御、驱散图标先试暴雪原生显示。
打断追踪：**要**，覆盖敌方和友方打断（参考 MiniAuras Kick Tracker，用 UNIT_SPELLCAST_* 事件，放在 P3）。

## 5.1 姓名板显示白名单（敌方非玩家单位）

只显示：图腾（**治疗之泉图腾除外**）、灵能魔、猎人主宠。其他全部隐藏（尤其 DK 的各种召唤物）。

实现思路（GUID 和 NPC ID 在场内是 secret）：
1. CVar 层：只开 `nameplateShowEnemyPets` 和 `nameplateShowEnemyTotems`，关掉 Guardians、Minions、Minus。被 CVar 关掉的姓名板根本不会生成，开销为零，也点不到。
2. 宠物：`UnitIsOtherPlayersPet` 加 `UnitCreatureType == 野兽`，判断为猎人宠物。术士恶魔和 DK 食尸鬼都是非野兽，直接隐藏。
3. 治疗之泉图腾：用 `UnitName` 匹配本地化名字，匹配到就隐藏。
4. 灵能魔：要进场确认它属于哪个 CVar 类别，如果被关掉了，就改用"正在引导的召唤物"判断。

场内要验证：`UnitCreatureType` 和图腾 `UnitName` 在场内是不是 secret；灵能魔属于哪个类别。

## 6. 性能原则

- 姓名板只有一个入口（`NAME_PLATE_UNIT_ADDED/REMOVED`），容器从对象池取，在读条时预先建好。
- 不用 OnUpdate，不 hook 施法条。事件一律用 `RegisterUnitEvent`。
- 关闭的功能不创建任何对象，也不注册事件。

## 7. 设置菜单

- 用暴雪原生的 Settings 面板（`/ah` 打开），每个功能一个开关，常用的尺寸、位置也在里面调。
- 语音包可以选（夏一可 / 晓晓 / 英语女声，各有 1x / 1.25x / 1.5x），每条播报可以单独开关。

## 8. 调试 / 测试

- `/ah debug on`：关键事件写进 SavedVariables `ArenaHelperDB.log`，`/reload` 后把文件发过来。
- BugSack 抓报错。`/ah test` 只用来调布局。
- 分阶段：P1 = 敌方 + 友方姓名板（E1-E11, F1-F4）；P2 = N1、N2、E8 递减、N3；P3 = E12 实验 + §5 里勾选的功能。
