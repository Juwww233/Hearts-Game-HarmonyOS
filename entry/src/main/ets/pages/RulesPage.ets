import router from '@ohos.router';

interface ShadowOptions {
  radius: number;
  color: ResourceColor;
  offsetX: number;
  offsetY: number;
}

@Entry
@Component
struct RulesPage {
  @State currentTab: number = 0;
  private tabTitles: string[] = ['基本规则', '计分规则', '特殊规则', '策略技巧'];

  build() {
    Column() {
      this.buildHeader()

      Tabs({ index: this.currentTab }) {
        TabContent() {
          this.buildBasicRules()
        }.tabBar(this.tabBarItem(0))

        TabContent() {
          this.buildScoringRules()
        }.tabBar(this.tabBarItem(1))

        TabContent() {
          this.buildSpecialRules()
        }.tabBar(this.tabBarItem(2))

        TabContent() {
          this.buildStrategyTips()
        }.tabBar(this.tabBarItem(3))
      }
      .layoutWeight(1)
      .barMode(BarMode.Fixed)
      .barWidth('100%')
      .barHeight(44)
      .animationDuration(300)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D2818')
  }

  @Builder
  tabBarItem(index: number) {
    Column() {
      Text(this.tabTitles[index])
        .fontSize(14)
        .fontColor(this.currentTab === index ? '#FFFFFF' : '#88AA88')
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
        .padding({ top: 10, bottom: 8 })
    }
    .onClick(() => {
      this.currentTab = index;
    })
  }

  @Builder
  buildHeader() {
    Row() {
      Button('← 返回')
        .width(80)
        .height(40)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .backgroundColor('#00000044')
        .borderRadius(20)
        .onClick(() => router.back())

      Text('游戏规则')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor('#00000033')
  }

  @Builder
  buildBasicRules() {
    Scroll() {
      Column({ space: 16 }) {
        this.buildRuleCard('游戏概述', [
          '红心大战是一款经典的4人纸牌游戏',
          '使用一副标准52张扑克牌（去掉大小王）',
          '1名人类玩家对战3名电脑AI',
          '游戏目标：获得尽可能低的分数',
          '当任意玩家总分达到100分时游戏结束'
        ])

        this.buildRuleCard('游戏流程', [
          '① 发牌：每人13张牌，持有♣2的玩家先出牌',
          '② 传牌：每轮开始前选择3张牌传给其他玩家',
          '  · 第1轮向左传 · 第2轮向右传',
          '  · 第3轮对家传 · 第4轮不传',
          '③ 出牌：顺时针依次出牌，共13墩',
          '④ 结算：统计分数，判断游戏是否结束'
        ])

        this.buildRuleCard('出牌规则', [
          '首攻：每墩第一位出牌的玩家出任意合法手牌',
          '跟牌：必须跟出与首攻牌相同花色的牌',
          '垫牌：若无相同花色，可以出任意其他花色的牌',
          '赢墩：同花色中点数最大者赢得该墩',
          '点数大小：2<3<...<10<J<Q<K<A'
        ])
      }
      .width('100%')
      .padding(16)
    }
    .scrollBar(BarState.Off)
    .width('100%')
  }

  @Builder
  buildScoringRules() {
    Scroll() {
      Column({ space: 16 }) {
        this.buildRuleCard('分数牌', [
          '♥ 红心牌：每张记 1 分（共13张，合计13分）',
          '♠Q 黑桃皇后：记 13 分（唯一的高分牌）',
          '其他牌（♠♣♦）：不计分（0分）',
          '共计14张分数牌，最大可能26分'
        ])

        this.buildRuleCard('全收规则 (Shoot the Moon)', [
          '如果某玩家收集了全部14张分数牌',
          '该玩家本轮得 0 分（全收成功）',
          '其他3名玩家每人各加 26 分',
          '这是高风险高回报的策略'
        ])

        this.buildRuleCard('游戏结束', [
          '任意玩家总分 ≥ 100 分时游戏结束',
          '总分最低的玩家获得最终胜利',
          '若多人同分，分数最低者并列获胜'
        ])
      }
      .padding(16)
    }
    .scrollBar(BarState.Off)
  }

  @Builder
  buildSpecialRules() {
    Scroll() {
      Column({ space: 16 }) {
        this.buildRuleCard('首圈限制', [
          '每一轮的第一墩称为"首圈"',
          '首圈不能主动出分数牌（♥或♠Q）',
          '除非该玩家手中没有其他合法手牌',
          '此规则防止游戏一开始就出现高分'
        ])

        this.buildRuleCard('心碎规则 (Hearts Broken)', [
          '♥ 红心牌不能作为首攻牌',
          '除非本轮中已经有人出过♥（心已碎）',
          '或者该玩家手中只有♥可出',
          '一旦有人出了♥，"心碎"状态永久生效'
        ])

        this.buildRuleCard('传牌规则细节', [
          '必须在出牌前完成传牌（先交后取）',
          '需选择恰好3张手牌传出',
          'AI也会同时选择3张牌传出',
          '第4轮跳过传牌阶段，直接出牌'
        ])
      }
      .padding(16)
    }
    .scrollBar(BarState.Off)
  }

  @Builder
  buildStrategyTips() {
    Scroll() {
      Column({ space: 16 }) {
        this.buildRuleCard('基础策略', [
          '尽早摆脱高分牌（♥大牌、♠Q）',
          '传牌阶段优先传出高分牌给对手',
          '尽量出同花色小牌避免赢墩',
          '记住已出的关键牌（♠Q、♥A等）'
        ])

        this.buildRuleCard('进阶技巧', [
          '尝试制造某个花色的空缺(void)',
          '花色空缺可以让你自由垫掉高分牌',
          '观察对手出牌判断其手牌强弱',
          '中期若分数低可尝试保守打法'
        ])

        this.buildRuleCard('全收策略', [
          '只有当手牌极强时才考虑全收',
          '需要♠A/K和♥A/K/Q等大牌',
          '全收成功 = 自己0分 + 对手各26分',
          '全收失败 = 自己拿大量分，得不偿失'
        ])
      }
      .padding(16)
    }
    .scrollBar(BarState.Off)
  }

  @Builder
  buildRuleCard(title: string, items: string[]) {
    Column() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .margin({ bottom: 12 })

      ForEach(items, (item: string) => {
        Row() {
          Text('•')
            .fontSize(14)
            .fontColor('#81C784')
            .margin({ right: 8 })
          Text(item)
            .fontSize(14)
            .fontColor('#E8F5E9')
            .layoutWeight(1)
        }
        .width('100%')
        .margin({ bottom: 6 })
        .alignItems(VerticalAlign.Top)
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#1B3B24')
    .borderRadius(14)
    .border({ width: 1, color: '#2E7D3244' })
    .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
  }
}
