import { Player } from '../model/Player';

interface BorderOptions {
  width: number;
  color: ResourceColor;
}

interface ShadowOptions {
  radius: number;
  color: ResourceColor;
  offsetX: number;
  offsetY: number;
}

interface ScaleOptions {
  x: number;
  y: number;
}

@Component
export struct PlayerInfoComponent {
  @Prop player: Player | null = null;
  @Prop isCurrentPlayer: boolean = false;
  @Prop isTrickWinner: boolean = false;
  @Prop heartsBroken: boolean = false;
  @Prop isDarkTheme: boolean = false;

  build() {
    if (this.player) {
      Column() {
        Column({ space: 5 }) {
          // Name + indicator
          Row({ space: 4 }) {
            if (this.player.isHuman) {
              Text('😎')
                .fontSize(16)
            } else {
              Text('🤖')
                .fontSize(16)
            }

            Text(this.player.name)
              .fontSize(14)
              .fontWeight(this.isCurrentPlayer ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.isDarkTheme ? '#FFFFFF' : '#000000')
              .flexShrink(0)

            if (this.isCurrentPlayer) {
              Text('●')
                .fontSize(10)
                .fontColor('#00E676')
                .animation({ duration: 800, iterations: -1, curve: Curve.EaseInOut })
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)

          // Score
          Row({ space: 4 }) {
            Text(`总分 ${this.player.score}`)
              .fontSize(12)
              .fontColor(this.isDarkTheme ? '#A5D6A7' : '#555555')

            if (this.isTrickWinner) {
              Text('🏆')
                .fontSize(14)
            }
          }

          // Round score badge
          if (this.player.roundScore > 0) {
            Text(`本轮 +${this.player.roundScore}`)
              .fontSize(11)
              .fontColor('#FFFFFF')
              .backgroundColor('#EF5350')
              .borderRadius(4)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          } else if (this.player.roundScore === 0 && this.player.hand.length === 0) {
            // End of round, scored 0 (good)
            Text('本轮 0分')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .backgroundColor('#4CAF50')
              .borderRadius(4)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          }
        }
        .width('100%')
        .padding(6)
        .border(this.getBorderOptions())
        .borderRadius(12)
        .backgroundColor(this.getBgColor())
        .shadow(this.getShadowOptions())
        .scale(this.getScaleOptions())
        .opacity(this.isTrickWinner ? 1 : 0.92)
        .animation({ duration: 400, curve: Curve.EaseOut })

        // Hearts broken badge - outside
        if (this.heartsBroken) {
          Text('💔 心碎')
            .fontSize(10)
            .fontColor('#FFFFFF')
            .backgroundColor('#E53935')
            .borderRadius(8)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .margin({ top: 4 })
            .zIndex(999)
        }
      }
    }
  }

  getScaleOptions(): ScaleOptions {
    return {
      x: this.isTrickWinner ? 1.08 : 1,
      y: this.isTrickWinner ? 1.08 : 1
    };
  }

  getBgColor(): ResourceColor {
    if (this.isTrickWinner) return '#FFD54F';
    if (this.isCurrentPlayer) return this.isDarkTheme ? '#2E7D32' : '#C8E6C9';
    return this.isDarkTheme ? '#1B1B1B' : '#F5F5F5';
  }

  getBorderOptions(): BorderOptions {
    if (this.isTrickWinner) return { width: 3, color: '#FF6D00' };
    if (this.isCurrentPlayer) return { width: 2, color: '#00E676' };
    return { width: 1, color: this.isDarkTheme ? '#333333' : '#DDDDDD' };
  }

  getShadowOptions(): ShadowOptions {
    if (this.isCurrentPlayer || this.isTrickWinner) {
      return { radius: 10, color: this.isDarkTheme ? '#00000055' : '#00000033', offsetX: 0, offsetY: 2 };
    }
    return { radius: 4, color: this.isDarkTheme ? '#00000044' : '#00000018', offsetX: 0, offsetY: 1 };
  }
}
