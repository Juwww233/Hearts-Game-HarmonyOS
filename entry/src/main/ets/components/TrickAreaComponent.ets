import { Card } from '../model/Card';
import { Play } from '../model/HeartsGame';
import { CardComponent } from './CardComponent';

interface Position {
  x: number;
  y: number;
}

interface ShadowOptions {
  radius: number;
  color: ResourceColor;
  offsetX: number;
  offsetY: number;
}

@Component
export struct TrickAreaComponent {
  @Prop trickCards: Play[] = [];
  @State clickedCardId: string = '';

  build() {
    Stack() {
      Circle()
        .width(180)
        .height(180)
        .fill('#00000011')
        .position({ x: 10, y: 10 })

      if (this.trickCards.length === 0) {
        Column({ space: 4 }) {
          Text('🃏')
            .fontSize(28)
            .opacity(0.4)
          Text('等待出牌')
            .fontSize(13)
            .fontColor('#FFFFFF')
            .opacity(0.5)
        }
      }

      ForEach(
        this.trickCards,
        (play: Play) => {
          CardComponent({
            card: play.card,
            isFaceUp: true,
            cardWidth: 50,
            cardHeight: 75,
            clickedCardId: this.clickedCardId,
            animationType: 'play'
          })
            .position(this.getCardPosition(play.playerId))
            .transition({
              type: TransitionType.Insert,
              opacity: 0,
              scale: { x: 0.5, y: 0.5 },
              translate: this.getEntryTranslate(play.playerId)
            });
        },
        (play: Play) => `${play.playerId}-${play.card.id}`
      );

      if (this.trickCards.length > 0) {
        Text(`${this.trickCards.length}/4`)
          .fontSize(11)
          .fontColor('#FFFFFF88')
          .backgroundColor('#00000044')
          .borderRadius(8)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .position({ x: 150, y: 10 })
      }
    }
    .width(200)
    .height(200)
    .backgroundColor('#1B5E20')
    .borderRadius(100)
    .border({ width: 2, color: '#4CAF5088' })
    .shadow({ radius: 14, color: '#00000044', offsetX: 0, offsetY: 6 })
  }

  getEntryTranslate(playerId: number): TranslateOptions {
    switch (playerId) {
      case 0:
        return { x: 0, y: 50, z: 0 };
      case 1:
        return { x: 50, y: 0, z: 0 };
      case 2:
        return { x: 0, y: -50, z: 0 };
      case 3:
        return { x: -50, y: 0, z: 0 };
      default:
        return { x: 0, y: 0, z: 0 };
    }
  }

  getCardPosition(playerId: number): Position {
    const centerX = 100;
    const centerY = 100;
    const offset = 48;

    switch (playerId) {
      case 0:
        return { x: centerX - 25, y: centerY + offset - 38 };
      case 1:
        return { x: centerX + offset - 25, y: centerY - 38 };
      case 2:
        return { x: centerX - 25, y: centerY - offset - 38 };
      case 3:
        return { x: centerX - offset - 25, y: centerY - 38 };
      default:
        return { x: centerX - 25, y: centerY - 38 };
    }
  }

  getShadowOptions(): ShadowOptions {
    return {
      radius: 12,
      color: '#00000033',
      offsetX: 0,
      offsetY: 6
    };
  }
}
