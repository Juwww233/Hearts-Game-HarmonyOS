import { HeartsGame, Play } from '../model/HeartsGame';
import { Card } from '../model/Card';
import { Player } from '../model/Player';
import { GameSettings } from '../model/GameSettings';
import { SoundManager, HapticType } from '../utils/SoundManager';
import { HandComponent } from '../components/HandComponent';
import { PlayerInfoComponent } from '../components/PlayerInfoComponent';
import { TrickAreaComponent } from '../components/TrickAreaComponent';
import router from '@ohos.router';
import common from '@ohos.app.ability.common';

interface MarginOptions {
  top?: number;
  bottom?: number;
  left?: number;
  right?: number;
}

interface ShadowOptions {
  radius: number;
  color: ResourceColor;
  offsetX: number;
  offsetY: number;
}

@Entry
@Component
struct HeartsGamePage {
  private game: HeartsGame = new HeartsGame();
  private settings: GameSettings = GameSettings.getInstance();
  private soundManager: SoundManager = SoundManager.getInstance();

  @State selectedCards: Card[] = [];
  @State gamePhase: string = 'passing';
  @State currentPlayerIndex: number = 0;
  @State roundNumber: number = 0;
  @State trickCards: Play[] = [];
  @State playerHands: Card[][] = [[], [], [], []];
  @State playerScores: number[] = [0, 0, 0, 0];
  @State playerRoundScores: number[] = [0, 0, 0, 0];
  @State playerNames: string[] = ['玩家', '电脑1', '电脑2', '电脑3'];
  @State showRoundEnd: boolean = false;
  @State showGameEnd: boolean = false;
  @State cardAnimation: boolean = false;
  @State lastPlayedCard: Card | null = null;
  @State trickWinnerIndex: number = -1;
  @State heartsBroken: boolean = false;
  @State isDarkTheme: boolean = false;
  @State showPassDirection: boolean = false;
  @State toastMessage: string = '';
  @State showToast: boolean = false;
  @State isShooter: boolean = false;
  @State trickWinnerName: string = '';
  @State @Watch('onCardClicked') clickedCardId: string = '';

  aboutToAppear(): void {
    this.isDarkTheme = this.settings.isDarkTheme;
    this.game.startNewGame();
    this.syncGameState();
    const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    this.soundManager.initAudio(ctx);
  }

  aboutToDisappear(): void {
    this.soundManager.release();
  }

  syncGameState(): void {
    this.selectedCards = [...this.game.selectedCards];
    this.gamePhase = this.game.gamePhase;
    this.currentPlayerIndex = this.game.currentPlayerIndex;
    this.roundNumber = this.game.roundNumber;
    this.trickCards = [...this.game.currentTrick.cards];
    this.playerHands = this.game.players.map(p => [...p.hand]);
    this.playerScores = this.game.players.map(p => p.score);
    this.playerRoundScores = this.game.players.map(p => p.roundScore);
    this.heartsBroken = this.game.heartsBroken;
  }

  findCardById(cardId: string): Card | null {
    for (const hand of this.playerHands) {
      for (const card of hand) {
        if (card.id === cardId) {
          return card;
        }
      }
    }
    return null;
  }

  onCardClicked(): void {
    if (!this.clickedCardId) return;
    const card = this.findCardById(this.clickedCardId);
    if (!card) {
      this.clickedCardId = '';
      return;
    }

    if (this.gamePhase === 'passing') {
      const wasSelected = this.selectedCards.some(c => c.id === card.id);
      this.game.selectCard(card);
      this.syncGameState();
      if (!wasSelected && this.selectedCards.some(c => c.id === card.id)) {
        this.soundManager.playCardSelect();
      } else if (wasSelected) {
        this.soundManager.playCardDeselect();
      }
    } else if (this.gamePhase === 'playing' && this.currentPlayerIndex === 0) {
      if (this.trickCards.length >= 4) {
        this.clickedCardId = '';
        return;
      }
      const result = this.game.playCard(card);
      if (result) {
        this.soundManager.playCardPlay();
        this.lastPlayedCard = card;
        this.cardAnimation = true;
        this.syncGameState();
        setTimeout(async () => {
          this.cardAnimation = false;
          if (this.trickCards.length === 4) {
            await this.delay(1000);
            this.game.finishTrick();
            this.syncGameState();
            if (this.currentPlayerIndex !== 0 || this.game.gamePhase !== 'playing') {
              this.processAITurns();
            }
          } else {
            if (this.currentPlayerIndex !== 0) {
              this.processAITurns();
            }
          }
        }, 500);
      }
    }
    this.clickedCardId = '';
  }

  async processAITurns(): Promise<void> {
    const animSpeed = this.settings.animationSpeed;
    const delayMs = Math.round(600 / animSpeed);

    while (this.game.gamePhase === 'playing' && this.game.currentPlayerIndex !== 0) {
      await this.delay(delayMs);
      const aiCard = this.game.getAIPlay();
      this.game.playCard(aiCard);
      this.syncGameState();

      if (this.trickCards.length === 4) {
        break;
      }
    }

    if (this.trickCards.length === 4) {
      await this.delay(1200);
      this.game.finishTrick();
      this.syncGameState();

      if (this.game.gamePhase === 'playing' && this.currentPlayerIndex !== 0) {
        this.processAITurns();
      }
    }

    if (this.game.gamePhase === 'roundEnd') {
      const shooter = this.game.getShooter();
      if (shooter) {
        this.soundManager.playShootTheMoon();
        this.isShooter = true;
      } else {
        this.soundManager.playRoundEnd();
      }
      this.syncGameState();
      setTimeout(() => {
        this.showRoundEnd = true;
      }, 600);
    } else if (this.game.gamePhase === 'gameEnd') {
      this.soundManager.playGameEnd();
      this.syncGameState();
      this.showGameEnd = true;
    }
  }

  delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  handlePassCards(): void {
    if (this.game.canPassCards()) {
      this.soundManager.playPassCards();
      this.showToastMessage('牌已传出！');
      this.game.passCards();
      this.syncGameState();
      // If human goes first, no AI turns needed
      if (this.game.currentPlayerIndex !== 0) {
        this.processAITurns();
      }
    }
  }

  handleNextRound(): void {
    this.soundManager.playCardSelect();
    this.game.roundNumber++;
    this.game.startNewRound();
    this.syncGameState();
    this.showRoundEnd = false;
    this.trickWinnerIndex = -1;
    this.isShooter = false;
    // Start AI turns if AI goes first
    if (this.game.gamePhase === 'playing' && this.game.currentPlayerIndex !== 0) {
      this.processAITurns();
    } else if (this.game.gamePhase === 'passing') {
      this.showPassDirection = true;
      setTimeout(() => {
        this.showPassDirection = false;
      }, 2500);
    }
  }

  handleNewGame(): void {
    this.soundManager.playCardSelect();
    this.game.startNewGame();
    this.syncGameState();
    this.showGameEnd = false;
    this.trickWinnerIndex = -1;
    this.isShooter = false;
    if (this.game.gamePhase === 'passing') {
      this.showPassDirection = true;
      setTimeout(() => {
        this.showPassDirection = false;
      }, 2500);
    }
  }

  getValidCards(): Card[] {
    if (this.gamePhase === 'passing') {
      return this.playerHands[0];
    }
    return this.game.getValidCardsForCurrentPlayer();
  }

  build() {
    Stack() {
      Column() {
        this.buildHeader()

        Column() {
          // 顶部玩家 电脑2
          Row() {
            PlayerInfoComponent({
              player: this.buildPlayer(2),
              isCurrentPlayer: this.currentPlayerIndex === 2,
              isTrickWinner: false,
              heartsBroken: this.heartsBroken,
              isDarkTheme: this.isDarkTheme
            })
              .width(160)
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')
          .padding({ top: 2, bottom: 2 })

          // 电脑2 手牌
          Stack() {
            HandComponent({
              cards: this.playerHands[2].slice(0, 5),
              selectedCards: [],
              validCards: [],
              isVertical: false,
              showBack: true,
              clickedCardId: this.clickedCardId
            })

            Text(this.playerHands[2].length.toString())
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#fff')
              .backgroundColor('#00000099')
              .border({ width: 1, color: '#ffffff33' })
              .borderRadius(6)
              .padding({ left: 5, right: 5, top: 2, bottom: 2 })
              .offset({ x: 150, y: 0 })
              .margin({ left: 6 })
          }
          .padding({ top: 2, bottom: 2, left: 4, right: 4 })

          Row() {
            // 电脑3
            Column() {
              PlayerInfoComponent({
                player: this.buildPlayer(3),
                isCurrentPlayer: this.currentPlayerIndex === 3,
                isTrickWinner: false,
                heartsBroken: this.heartsBroken,
                isDarkTheme: this.isDarkTheme
              })
              Blank()
              Column() {
                HandComponent({
                  cards: this.playerHands[3].slice(0, 3),
                  selectedCards: [],
                  validCards: [],
                  isVertical: true,
                  showBack: true,
                  clickedCardId: this.clickedCardId
                })

                Text(this.playerHands[3].length.toString())
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#fff')
                  .backgroundColor('#00000099')
                  .border({ width: 1, color: '#ffffff33' })
                  .borderRadius(6)
                  .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                  .margin({ top: 5 })
              }
              .alignItems(HorizontalAlign.Center)
              .padding({ top: 2, bottom: 2, left: 4, right: 4 })
            }
            .layoutWeight(1)

            this.buildTrickArea()

            // 电脑1
            Column() {
              PlayerInfoComponent({
                player: this.buildPlayer(1),
                isCurrentPlayer: this.currentPlayerIndex === 1,
                isTrickWinner: false,
                heartsBroken: this.heartsBroken,
                isDarkTheme: this.isDarkTheme
              })
              Blank()
              Column() {
                HandComponent({
                  cards: this.playerHands[1].slice(0, 3),
                  selectedCards: [],
                  validCards: [],
                  isVertical: true,
                  showBack: true,
                  clickedCardId: this.clickedCardId
                })

                Text(this.playerHands[1].length.toString())
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#fff')
                  .backgroundColor('#00000099')
                  .border({ width: 1, color: '#ffffff33' })
                  .borderRadius(6)
                  .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                  .margin({ top: 5 })
              }
              .alignItems(HorizontalAlign.Center)
              .padding({ top: 2, bottom: 2, left: 4, right: 4 })
            }
            .layoutWeight(1)
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)

          this.buildPlayerHand()
        }
        .layoutWeight(1)

        this.buildFooter()
      }
      .width('100%')
      .height('100%')

      // 传牌方向提示
      if (this.showPassDirection && this.gamePhase === 'passing') {
        this.buildPassDirectionToast()
      }

      // Toast 消息
      if (this.showToast) {
        this.buildToast()
      }

      // 弹窗
      if (this.showRoundEnd) {
        this.buildRoundEndDialog()
      }

      if (this.showGameEnd) {
        this.buildGameEndDialog()
      }
    }
    .backgroundColor(this.isDarkTheme ? '#121212' : '#14532D')
  }

  buildPlayer(id: number): Player {
    const p = new Player(id, this.playerNames[id], id === 0);
    p.score = this.playerScores[id];
    p.roundScore = this.playerRoundScores[id];
    return p;
  }

  @Builder
  buildHeader() {
    Row() {
      Button('←')
        .width(42)
        .height(42)
        .fontSize(22)
        .fontColor('#FFFFFF')
        .backgroundColor('#00000066')
        .borderRadius(21)
        .onClick(() => {
          this.soundManager.playCardSelect();
          router.back();
        })

      Column() {
        Text('♥ Hearts')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

        Row({ space: 6 }) {
          Text(`第 ${this.roundNumber + 1} 轮`)
            .fontSize(12)
            .fontColor('#DDDDDD')
          Text('·')
            .fontSize(12)
            .fontColor('#666666')
          Text(`难度: ${this.settings.getDifficultyLabel()}`)
            .fontSize(12)
            .fontColor('#81C784')
          Text('·')
            .fontSize(12)
            .fontColor('#666666')
          Text(`目标: ${this.settings.targetScore}分`)
            .fontSize(12)
            .fontColor('#FFD54F')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)

      Button(this.isDarkTheme ? '🌙' : '☀️')
        .width(42)
        .height(42)
        .fontSize(10)
        .backgroundColor('#2E7D32')
        .borderRadius(21)
        .onClick(() => {
          this.isDarkTheme = !this.isDarkTheme;
          this.settings.isDarkTheme = this.isDarkTheme;
          this.soundManager.playCardSelect();
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#00000033')
  }

  @Builder
  buildTrickArea() {
    Stack() {
      Column() {
        TrickAreaComponent({
          trickCards: this.trickCards
        })

        if (this.trickCards.length > 0) {
          Text(`${this.trickCards.length}/4`)
            .fontSize(11)
            .fontColor('#FFFFFF88')
            .margin({ top: 8 })
        }
      }
      .width(220)
      .height(220)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.isDarkTheme ? '#0A2E1A' : '#0B3D2E')
      .borderRadius(140)
      .border({ width: 3, color: '#FFFFFF22' })
      .shadow({ radius: 30, color: '#00000088', offsetX: 0, offsetY: 10 })
    }
    .alignContent(Alignment.Center)
  }

  @Builder
  buildFooter() {
    Column() {
      if (this.gamePhase === 'passing') {
        Row() {
          // 已选牌数量
          Row() {
            Text('已选')
              .fontSize(15)
              .fontColor('#ffffffcc')
            Text(`${this.selectedCards.length}/3`)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#fff')
              .backgroundColor(
                this.selectedCards.length === 3 ? '#4CAF50' :
                this.selectedCards.length >= 1 ? '#FFA726' : '#757575'
              )
              .borderRadius(6)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .margin({ left: 6 })
          }

          Text(this.game.getPassDirectionLabel())
            .fontSize(13)
            .fontColor('#C8E6C9')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Button('传牌 →')
            .width(86)
            .height(38)
            .fontSize(15)
            .backgroundColor(this.selectedCards.length === 3 ? '#2E7D32' : '#555555')
            .enabled(this.selectedCards.length === 3)
            .borderRadius(8)
            .onClick(() => this.handlePassCards())
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      } else if (this.gamePhase === 'playing') {
        Row() {
          Text(this.heartsBroken ? '💔 心已碎' : '❤ 心未碎')
            .fontSize(13)
            .fontColor(this.heartsBroken ? '#FF5252' : '#C8E6C9')
            .backgroundColor(this.isDarkTheme ? '#1B1B1B88' : '#FFFFFF11')
            .borderRadius(12)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })

          Blank()

          Text(this.game.getCurrentPlayer().name)
            .fontSize(13)
            .fontColor('#FFFFFF')
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 18 })
  }

  @Builder
  buildPlayerHand() {
    Column() {
      Text(this.getGamePhaseText())
        .fontSize(13)
        .fontColor('#FFFFFFCC')
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 4, bottom: 4 })

      Row() {
        PlayerInfoComponent({
          player: this.buildPlayer(0),
          isCurrentPlayer: this.currentPlayerIndex === 0,
          isTrickWinner: false,
          heartsBroken: this.heartsBroken,
          isDarkTheme: this.isDarkTheme
        })

        Blank()
      }
      .width('60%')
      .padding({ left: 4, right: 4, top: 2 })

      Scroll() {
        HandComponent({
          cards: this.playerHands[0],
          selectedCards: this.selectedCards,
          validCards: this.getValidCards(),
          isVertical: false,
          showBack: false,
          clickedCardId: this.clickedCardId
        })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .height(80)
    }
    .width('100%')
    .padding({ bottom: 10 })
    .backgroundColor('#00000022')
  }

  @Builder
  buildRoundEndDialog() {
    Stack() {
      Column() {
        // 标题区
        Column() {
          Text(this.isShooter ? '🌙 全收成功！' : '本轮结束')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isShooter ? '#FFD54F' : '#333333')
            .margin({ bottom: 4 })

          if (this.isShooter) {
            Text('有人完成了全收！其他玩家各得 26 分')
              .fontSize(13)
              .fontColor('#FF5252')
              .margin({ bottom: 12 })
          }
        }

        // 玩家得分列表
        Column({ space: 8 }) {
          ForEach(this.playerNames, (name: string, index: number) => {
            Row() {
              Text(this.getPlayerEmoji(index))
                .fontSize(20)
                .margin({ right: 8 })

              Text(name)
                .fontSize(16)
                .fontWeight(index === 0 ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(index === 0 ? '#388E3C' : '#333333')
                .layoutWeight(1)

              Column() {
                Text(`${this.playerScores[index]} 分`)
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.getScoreColor(index))

                if (this.playerRoundScores[index] > 0) {
                  Text(`本轮 +${this.playerRoundScores[index]}`)
                    .fontSize(12)
                    .fontColor('#FF5252')
                }
              }
              .alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding(10)
            .backgroundColor(index === 0 ? '#E8F5E9' : '#F5F5F5')
            .borderRadius(10)
            .border({
              width: this.isShooter && this.playerRoundScores[index] === 0 ? 2 : 0,
              color: '#FFD54F'
            })
          })
        }
        .margin({ bottom: 20 })

        // 下一轮按钮
        Button('▶ 开始下一轮')
          .width('100%')
          .height(48)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#4CAF50')
          .fontColor('#FFFFFF')
          .borderRadius(24)
          .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 4 })
          .onClick(() => this.handleNextRound())
      }
      .width(320)
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 30, color: '#00000066', offsetX: 0, offsetY: 15 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#00000088')
    .zIndex(9999)
    .onClick(() => {
      // Prevent accidental close
    })
  }

  @Builder
  buildGameEndDialog() {
    Stack() {
      Column() {
        Text('👑')
          .fontSize(48)
          .margin({ bottom: 8 })

        Text('游戏结束')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 4 })

        Text(this.getWinnerIndex() === 0 ? '🎉 恭喜你获胜！' : `${this.playerNames[this.getWinnerIndex()]} 获胜`)
          .fontSize(18)
          .fontColor(this.getWinnerIndex() === 0 ? '#4CAF50' : '#FF9800')
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 16 })

        Column({ space: 6 }) {
          ForEach(this.getRankedIndices(), (idx: number, forEachIndex: number) => {
            Row() {
              Text(`#${forEachIndex + 1}`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(forEachIndex === 0 ? '#FFD54F' : forEachIndex === 1 ? '#BDBDBD' : '#CD853F')
                .width(36)
                .textAlign(TextAlign.Center)

              Text(this.getPlayerEmoji(idx))
                .fontSize(18)
                .margin({ left: 4, right: 8 })

              Text(this.playerNames[idx])
                .fontSize(16)
                .fontWeight(idx === 0 ? FontWeight.Bold : FontWeight.Normal)
                .layoutWeight(1)

              Text(`${this.playerScores[idx]} 分`)
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.getScoreColor(idx))
            }
            .width('100%')
            .padding(10)
            .backgroundColor(
              forEachIndex === 0 ? '#FFF8E1' :
              idx === 0 ? '#E8F5E9' : '#F5F5F5'
            )
            .borderRadius(10)
            .border({
              width: forEachIndex === 0 ? 2 : 0,
              color: '#FFD54F'
            })
          }, (rankedIdx: number) => `ranked-${rankedIdx}`)
        }
        .margin({ bottom: 20 })

        // 统计信息
        Text(`共进行 ${this.game.roundNumber + 1} 轮`)
          .fontSize(13)
          .fontColor('#999999')
          .margin({ bottom: 16 })

        // 按钮
        Row({ space: 12 }) {
          Button('回主页')
            .layoutWeight(1)
            .height(46)
            .fontSize(15)
            .backgroundColor('#E0E0E0')
            .fontColor('#333333')
            .borderRadius(23)
            .onClick(() => {
              this.soundManager.playCardSelect();
              router.back();
            })

          Button('再来一局')
            .layoutWeight(1)
            .height(46)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .backgroundColor('#4CAF50')
            .fontColor('#FFFFFF')
            .borderRadius(23)
            .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 4 })
            .onClick(() => this.handleNewGame())
        }
        .width('100%')
      }
      .width(320)
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 30, color: '#00000066', offsetX: 0, offsetY: 15 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#00000088')
    .zIndex(9999)
  }

  @Builder
  buildPassDirectionToast() {
    Column() {
      Row({ space: 6 }) {
        Text('↗')
          .fontSize(18)
          .fontColor('#FFFFFF')
        Text(this.game.getPassDirectionLabel())
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor('#000000CC')
      .borderRadius(20)
    }
    .position({ x: '50%', y: '40%' })
    .translate({ x: '-50%', y: 0 })
    .opacity(this.showPassDirection ? 1 : 0)
    .animation({ duration: 400, curve: Curve.EaseOut })
    .zIndex(99)
  }

  @Builder
  buildToast() {
    Text(this.toastMessage)
      .fontSize(14)
      .fontColor('#FFFFFF')
      .backgroundColor('#000000CC')
      .borderRadius(16)
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .position({ x: '50%', y: '15%' })
      .translate({ x: '-50%', y: 0 })
      .opacity(this.showToast ? 1 : 0)
      .animation({ duration: 300, curve: Curve.EaseOut })
      .zIndex(99)
  }

  getWinnerIndex(): number {
    let winner = 0;
    for (let i = 1; i < 4; i++) {
      if (this.playerScores[i] < this.playerScores[winner]) {
        winner = i;
      }
    }
    return winner;
  }

  getRankedIndices(): number[] {
    const indices = [0, 1, 2, 3];
    indices.sort((a, b) => this.playerScores[a] - this.playerScores[b]);
    return indices;
  }

  getPlayerEmoji(index: number): string {
    return index === 0 ? '😎' : '🤖';
  }

  getScoreColor(index: number): ResourceColor {
    const score = this.playerScores[index];
    if (score === 0) return '#4CAF50';
    if (score < 30) return '#FFA726';
    if (score < 60) return '#FF7043';
    return '#FF5252';
  }

  getGamePhaseText(): string {
    switch (this.gamePhase) {
      case 'passing':
        return `请选择 3 张牌传给其他玩家 — ${this.game.getPassDirectionLabel()}`;
      case 'playing':
        return this.currentPlayerIndex === 0 ? '轮到你出牌' : '等待其他玩家出牌...';
      case 'roundEnd':
        return '本轮结束';
      case 'gameEnd':
        return '游戏结束';
      default:
        return '';
    }
  }

  showToastMessage(msg: string): void {
    this.toastMessage = msg;
    this.showToast = true;
    setTimeout(() => {
      this.showToast = false;
    }, 1500);
  }

  getBottomMargin(value: number): MarginOptions {
    return { bottom: value };
  }

  getTopMargin(value: number): MarginOptions {
    return { top: value };
  }

  getDialogShadowOptions(): ShadowOptions {
    return { radius: 20, color: '#00000055', offsetX: 0, offsetY: 10 };
  }
}
