import { Card } from '../model/Card';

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

interface AnimationOptions {
  duration: number;
  curve: Curve | string;
}

interface ScaleOptions {
  x: number;
  y: number;
}

interface MarginOptions {
  top?: number;
  bottom?: number;
  left?: number;
  right?: number;
}

type CardAnimationType = 'normal' | 'play' | 'transfer' | 'select' | 'invalid';

@Component
export struct CardComponent {
  @Prop card: Card | null = null;
  @Prop isSelected: boolean = false;
  @Prop isFaceUp: boolean = true;
  @Prop cardWidth: number = 60;
  @Prop cardHeight: number = 90;
  @Prop isPlayable: boolean = true;
  @Link clickedCardId: string;

  @Prop animationType: CardAnimationType = 'normal';
  @Prop transferOffsetX: number = 0;
  @Prop transferOffsetY: number = 0;
  @Prop isAnimating: boolean = false;

  @State isHover: boolean = false;
  @State isPressed: boolean = false;
  @State showRipple: boolean = false;

  build() {
    Stack() {
      if (this.isFaceUp) {
        Column() {
          if (this.card) {
            Text(this.card.getRankString())
              .fontSize(this.cardWidth / 3.75)
              .fontWeight(700)
              .fontColor(this.card.getDisplayColor())
              .margin(this.getMarginOptions())

            Text(this.card.suit)
              .fontSize(this.cardWidth / 2.5)
              .fontColor(this.card.getDisplayColor())
          }
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .border(this.getBorderOptions())
        .borderRadius(8)
        .backgroundColor(this.getCardBgColor())
        .shadow(this.getShadowOptions())
        .rotate({ y: this.isFaceUp ? 0 : 180, perspective: 1000 })
      } else {
        Column() {
          Text('♥')
            .fontSize(22)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .border(this.getBackBorderOptions())
        .borderRadius(8)
        .backgroundColor('#1565C0')
        .shadow(this.getBackShadowOptions())
        .rotate({ y: 180, perspective: 1000 })
      }

      // Ripple effect on play
      if (this.showRipple && this.animationType === 'play') {
        Circle()
          .width(10)
          .height(10)
          .fill('#FFFFFF44')
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-50%' })
          .scale({ x: 5, y: 5 })
          .opacity(0)
          .animation({ duration: 400, curve: Curve.EaseOut })
      }

      // Score badge for point cards
      if (this.card && this.card.getPoints() > 0 && this.animationType !== 'play') {
        Text(`${this.card.getPoints()}`)
          .fontSize(9)
          .fontColor('#FFFFFF')
          .backgroundColor(this.card.getPoints() > 10 ? '#FF5252' : '#FF9800')
          .borderRadius(6)
          .width(14)
          .height(14)
          .textAlign(TextAlign.Center)
          .position({ x: 3, y: -3 })
      }
    }
    .width(this.cardWidth)
    .height(this.cardHeight)
    .scale(this.getScaleOptions())
    .opacity(this.getOpacity())
    .translate(this.getTranslate())
    .animation(this.getAnimationOptions())
    .onClick(() => {
      if (this.card && this.isPlayable && !this.isAnimating) {
        this.isPressed = true;
        this.clickedCardId = this.card.id;
        setTimeout(() => {
          this.isPressed = false;
        }, 150);
      }
    })
    .onHover((isHover: boolean) => {
      if (this.isPlayable && !this.isAnimating) {
        this.isHover = isHover;
      }
    })
  }

  getCardBgColor(): ResourceColor {
    if (this.isPressed) return '#E8F5E9';
    if (this.isSelected) return '#F1F8E9';
    if (this.isHover) return '#F5F5F5';
    return '#FFFFFF';
  }

  getBorderOptions(): BorderOptions {
    if (this.isSelected) {
      return { width: 3, color: '#00E676' };
    }
    if (!this.isPlayable && this.animationType !== 'play') {
      return { width: 1.5, color: '#CCCCCC' };
    }
    return { width: 2, color: '#212121' };
  }

  getShadowOptions(): ShadowOptions {
    if (this.isSelected || this.isHover) {
      return { radius: 12, color: '#00000044', offsetX: 0, offsetY: 4 };
    }
    if (this.animationType === 'play') {
      return { radius: 16, color: '#00000055', offsetX: 0, offsetY: 6 };
    }
    return { radius: 4, color: '#00000022', offsetX: 1, offsetY: 2 };
  }

  getScaleOptions(): ScaleOptions {
    if (this.animationType === 'play') {
      return { x: 1.3, y: 1.3 };
    }
    if (this.animationType === 'select') {
      return { x: 1.15, y: 1.15 };
    }
    if (this.isPressed) {
      return { x: 0.95, y: 0.95 };
    }
    let scaleX = 1;
    let scaleY = 1;
    if (this.isSelected) {
      scaleX = scaleY = 1.08;
    }
    if (this.isHover && !this.isSelected) {
      scaleX = scaleY = 1.12;
    }
    return { x: scaleX, y: scaleY };
  }

  getTranslate(): TranslateOptions {
    if (this.animationType === 'transfer') {
      return { x: this.transferOffsetX, y: this.transferOffsetY, z: 0 };
    }
    if (this.animationType === 'play') {
      return { x: 0, y: -50, z: 0 };
    }
    if (this.isSelected) {
      return { x: 0, y: -8, z: 0 };
    }
    return { x: 0, y: 0, z: 0 };
  }

  getOpacity(): number {
    if (this.animationType === 'play') return 0.7;
    if (!this.isPlayable && this.animationType === 'normal') return 0.45;
    return 1;
  }

  getAnimationOptions(): AnimationOptions {
    if (this.animationType === 'transfer') {
      return { duration: 500, curve: Curve.FastOutSlowIn };
    }
    if (this.animationType === 'play') {
      return { duration: 350, curve: Curve.EaseOut };
    }
    if (this.isPressed) {
      return { duration: 100, curve: Curve.EaseIn };
    }
    return { duration: 200, curve: Curve.EaseInOut };
  }

  getMarginOptions(): MarginOptions {
    return { top: 4 };
  }

  getBackBorderOptions(): BorderOptions {
    return { width: 2, color: '#FFFFFF44' };
  }

  getBackShadowOptions(): ShadowOptions {
    return { radius: 6, color: '#00000044', offsetX: 2, offsetY: 3 };
  }
}
