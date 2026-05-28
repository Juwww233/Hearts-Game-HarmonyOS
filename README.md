# 红心大战 (Hearts Classic) — 鸿蒙版

基于 HarmonyOS ArkTS 开发的经典四人纸牌游戏「红心大战」，包含完整游戏逻辑、智能 AI 对手、PCM 合成音效系统与可配置的游戏设置。

---

## 目录

- [技术栈](#技术栈)
- [游戏规则](#游戏规则)
- [项目结构](#项目结构)
- [功能清单](#功能清单)
- [页面导航](#页面导航)
- [核心模块](#核心模块)
  - [数据模型层](#数据模型层)
  - [游戏逻辑层](#游戏逻辑层)
  - [AI 策略](#ai-策略)
  - [音效系统](#音效系统)
  - [UI 组件层](#ui-组件层)
- [应用设置](#应用设置)
- [配置与权限](#配置与权限)
- [运行指南](#运行指南)
- [音效资源](#音效资源)
- [文件清单](#文件清单)

---

## 技术栈

| 类别 | 技术 |
|------|------|
| 开发框架 | HarmonyOS SDK 4.x |
| 开发语言 | ArkTS (TypeScript 严格模式) |
| UI 框架 | ArkUI 声明式 UI |
| 音频引擎 | `@ohos.multimedia.audio` + PCM 合成 |
| 媒体播放 | `@ohos.multimedia.media` AVPlayer |
| 触觉反馈 | `@ohos.vibrator` |
| 构建工具 | hvigor |
| 开发工具 | DevEco Studio 4.0+ |

---

## 游戏规则

### 基本设定

- **人数**：4 人（1 名人类玩家 + 3 名 AI）
- **牌数**：标准 52 张（去掉大小王）
- **目标**：获得尽可能低的分数，率先达到目标分者落败

### 计分

| 牌型 | 分数 |
|------|------|
| ♥ 红心牌（13 张） | 每张 1 分 |
| ♠Q 黑桃皇后 | 13 分 |
| 其他牌 | 0 分 |

### 游戏流程

1. **发牌** — 52 张牌随机洗匀，每人 13 张。持有 ♣2 的玩家先出牌
2. **传牌** — 每轮开始前选 3 张传出：
   - 第 1 轮：向左传
   - 第 2 轮：向右传
   - 第 3 轮：对家传
   - 第 4 轮：不传（循环）
3. **出牌** — 顺时针依次出牌，共 13 墩。跟牌必须同花色，无同花色可任意出
4. **结算** — 统计分数，判断是否有人 ≥ 目标分（默认 100 分，可调）

### 特殊规则

- **首圈限制** — 每轮第一墩不能出分数牌（♥ / ♠Q），除非别无选择
- **心碎规则** — ♥ 不能作为首攻牌，除非本轮已有人出过 ♥（心已碎）
- **全收** — 若某玩家收集了全部 14 张分数牌，该玩家得 0 分，其余三人各加 26 分

---

## 项目结构

```
MyApplicationTTT/
├── AppScope/
│   ├── app.json5                       # 应用 bundleName, 版本号
│   └── resources/base/media/           # 应用图标
│
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets    # 主入口 UIAbility
│   │   │   ├── entrybackupability/
│   │   │   │   └── EntryBackupAbility.ets
│   │   │   ├── model/
│   │   │   │   ├── Card.ets            # 扑克牌数据模型
│   │   │   │   ├── Player.ets          # 玩家数据模型
│   │   │   │   ├── HeartsGame.ets      # 游戏核心控制器 + Trick 类
│   │   │   │   └── GameSettings.ets    # 全局设置单例
│   │   │   ├── components/
│   │   │   │   ├── CardComponent.ets   # 单张卡牌 UI 组件
│   │   │   │   ├── HandComponent.ets   # 手牌布局组件
│   │   │   │   ├── PlayerInfoComponent.ets  # 玩家信息组件
│   │   │   │   └── TrickAreaComponent.ets   # 出牌区组件
│   │   │   ├── pages/
│   │   │   │   ├── Index.ets           # 首页
│   │   │   │   ├── HeartsGamePage.ets  # 游戏主页面
│   │   │   │   ├── SettingsPage.ets    # 设置页
│   │   │   │   └── RulesPage.ets       # 规则页
│   │   │   └── utils/
│   │   │       └── SoundManager.ets    # 音效 + 震动 + 背景音乐
│   │   ├── resources/
│   │   │   ├── base/element/           # 颜色, 字符串资源
│   │   │   ├── base/profile/           # main_pages.json 页面路由
│   │   │   ├── base/media/             # 图片资源
│   │   │   ├── dark/element/           # 暗色主题资源
│   │   │   └── rawfile/                # 🎵 背景音乐文件存放
│   │   │       └── bgm.mp3
│   │   └── module.json5                # 模块配置 + 权限声明
│   ├── build-profile.json5
│   └── oh-package.json5
│
├── hvigor/
├── build-profile.json5
├── oh-package.json5
└── hvigorfile.ts
```

---

## 功能清单

### 核心玩法

- [x] 52 张标准扑克牌，4 花色 × 13 点数
- [x] 洗牌与发牌（每人 13 张）
- [x] 持有 ♣2 玩家先出牌
- [x] 传牌阶段（左 → 右 → 对家 → 不传，4 轮循环）
- [x] 人类玩家手动选 3 张传出
- [x] 出牌阶段：跟牌同花色 + 垫牌
- [x] 首圈限制（不能主动出分数牌）
- [x] 心碎规则（♥ 不可首攻，除非已破）
- [x] 每墩赢家判定（同花色最大牌赢）
- [x] 算分（♥ 1 分，♠Q 13 分）
- [x] 全收规则（集齐全部分数牌，其他人各 +26）
- [x] 可配置目标分（默认 100，范围 25–200）
- [x] 游戏结束 / 排名结算

### AI 对手

- [x] 三级难度：简单 / 普通 / 困难
- [x] 传牌策略：随机 / 高分优先 / 最优造空
- [x] 出牌策略：随机 / 避赢墩 / 记牌精算
- [x] 困难 AI 的长套分析 + 花色计数

### 音效与震动

- [x] PCM 合成音效（无需音频文件）：选牌 / 出牌 / 赢墩 / 传牌 / 心碎 / 全收 / 结束
- [x] 背景音乐循环播放（需 `rawfile/bgm.mp3`）
- [x] 触觉震动反馈
- [x] 独立开关：音效总开关 + 音乐音量滑块 + 震动开关

### UI 体验

- [x] 首页：开始游戏 / 设置 / 规则入口
- [x] 游戏页面：4 人布局 + 响应式卡牌尺寸
- [x] 明暗主题切换
- [x] 牌面分数徽章（♥ 橙色 / ♠Q 红色角标）
- [x] 选中高亮 + 按下缩放 + Hover 放大
- [x] 出牌区闪光动画 + 卡片插入过渡
- [x] 心碎状态标记
- [x] 传牌方向提示 Toast
- [x] 本轮结算弹窗：每人得分明细 + 全收高亮
- [x] 游戏结束弹窗：排名列表 + 轮次统计
- [x] 规则页面：Tab 分页，含策略技巧
- [x] 设置页面：难度 / 目标分 / 音效 / 震动 / 提示 / 动画速度 / 恢复默认
- [x] 可调动画速度 (50%–200%)
- [x] 合法出牌高亮提示

---

## 页面导航

```
Index (首页)
 ├─→ HeartsGamePage (游戏)
 ├─→ SettingsPage (设置)
 └─→ RulesPage (规则)
```

页面路由在 `entry/src/main/resources/base/profile/main_pages.json` 中注册：

```json
{
  "src": [
    "pages/Index",
    "pages/HeartsGamePage",
    "pages/SettingsPage",
    "pages/RulesPage"
  ]
}
```

---

## 核心模块

### 数据模型层

#### Card (`model/Card.ets`)

```typescript
enum Suit { Spades='♠', Hearts='♥', Diamonds='♦', Clubs='♣' }
enum Rank { Two=2 ... Ace=14 }

class Card {
  suit: Suit;
  rank: Rank;
  id: string;              // 如 "♠12" 唯一标识
  getPoints(): number;     // ♥=1, ♠Q=13, 其他=0
  getRankString(): string; // 2-10, J, Q, K, A
  getDisplayColor(): string; // '#FF0000' 或 '#000000'
}
```

#### Player (`model/Player.ets`)

```typescript
class Player {
  id: number;       // 0=人类, 1-3=AI
  name: string;
  hand: Card[];     // 手牌
  score: number;    // 累计总分
  roundScore: number; // 本轮得分
  isHuman: boolean;

  addCard / removeCard / hasSuit / sortHand
  getValidCards(leadSuit, isFirstTrick, heartsBroken): Card[]
}
```

#### GameSettings (`model/GameSettings.ets`)

单例模式，全局共享：

| 字段 | 类型 | 默认 | 说明 |
|------|------|------|------|
| difficulty | Difficulty | NORMAL | 简单/普通/困难 |
| targetScore | number | 100 | 游戏结束目标分（25–200） |
| vibrationEnabled | boolean | true | 震动反馈 |
| soundEnabled | boolean | true | 音效+BGM 总开关 |
| musicVolume | number | 0.5 | 背景音乐音量 (0–1) |
| isDarkTheme | boolean | false | 暗色主题 |
| showHints | boolean | true | 高亮合法手牌 |
| animationSpeed | number | 1.0 | 动画倍速 (0.5–2.0) |

### 游戏逻辑层

#### HeartsGame (`model/HeartsGame.ets`)

游戏核心控制器，管理完整生命周期：

```typescript
class HeartsGame {
  players: Player[];           // 4 名玩家
  currentTrick: Trick;         // 当前墩
  currentPlayerIndex: number;  // 当前出牌者
  roundNumber: number;         // 当前轮次 (0-based)
  trickNumber: number;         // 当前墩号 (1-13)
  heartsBroken: boolean;       // 红心是否已破
  isFirstTrick: boolean;       // 是否为首墩
  gamePhase: 'passing'|'playing'|'roundEnd'|'gameEnd';
  passDirection: 'left'|'right'|'across'|'none';

  // 核心方法
  startNewGame / startNewRound
  dealCards / shuffleDeck / findStartingPlayer
  setPassDirection / getPassDirectionLabel
  passCards / getAIPassCards
  playCard / getAIPlay
  finishTrick / finishRound
  checkGameEnd / getWinner / getRankedPlayers
  isShootTheMoon / getShooter
}
```

#### Trick (`model/HeartsGame.ets`)

```typescript
class Trick {
  cards: Play[];           // { playerId, card }[]
  leadSuit: Suit | null;  // 首攻花色
  addCard / getWinner / getPoints
}
```

#### Play 接口

```typescript
interface Play {
  playerId: number;
  card: Card;
}
```

### AI 策略

#### 简单 (Easy)
- 传牌：随机选 3 张
- 出牌：完全随机

#### 普通 (Normal)
- 传牌：优先传出高分牌（♠Q 优先，♥ 大牌次之）
- 首攻：出非 ♥ 随机小牌
- 跟牌：有同花色时出比当前最大小的牌（避免赢墩）；垫牌时优先丢 ♠Q，其次最大 ♥，最后最大牌

#### 困难 (Hard)
- 传牌：最优传牌 — 高分牌 + 短花色造空 + A/K 额外加分
- 首攻：出最长花色中最小的牌
- 跟牌：精确策略 — 末位必 duck / 非末位预留最小牌 / 垫牌丢最高危险牌

### 音效系统

#### SoundManager (`utils/SoundManager.ets`)

三合一管理器，单例模式：

| 子模块 | 技术 | 用途 |
|--------|------|------|
| ToneGenerator | `@ohos.multimedia.audio` AudioRenderer + PCM 合成 | 交互音效（无需文件） |
| BgMusicPlayer | `@ohos.multimedia.media` AVPlayer | 背景音乐循环 |
| 震动 | `@ohos.vibrator` | 触觉反馈 |

#### PCM 音效对照

| 事件 | 音效 | 频率 |
|------|------|------|
| 选中牌 | 短促高音 | 880Hz, 40ms |
| 取消选牌 | 短促中高音 | 660Hz, 30ms |
| 出牌 | 中音 | 520Hz, 80ms |
| 赢墩 | 上行双音 | 660→880Hz |
| 传牌 | 扫频音效 | 400→800Hz |
| 心碎 | 下行滑音 | 600→200Hz |
| 轮次结束 | C大三和弦 | 523+659+784Hz |
| 全收成功 | 四音上行华彩 | 660→1320Hz |
| 游戏结束 | C大调琶音 | 523→1047Hz |

### UI 组件层

#### CardComponent (`components/CardComponent.ets`)

- 单张卡牌渲染，支持正面/背面/空牌
- 选中态（绿色边框 + 上浮 + 放大）、Hover 放大、按下缩小
- 分数牌角标（♠Q 红色 / ♥ 橙色）
- 禁用态半透明置灰
- 出牌/传牌动画（位移 + 缩放 + 透明度过渡）
- 通过 `@Link clickedCardId` 向父组件传递点击

#### HandComponent (`components/HandComponent.ets`)

- 手牌横向/纵向排列，支持卡牌重叠
- 响应式尺寸：根据屏幕宽度自动调整卡牌大小与间距
- 合法卡牌可用性判断，禁用非合法卡牌
- 牌背模式（对手手牌显示蓝色背面 + 张数角标）

#### PlayerInfoComponent (`components/PlayerInfoComponent.ets`)

- 玩家名称（含 😎 人类 / 🤖 AI 图标）
- 当前出牌指示（绿色脉冲圆点）
- 总分显示 + 赢墩动画缩放
- 本轮得分徽章（红色 +分 / 绿色 0分）
- 心碎标记（外部浮动标签）
- 赢墩高亮（金色背景 + 橙色边框 + 奖杯图标）

#### TrickAreaComponent (`components/TrickAreaComponent.ets`)

- 中央出牌区（绿色圆形牌桌）
- 桌布纹理装饰 + 空态占位提示
- 4 方卡牌定位（上下左右）
- 卡牌插入过渡动画（飞入 + 放大）
- 牌数计数器

---

## 应用设置

进入方式：首页 → ⚙ 设置按钮

| 设置项 | 控件 | 范围 |
|--------|------|------|
| 游戏难度 | Radio | 简单 / 普通 / 困难 |
| 目标分数 | Slider | 25–200，步长 25 |
| 震动反馈 | Toggle | 开 / 关 |
| 音效 | Toggle | 开 / 关 |
| 音乐音量 | Slider | 0–100%，步长 5% |
| 出牌提示 | Toggle | 开 / 关 |
| 动画速度 | Slider | 50%–200%，步长 25% |
| 恢复默认 | Button | 重置所有设置为默认值 |

---

## 配置与权限

### 模块配置

`entry/src/main/module.json5`：

```json5
{
  module: {
    deviceTypes: ["phone", "tablet"],
    requestPermissions: [{
      name: "ohos.permission.VIBRATE",
      reason: "用于游戏交互时的触觉反馈",
      usedScene: { abilities: ["EntryAbility"], when: "inuse" }
    }]
  }
}
```

### 应用信息

`AppScope/app.json5`：

| 字段 | 值 |
|------|-----|
| bundleName | com.example.myapplicationttt |
| versionCode | 1000000 |
| versionName | 1.0.0 |

---

## 运行指南

### 环境要求

- DevEco Studio 4.0+
- HarmonyOS SDK 4.0+
- Node.js 14+

### 运行步骤

1. 打开 DevEco Studio，导入项目根目录
2. 确认签名配置正确
3. （可选）将背景音乐文件放置到 `entry/src/main/resources/rawfile/bgm.mp3`
4. 选择 `entry` 模块作为 Run Target
5. 点击运行或按 `Shift + F10`

### 构建命令

```bash
hvigorw clean              # 清理构建缓存
hvigorw assembleHap        # 构建 HAP 包
```

---

## 音效资源

### 背景音乐

将你的 MP3 背景音乐文件命名为 `bgm.mp3`，放入：

```
entry/src/main/resources/rawfile/bgm.mp3
```

- 支持格式：mp3, wav, ogg, flac, aac
- 建议参数：128kbps / 44.1kHz / CBR
- 文件会自动循环播放
- 音量可在设置页调整

### 交互音效

交互音效（点击、出牌、结算等）使用 PCM 实时合成，**无需任何外部音频文件**。

---

## 文件清单

```
15 个 ETS 源文件:

model/
  Card.ets            — 扑克牌数据模型 + Suit/Rank 枚举
  Player.ets          — 玩家数据模型 + 合法出牌计算
  HeartsGame.ets      — 游戏核心控制器 + Trick 类 + AI 策略
  GameSettings.ets    — 全局单例设置（难度/音效/主题等）

components/
  CardComponent.ets   — 卡牌渲染组件（正面/背面/动画/徽章）
  HandComponent.ets   — 手牌布局组件（横/竖/响应式）
  PlayerInfoComponent.ets — 玩家信息组件
  TrickAreaComponent.ets  — 出牌区组件

pages/
  Index.ets           — 首页（标题/开始/设置/规则入口）
  HeartsGamePage.ets  — 游戏主页面（布局/状态管理/弹窗）
  SettingsPage.ets    — 设置页（难度/目标分/音效/震动等）
  RulesPage.ets       — 规则页（Tab 分页）

utils/
  SoundManager.ets    — 音效管理器（PCM合成+BGM+震动）

entryability/
  EntryAbility.ets    — 应用入口
entrybackupability/
  EntryBackupAbility.ets — 备份能力

───────────────────────────
配置文件:
  AppScope/app.json5
  entry/src/main/module.json5
  entry/src/main/resources/base/profile/main_pages.json
  entry/src/main/resources/base/element/string.json
  entry/src/main/resources/base/element/color.json
  entry/src/mock/mock-config.json5
```

---

## 版本历史

| 版本 | 日期 | 内容 |
|------|------|------|
| v1.0 | 2026-04 | 初始版本：核心游戏逻辑 + 基础 UI |
| v2.0 | 2026-05 | 新增音效系统、AI 难度分级、设置页、规则页、目标分可配、背景音乐、震动反馈、UI 全面优化 |
