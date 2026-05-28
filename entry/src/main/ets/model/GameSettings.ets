export enum Difficulty {
  EASY = 'easy',
  NORMAL = 'normal',
  HARD = 'hard'
}

export class GameSettings {
  private static instance: GameSettings;

  difficulty: Difficulty = Difficulty.NORMAL;
  targetScore: number = 100;
  vibrationEnabled: boolean = true;
  soundEnabled: boolean = true;
  musicVolume: number = 0.5;
  isDarkTheme: boolean = false;
  showHints: boolean = true;
  animationSpeed: number = 1.0;

  static getInstance(): GameSettings {
    if (!GameSettings.instance) {
      GameSettings.instance = new GameSettings();
    }
    return GameSettings.instance;
  }

  setDifficulty(level: Difficulty): void {
    this.difficulty = level;
  }

  getDifficultyLabel(): string {
    switch (this.difficulty) {
      case Difficulty.EASY:
        return '简单';
      case Difficulty.NORMAL:
        return '普通';
      case Difficulty.HARD:
        return '困难';
      default:
        return '普通';
    }
  }

  getDifficultyDesc(): string {
    switch (this.difficulty) {
      case Difficulty.EASY:
        return 'AI 随机出牌，适合新手';
      case Difficulty.NORMAL:
        return 'AI 具备基本策略';
      case Difficulty.HARD:
        return 'AI 会记牌和最优出牌';
      default:
        return '';
    }
  }

  toggleVibration(): void {
    this.vibrationEnabled = !this.vibrationEnabled;
  }

  toggleSound(): void {
    this.soundEnabled = !this.soundEnabled;
  }

  toggleTheme(): void {
    this.isDarkTheme = !this.isDarkTheme;
  }

  toggleHints(): void {
    this.showHints = !this.showHints;
  }

  reset(): void {
    this.difficulty = Difficulty.NORMAL;
    this.targetScore = 100;
    this.vibrationEnabled = true;
    this.soundEnabled = true;
    this.musicVolume = 0.5;
    this.isDarkTheme = false;
    this.showHints = true;
    this.animationSpeed = 1.0;
  }
}
