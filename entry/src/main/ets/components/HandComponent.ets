import { Card } from '../model/Card';
import { CardComponent } from './CardComponent';
import window from '@ohos.window';
import common from '@ohos.app.ability.common';

@Component
export struct HandComponent {
  @Prop cards: Card[] = [];
  @Prop selectedCards: Card[] = [];
  @Prop validCards: Card[] = [];
  @Prop isVertical: boolean = false;
  @Prop showBack: boolean = false;
  @Link clickedCardId: string;

  @State cardWidth: number = 60;
  @State cardHeight: number = 90;
  @State cardOverlap: number = -25;

  private context: common.UIAbilityContext | null = null;

  aboutToAppear() {
    this.context = getContext(this) as common.UIAbilityContext;
    this.calculateResponsiveSize();
  }

  build() {
    if (this.isVertical) {
      Column({ space: this.cardOverlap }) {
        ForEach(
          this.cards,
          (card: Card) => {
            CardComponent({
              card: card,
              isSelected: this.selectedCards.some(c => c.id === card.id),
              isPlayable: this.showBack || this.isCardPlayable(card),
              isFaceUp: !this.showBack,
              cardWidth: this.cardWidth,
              cardHeight: this.cardHeight,
              clickedCardId: this.clickedCardId
            });
          },
          (card: Card) => card.id
        );
      }
      .padding(10)
      .animation({ duration: 250, curve: Curve.EaseInOut })
    } else {
      Row({ space: this.cardOverlap }) {
        ForEach(
          this.cards,
          (card: Card) => {
            CardComponent({
              card: card,
              isSelected: this.selectedCards.some(c => c.id === card.id),
              isPlayable: this.showBack || this.isCardPlayable(card),
              isFaceUp: !this.showBack,
              cardWidth: this.cardWidth,
              cardHeight: this.cardHeight,
              clickedCardId: this.clickedCardId
            });
          },
          (card: Card) => card.id
        );
      }
      .padding(10)
      .animation({ duration: 250, curve: Curve.EaseInOut })
    }
  }

  isCardPlayable(card: Card): boolean {
    if (this.validCards.length === 0) return true;
    return this.validCards.some(c => c.id === card.id);
  }

  async calculateResponsiveSize() {
    if (!this.context) return;

    try {
      const win = await window.getLastWindow(this.context);
      const windowProperties: window.WindowProperties = win.getWindowProperties();
      const windowRect = windowProperties.windowRect;
      const screenWidth = px2vp(windowRect.width);
      const screenHeight = px2vp(windowRect.height);
      const isLandscape = screenWidth > screenHeight;

      if (screenWidth >= 768) {
        this.cardWidth = isLandscape ? 72 : 62;
        this.cardHeight = isLandscape ? 108 : 93;
        this.cardOverlap = isLandscape ? -32 : -26;
      } else if (screenWidth >= 600) {
        this.cardWidth = isLandscape ? 66 : 56;
        this.cardHeight = isLandscape ? 98 : 82;
        this.cardOverlap = isLandscape ? -28 : -22;
      } else {
        this.cardWidth = isLandscape ? 56 : 52;
        this.cardHeight = isLandscape ? 82 : 78;
        this.cardOverlap = isLandscape ? -24 : -22;
      }
    } catch (err) {
      console.error('获取窗口信息失败，使用默认尺寸:', JSON.stringify(err));
      this.cardWidth = 52;
      this.cardHeight = 78;
      this.cardOverlap = -22;
    }
  }
}
