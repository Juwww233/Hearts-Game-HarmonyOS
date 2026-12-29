import router from '@ohos.router';

@Entry
@Component
struct Index {
  @State pulseScale: number = 1;
  private pulseTimer: number = -1;

  onPageShow(): void {
    if (this.pulseTimer !== -1) {
      return;
    }
    this.pulseTimer = setInterval(() => {
      this.pulseScale = this.pulseScale === 1 ? 1.03 : 1;
    }, 800);
  }

  onPageHide(): void {
    this.stopPulse();
  }

  aboutToDisappear(): void {
    this.stopPulse();
  }

  private stopPulse(): void {
    if (this.pulseTimer !== -1) {
      clearInterval(this.pulseTimer);
      this.pulseTimer = -1;
    }
  }

  build() {
    Scroll() {
      Column() {
        // ═══ Hero 区 ═══
        Column() {
          Image($r('app.media.app_icon'))
            .width(85)
            .height(85)
            .borderRadius(22)
            .objectFit(ImageFit.Cover)
            .shadow({ radius: 15, color: 'rgba(129, 199, 132, 0.15)', offsetX: 0, offsetY: 4 })
            .margin({ bottom: 16 })

          Text('红心大战')
            .fontSize(46)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .letterSpacing(5)
            .textShadow({ radius: 8, color: 'rgba(0, 0, 0, 0.25)', offsetX: 2, offsetY: 2 })

          Text('HEARTS  CLASSIC')
            .fontSize(14)
            .letterSpacing(10)
            .fontColor('#81C784')
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8 })

          Text('经典四人纸牌对战')
            .fontSize(13)
            .fontColor('rgba(165, 214, 167, 0.75)')
            .margin({ top: 6 })
        }
        .margin({ top: 48, bottom: 34 })

        // ═══ 主按钮 ═══
        Button() {
          Row({ space: 12 }) {
            Text('▶')
              .fontSize(18)
              .fontColor('#FFFFFF')
            Text('开 始 游 戏')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .letterSpacing(4)
          }
          .justifyContent(FlexAlign.Center)
        }
        .width(290)
        .height(62)
        .linearGradient({
          angle: 90,
          colors: [
            ['#4CAF50', 0.0],
            ['#2E7D32', 1.0]
          ]
        })
        .border({ width: 1.5, color: 'rgba(165, 214, 167, 0.5)' })
        .borderRadius(31)
        .scale({ x: this.pulseScale, y: this.pulseScale })
        .shadow({ radius: 25, color: 'rgba(0, 0, 0, 0.4)', offsetX: 0, offsetY: 12 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/HeartsGamePage' });
        })
        .margin({ bottom: 20 })

        // ═══ 设置 & 规则 ═══
        Row({ space: 16 }) {
          Button() {
            Column({ space: 6 }) {
              Text('⚙')
                .fontSize(24)
                .fontColor('#E8F5E9')
              Text('设置')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
          .width(135)
          .height(84)
          .backgroundColor('rgba(0, 0, 0, 0.25)')
          .borderRadius(22)
          .border({ width: 1, color: 'rgba(129, 199, 132, 0.3)' })
          .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/SettingsPage' });
          })

          Button() {
            Column({ space: 6 }) {
              Text('📖')
                .fontSize(24)
                .fontColor('#E8F5E9')
              Text('规则')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
          .width(135)
          .height(84)
          .backgroundColor('rgba(0, 0, 0, 0.25)')
          .borderRadius(22)
          .border({ width: 1, color: 'rgba(129, 199, 132, 0.3)' })
          .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.1)', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/RulesPage' });
          })
        }
        .margin({ bottom: 32 })

        // ═══ 分割线 ═══
        Row({ space: 10 }) {
          Divider().width(50).height(1).color('rgba(255, 255, 255, 0.1)')
          Row({ space: 5 }) {
            Text('♠').fontSize(10).fontColor('rgba(255, 255, 255, 0.2)')
            Text('♥').fontSize(10).fontColor('rgba(255, 82, 82, 0.3)')
            Text('♦').fontSize(10).fontColor('rgba(255, 82, 82, 0.3)')
            Text('♣').fontSize(10).fontColor('rgba(255, 255, 255, 0.2)')
          }
          Divider().width(50).height(1).color('rgba(255, 255, 255, 0.1)')
        }
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 24 })

        // ═══ 快速规则 ═══
        Text('快 速 规 则')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#81C784')
          .letterSpacing(3)
          .margin({ bottom: 14 })

        Column({ space: 10 }) {
          Row({ space: 10 }) {
            this.buildQuickRule('♥', '红心 1 分', '#FF5252', 'rgba(255, 82, 82, 0.08)', 'rgba(255, 82, 82, 0.2)')
            this.buildQuickRule('♠Q', '黑桃Q 13 分', '#90CAF9', 'rgba(11, 19, 32, 0.4)', 'rgba(144, 202, 249, 0.2)')
          }
          .width('100%')

          Row({ space: 10 }) {
            this.buildQuickRule('🎯', '最低分获胜', '#81C784', 'rgba(129, 199, 132, 0.08)', 'rgba(129, 199, 132, 0.2)')
            this.buildQuickRule('🏁', '目标分制', '#81C784', 'rgba(129, 199, 132, 0.08)', 'rgba(129, 199, 132, 0.2)')
          }
          .width('100%')
        }
        .width('90%')
        .margin({ bottom: 26 })

        // ═══ 基础规则大卡片 ═══
        Column() {
          // 卡片内部页眉
          Row() {
            Divider().width(30).height(1).color('rgba(255, 255, 255, 0.1)')
            Text(' 📌 经典规则指南 ')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#A5D6A7')
              .letterSpacing(2)
            Divider().width(30).height(1).color('rgba(255, 255, 255, 0.1)')
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')
          .margin({ bottom: 16 })

          Column({ space: 8 }) {
            this.buildRule('①', '标准 52 张牌，去掉大小王，4 人各 13 张')
            this.buildRule('②', '持有 ♣2 的玩家先出牌，顺时针轮流进行')
            this.buildRule('③', '每轮前选 3 张牌传给对手（左→右→对→不传）')
            this.buildRule('④', '跟牌必须出同花色，无同花色可任意垫牌')
            this.buildRule('⑤', '同花色点数最大者赢墩，赢墩者继续先出')
            this.buildRule('⑥', '♥ 不能作为首攻牌（除非心已碎或别无选择）')
            this.buildRule('⑦', '每轮第一墩不能主动出分数牌')
            this.buildRule('⑧', '全收：集齐 14 张分数牌，自己 0 分其余各 +26')
          }
          .width('100%')
        }
        .width('92%')
        .padding({ top: 20, bottom: 20, left: 14, right: 14 })
        .backgroundColor('rgba(4, 26, 12, 0.55)')
        .borderRadius(20)
        .border({ width: 1.2, color: 'rgba(129, 199, 132, 0.15)' })
        .shadow({ radius: 15, color: 'rgba(0, 0, 0, 0.2)', offsetX: 0, offsetY: 6 })
        .margin({ bottom: 40 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .linearGradient({
      angle: 135,
      colors: [
        ['#0A2514', 0.0],
        ['#14532D', 0.6],
        ['#1E6238', 1.0]
      ]
    })
  }

  @Builder
  buildQuickRule(icon: string, text: string, iconColor: ResourceColor, bgColor: ResourceColor, borderColor: ResourceColor) {
    Column({ space: 6 }) {
      Text(icon)
        .fontSize(24)
        .fontColor(iconColor)
      Text(text)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
    }
    .layoutWeight(1)
    .padding({ top: 16, bottom: 16 })
    .backgroundColor(bgColor)
    .borderRadius(16)
    .border({ width: 1, color: borderColor })
    .shadow({ radius: 6, color: 'rgba(0, 0, 0, 0.06)', offsetX: 0, offsetY: 2 })
  }

  @Builder
  buildRule(num: string, text: string) {
    Row({ space: 10 }) {
      Text(num)
        .fontSize(14)
        .fontColor('#A5D6A7')
        .fontWeight(FontWeight.Bold)
        .width(24)
        .textAlign(TextAlign.Center)
      Text(text)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .layoutWeight(1)
        .lineHeight(20)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8, left: 12, right: 12 })
    .backgroundColor('rgba(255, 255, 255, 0.06)')
    .borderRadius(10)
  }
}
