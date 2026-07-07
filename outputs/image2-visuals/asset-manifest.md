# IMAGE2 视觉资产清单

项目：元素方块世界：宸宸的 118 元素探险  
日期：2026-07-07  
用途：Godot voxel 化学启蒙游戏第一批 UI/视觉方向稿

## 01-main-game-hud.png

用途：主游戏 HUD 和第一人称/第三人称探索界面视觉方向。

未来 Godot 对应：

- 主场景 `WorldExploration`
- 底部快捷栏组件
- 宸宸任务卡组件
- 右侧元素观察面板
- 118 元素进度入口

保留重点：

- 方块沙盒探索感
- 原创 voxel 世界，不复制 Minecraft
- 同屏显示任务、元素观察、快捷栏和进度
- 触屏友好的上一步、下一步、选择关卡、清空重玩入口

## 02-periodic-table-map.png

用途：118 元素周期表地图界面。

未来 Godot 对应：

- `PeriodicTableMap` 场景
- 118 个元素格子数据绑定
- 分类筛选、族/周期筛选、安全观察筛选
- 已发现、已合成、已用于机关、已安全观察进度统计

保留重点：

- 118 个元素全部可见
- 元素分类颜色清晰
- 锁定/解锁状态明显
- 宸宸记录员角色存在，但不遮挡周期表

## 03-element-detail-card.png

用途：单个元素详情卡模板，以 Fe 铁为示例。

未来 Godot 对应：

- `ElementDetailPanel`
- 元素方块 3D 预览
- 元素事实区：符号、中文名、原子序数、族、周期、分类、用途、安全级别
- 宸宸证据提示区
- 小周期表定位器

保留重点：

- 能套用到 118 个元素
- 明确区分真实科学和教学近似
- 不把答案直接暴露给孩子，保留证据提示

## 04-element-workshop.png

用途：元素工坊、合成台、熔炉、机关台综合界面。

未来 Godot 对应：

- `ElementWorkshop`
- 合成台 `CraftingStation`
- 熔炉 `HeatingFurnace`
- 机关台 `MechanismBench`
- 组合前后性质比较面板

保留重点：

- 用动作展示化学：观察、组合、比较、解释
- 示例方向：Na + Cl 形成盐晶块，Fe + O 形成铁锈块，Si 材料形成玻璃块，Cu 线路形成导电机关
- 游戏里要标注这些是教学近似，不是现实实验操作指南

## 05-chenchen-reward-mission.png

用途：宸宸任务、线索、奖励、安全提醒和学习日志界面。

未来 Godot 对应：

- `ChenchenMissionPanel`
- `RewardBadgeShelf`
- `LearningLog`
- `SafetyReminder`
- 118 元素进度汇总

保留重点：

- 宸宸是陪伴者、记录员、提示者和奖励发布者
- 宸宸不是真实化学元素
- 线索只引导观察，不直接泄露答案
- 有毒、腐蚀性、放射性元素进入安全观察流程

## 版权与风格边界

这些图可以使用“方块沙盒”的通用玩法语言：方块、采集、快捷栏、工作台、地图、矿区、建造、机关。

后续实现时必须避免：

- Minecraft 标志、名称、角色、怪物、材质和 UI 布局的直接复制
- 使用 Steve、Alex、Creeper 等受保护形象
- 复刻 Minecraft 的物品图标、工作台纹理、背包样式或字体风格
- 把危险化学或放射性元素设计成现实可模仿操作

## 下一步建议

1. 从 `01-main-game-hud.png` 提取 Godot 主 HUD 布局。
2. 基于 `02-periodic-table-map.png` 建立 118 元素数据表和分类颜色系统。
3. 用 `03-element-detail-card.png` 设计可复用元素详情组件。
4. 用 `04-element-workshop.png` 设计第一批 8-10 个教学近似合成/机关任务。
5. 用 `05-chenchen-reward-mission.png` 固定宸宸任务、线索和奖励文案体系。
