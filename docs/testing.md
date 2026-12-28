# ArenaHelper 进场测试清单

安装：把 `ArenaHelper` 文件夹拷到 `_retail_/Interface/AddOns/`。关掉 BetterBlizzPlates、MiniAuras、SweepyBoop、PVP_Sound。

命令：
- `/ah` 打开设置
- `/ah debug` 开日志，`/ah debug off` 关
- `/ah dump` 把当前姓名板状态写进日志
- `/ah cpu` 列出各插件 CPU 占用
- `/ah test` 测试模式（假图标，用来调位置）
- `/ah clearlog`（或 `/ah clear`）清空日志
- `/ah help` 列出所有命令

测完 `/reload`，把 `WTF/Account/<账号>/SavedVariables/ArenaHelper.lua` 发过来，有报错就贴 BugSack。

## 场外（木桩 / 主城）
- [ ] 加载无报错，`/ah` 菜单能打开，开关和滑条能用
- [ ] 敌方姓名板：经典材质、血条高度、血量数字、职业图标、目标箭头
- [ ] 友方只显示绿色名字和职业图标
- [ ] 团队框架 HoT 有倒计时数字（模式：暴雪原生）；不行就切到"自绘"
- [ ] 缺少本职业 buff 的队友框体右上角有灰色图标

## 场内
- [ ] 敌方名字换成"专精 + 编号"（日志里有 `arena match`）
- [ ] 大图标：右边被控 / 缴械，左边防御 / 爆发
- [ ] 递减图标出现在敌方血条下方，**沉默**也有（日志里有 `dr arena`）
- [ ] 灵能魔紫色 + 图标、电能图腾橙色、根基显示自身 buff 图标
- [ ] DK 召唤物、术士恶魔不显示，猎人宝宝显示
- [ ] 治疗被控：中央图标 + 文字 + 夏一可语音
- [ ] 君王之灾 / 巨人打击 / 佯攻 / 时光倒流结束 语音
- [ ] 敌方生命绽放图标是否出现（日志 `lifebloom secrecy`）
- [ ] 头像上的被控 / 防御
- [ ] sArena 旁的敌方爆发图标
- [ ] `/ah cpu` 对比整合前的卡顿
