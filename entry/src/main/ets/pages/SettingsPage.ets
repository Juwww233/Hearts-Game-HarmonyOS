import router from '@ohos.router';
import { GameSettings, Difficulty } from '../model/GameSettings';
import { SoundManager } from '../utils/SoundManager';

interface ShadowOptions {
  radius: number;
  color: ResourceColor;
  offsetX: number;
  offsetY: number;
}

@Entry
@Component
struct SettingsPage {
  private settings: GameSettings = GameSettings.getInstance();
  private soundManager: SoundManager = SoundManager.getInstance();
  @State difficultyIndex: number = 1;
  @State targetScore: number = 100;
  @State vibrationOn: boolean = true;
  @State soundOn: boolean = true;
  @State musicVolume: number = 0.5;
  @State hintsOn: boolean = true;
  @State animSpeed: number = 1.0;

  aboutToAppear(): void {
    this.loadSettings();
  }

  loadSettings(): void {
    switch (this.settings.difficulty) {
      case Difficulty.EASY:
        this.difficultyIndex = 0;
        break;
      case Difficulty.NORMAL:
        this.difficultyIndex = 1;
        break;
      case Difficulty.HARD:
        this.difficultyIndex = 2;
        break;
    }
    this.vibrationOn = this.settings.vibrationEnabled;
    this.soundOn = this.settings.soundEnabled;
    this.musicVolume = this.settings.musicVolume;
    this.targetScore = this.settings.targetScore;
    this.hintsOn = this.settings.showHints;
    this.animSpeed = this.settings.animationSpeed;
  }

  build() {
    Column() {
      this.buildHeader()

      Scroll() {
        Column({ space: 20 }) {
          this.buildDifficultySection()
          this.buildTargetScoreSection()
          this.buildGameplaySection()
          this.buildDisplaySection()
          this.buildAboutSection()

          // Reset button
          Button('恢复默认设置')
            .width('80%')
            .height(46)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#C62828')
            .borderRadius(23)
            .margin({ top: 20, bottom: 40 })
            .onClick(() => {
              this.settings.reset();
              this.loadSettings();
            })
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D2818')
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

      Text('设置')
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
  buildDifficultySection() {
    Column() {
      this.buildSectionTitle('🎮 游戏难度')

      Column({ space: 2 }) {
        this.buildDifficultyOption(0, '简单', 'AI 随机出牌，适合新手入门')
        this.buildDivider()
        this.buildDifficultyOption(1, '普通', 'AI 具备基本策略（推荐）')
        this.buildDivider()
        this.buildDifficultyOption(2, '困难', 'AI 会记牌和最优出牌策略')
      }
      .width('100%')
      .backgroundColor('#1B3B24')
      .borderRadius(14)
      .border({ width: 1, color: '#2E7D3244' })
      .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
    }
  }

  @Builder
  buildDifficultyOption(index: number, title: string, desc: string) {
    Row() {
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        Text(desc)
          .fontSize(12)
          .fontColor('#A5D6A7')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Radio({ value: `diff-${index}`, group: 'difficulty' })
        .checked(this.difficultyIndex === index)
        .radioStyle({
          checkedBackgroundColor: '#4CAF50',
        })
        .onChange((checked: boolean) => {
          if (checked) {
            this.difficultyIndex = index;
            this.settings.setDifficulty(
              index === 0 ? Difficulty.EASY :
              index === 1 ? Difficulty.NORMAL :
              Difficulty.HARD
            );
          }
        })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildTargetScoreSection() {
    Column() {
      this.buildSectionTitle('🏁 目标分数')

      Column() {
        Row() {
          Column() {
            Text('结束分数')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
            Text(`率先达到 ${this.targetScore} 分游戏结束`)
              .fontSize(12)
              .fontColor('#A5D6A7')
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Text(`${this.targetScore} 分`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD54F')
            .width(60)
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding(16)

        Slider({
          value: this.targetScore,
          min: 25,
          max: 200,
          step: 25,
          style: SliderStyle.InSet
        })
          .width('90%')
          .trackColor('#4CAF50')
          .selectedColor('#81C784')
          .padding({ left: 16, right: 16, bottom: 16 })
          .onChange((value: number) => {
            this.targetScore = value;
            this.settings.targetScore = value;
          })
      }
      .width('100%')
      .backgroundColor('#1B3B24')
      .borderRadius(14)
      .border({ width: 1, color: '#2E7D3244' })
      .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
    }
  }

  @Builder
  buildGameplaySection() {
    Column() {
      this.buildSectionTitle('⚙️ 游戏体验')

      Column({ space: 2 }) {
        this.buildToggleRow('震动反馈', '出牌和结算时触觉反馈', this.vibrationOn, (val: boolean) => {
          this.vibrationOn = val;
          this.settings.vibrationEnabled = val;
        })
        this.buildDivider()
        this.buildToggleRow('音效', '背景音乐与交互音效', this.soundOn, (val: boolean) => {
          this.soundOn = val;
          this.settings.soundEnabled = val;
          this.soundManager.refreshBgMusic();
        })
        this.buildDivider()
        this.buildMusicVolumeSlider()
        this.buildDivider()
        this.buildToggleRow('出牌提示', '高亮显示可出的合法手牌', this.hintsOn, (val: boolean) => {
          this.hintsOn = val;
          this.settings.showHints = val;
        })
      }
      .width('100%')
      .backgroundColor('#1B3B24')
      .borderRadius(14)
      .border({ width: 1, color: '#2E7D3244' })
      .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
    }
  }

  @Builder
  buildDisplaySection() {
    Column() {
      this.buildSectionTitle('🖥 显示')

      Column({ space: 2 }) {
        this.buildSpeedSlider()
        this.buildDivider()
        this.buildInfoRow('动画速度', `${Math.round(this.animSpeed * 100)}%`)
      }
      .width('100%')
      .backgroundColor('#1B3B24')
      .borderRadius(14)
      .border({ width: 1, color: '#2E7D3244' })
      .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
    }
  }

  @Builder
  buildMusicVolumeSlider() {
    Row() {
      Column() {
        Text('音乐音量')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        Text('调整背景音乐音量大小')
          .fontSize(12)
          .fontColor('#A5D6A7')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Slider({
        value: this.musicVolume,
        min: 0,
        max: 1.0,
        step: 0.05,
        style: SliderStyle.InSet
      })
        .width('35%')
        .trackColor('#4CAF50')
        .selectedColor('#81C784')
        .onChange((value: number) => {
          this.musicVolume = value;
          this.settings.musicVolume = value;
          this.soundManager.setMusicVolume(value);
        })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildSpeedSlider() {
    Row() {
      Column() {
        Text('动画速度')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        Text('调整游戏动画播放速度')
          .fontSize(12)
          .fontColor('#A5D6A7')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Slider({
        value: this.animSpeed,
        min: 0.5,
        max: 2.0,
        step: 0.25,
        style: SliderStyle.InSet
      })
        .width('35%')
        .trackColor('#4CAF50')
        .selectedColor('#81C784')
        .onChange((value: number) => {
          this.animSpeed = value;
          this.settings.animationSpeed = value;
        })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildAboutSection() {
    Column() {
      this.buildSectionTitle('ℹ 关于')

      Column() {
        this.buildInfoRow('游戏名称', '红心大战 Hearts')
        this.buildDivider()
        this.buildInfoRow('版本', 'v2.0')
        this.buildDivider()
        this.buildInfoRow('平台', 'HarmonyOS')
        this.buildDivider()
        this.buildInfoRow('开发框架', 'ArkTS + ArkUI')
      }
      .width('100%')
      .backgroundColor('#1B3B24')
      .borderRadius(14)
      .border({ width: 1, color: '#2E7D3244' })
      .shadow({ radius: 8, color: '#00000033', offsetX: 0, offsetY: 3 })
    }
  }

  @Builder
  buildSectionTitle(title: string) {
    Text(title)
      .fontSize(18)
      .fontWeight(FontWeight.Bold)
      .fontColor('#C8E6C9')
      .margin({ bottom: 12 })
      .width('100%')
  }

  @Builder
  buildToggleRow(label: string, desc: string, isOn: boolean, callback: (val: boolean) => void) {
    Row() {
      Column() {
        Text(label)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        Text(desc)
          .fontSize(12)
          .fontColor('#A5D6A7')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .selectedColor('#4CAF50')
        .switchPointColor('#FFFFFF')
        .onChange((checked: boolean) => {
          callback(checked);
        })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildInfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor('#A5D6A7')
      Blank()
      Text(value)
        .fontSize(15)
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildDivider() {
    Divider()
      .color('#FFFFFF11')
      .width('90%')
  }
}
