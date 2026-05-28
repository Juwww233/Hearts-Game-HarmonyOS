import { Card, Suit, Rank } from './Card';
import { Player } from './Player';
import { GameSettings, Difficulty } from './GameSettings';

export interface Play {
  playerId: number;
  card: Card;
}

interface ScoredCard {
  card: Card;
  score: number;
}

interface SuitCount {
  suit: Suit;
  count: number;
}

export class Trick {
  cards: Play[];
  leadSuit: Suit | null;
  currentPlayerIndex: number;

  constructor() {
    this.cards = [];
    this.leadSuit = null;
    this.currentPlayerIndex = 0;
  }

  addCard(playerId: number, card: Card): void {
    if (this.cards.length === 0) {
      this.leadSuit = card.suit;
    }
    const play: Play = {
      playerId: playerId,
      card: card
    };
    this.cards.push(play);
  }

  getWinner(): number {
    if (this.cards.length === 0) return -1;

    const leadSuit = this.leadSuit;
    let highestRank = -1;
    let winnerId = -1;

    for (const play of this.cards) {
      if (play.card.suit === leadSuit && play.card.rank > highestRank) {
        highestRank = play.card.rank;
        winnerId = play.playerId;
      }
    }

    return winnerId;
  }

  getPoints(): number {
    return this.cards.reduce((sum, play) => sum + play.card.getPoints(), 0);
  }
}

export class HeartsGame {
  players: Player[];
  deck: Card[];
  currentTrick: Trick;
  currentPlayerIndex: number;
  roundNumber: number;
  heartsBroken: boolean;
  isFirstTrick: boolean;
  gamePhase: 'passing' | 'playing' | 'roundEnd' | 'gameEnd';
  selectedCards: Card[];
  passDirection: 'left' | 'right' | 'across' | 'none';
  trickNumber: number;
  cardsPlayedInRound: Card[];
  private settings: GameSettings;

  constructor() {
    this.settings = GameSettings.getInstance();
    this.players = [
      new Player(0, '玩家', true),
      new Player(1, '电脑1'),
      new Player(2, '电脑2'),
      new Player(3, '电脑3')
    ];
    this.deck = [];
    this.currentTrick = new Trick();
    this.currentPlayerIndex = 0;
    this.roundNumber = 0;
    this.heartsBroken = false;
    this.isFirstTrick = true;
    this.gamePhase = 'passing';
    this.selectedCards = [];
    this.passDirection = 'left';
    this.trickNumber = 0;
    this.cardsPlayedInRound = [];
  }

  createDeck(): void {
    this.deck = [];
    const suits: Suit[] = [Suit.Spades, Suit.Hearts, Suit.Diamonds, Suit.Clubs];
    const ranks: Rank[] = [Rank.Two, Rank.Three, Rank.Four, Rank.Five, Rank.Six, Rank.Seven, Rank.Eight, Rank.Nine, Rank.Ten, Rank.Jack, Rank.Queen, Rank.King, Rank.Ace];

    for (const suit of suits) {
      for (const rank of ranks) {
        this.deck.push(new Card(suit, rank));
      }
    }
  }

  shuffleDeck(): void {
    for (let i = this.deck.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = this.deck[i];
      this.deck[i] = this.deck[j];
      this.deck[j] = temp;
    }
  }

  dealCards(): void {
    this.createDeck();
    this.shuffleDeck();

    for (const player of this.players) {
      player.hand = [];
      player.roundScore = 0;
    }

    for (let i = 0; i < 52; i++) {
      this.players[i % 4].addCard(this.deck[i]);
    }

    for (const player of this.players) {
      player.sortHand();
    }

    this.findStartingPlayer();
  }

  findStartingPlayer(): void {
    for (let i = 0; i < 4; i++) {
      if (this.players[i].hasCard(Suit.Clubs, Rank.Two)) {
        this.currentPlayerIndex = i;
        break;
      }
    }
  }

  startNewGame(): void {
    for (const player of this.players) {
      player.score = 0;
    }
    this.roundNumber = 0;
    this.startNewRound();
  }

  startNewRound(): void {
    this.heartsBroken = false;
    this.isFirstTrick = true;
    this.currentTrick = new Trick();
    this.selectedCards = [];
    this.trickNumber = 0;
    this.cardsPlayedInRound = [];
    this.dealCards();

    if (this.roundNumber % 4 === 3) {
      this.gamePhase = 'playing';
    } else {
      this.gamePhase = 'passing';
      this.setPassDirection();
    }
  }

  setPassDirection(): void {
    const directions: Array<'left' | 'right' | 'across'> = ['left', 'right', 'across'];
    this.passDirection = directions[this.roundNumber % 3];
  }

  getPassDirectionLabel(): string {
    switch (this.passDirection) {
      case 'left':
        return '向左传 (→电脑1)';
      case 'right':
        return '向右传 (→电脑3)';
      case 'across':
        return '对家传 (→电脑2)';
      case 'none':
        return '不传牌';
      default:
        return '';
    }
  }

  passCards(): void {
    const offset = this.getPassOffset();
    const allPassedCards: Card[][] = [[], [], [], []];

    const aiSelectedCards: Card[][] = [[], [], [], []];
    aiSelectedCards[0] = [...this.selectedCards];

    for (let i = 1; i < 4; i++) {
      aiSelectedCards[i] = this.getAIPassCards(i);
    }

    for (let i = 0; i < 4; i++) {
      const targetPlayer = (i + offset) % 4;
      allPassedCards[targetPlayer] = [...aiSelectedCards[i]];
      this.players[i].hand = this.players[i].hand.filter(
        card => !aiSelectedCards[i].some(sc => sc.id === card.id)
      );
    }

    for (let i = 0; i < 4; i++) {
      for (const card of allPassedCards[i]) {
        this.players[i].addCard(card);
      }
      this.players[i].sortHand();
    }

    this.selectedCards = [];
    this.gamePhase = 'playing';
  }

  getAIPassCards(playerIndex: number): Card[] {
    if (this.settings.difficulty === Difficulty.EASY) {
      return this.getRandomPassCards(playerIndex);
    } else if (this.settings.difficulty === Difficulty.HARD) {
      return this.getOptimalPassCards(playerIndex);
    }
    return this.getSmartPassCards(playerIndex);
  }

  getRandomPassCards(playerIndex: number): Card[] {
    const cards = [...this.players[playerIndex].hand];
    const shuffled = cards.sort(() => Math.random() - 0.5);
    return shuffled.slice(0, 3);
  }

  getSmartPassCards(playerIndex: number): Card[] {
    const hand = [...this.players[playerIndex].hand];
    const scored: ScoredCard[] = [];
    for (const c of hand) {
      const item: ScoredCard = { card: c, score: this.passScore(c) };
      scored.push(item);
    }
    scored.sort((a, b) => b.score - a.score);
    return scored.slice(0, 3).map(s => s.card);
  }

  getOptimalPassCards(playerIndex: number): Card[] {
    const hand = [...this.players[playerIndex].hand];
    const scored: ScoredCard[] = [];
    for (const c of hand) {
      const item: ScoredCard = { card: c, score: this.passScore(c) };
      scored.push(item);
    }

    const suitCounts: SuitCount[] = this.buildSuitCounts(hand);

    for (const item of scored) {
      const count = this.getSuitCount(suitCounts, item.card.suit);
      if (count <= 3) {
        item.score += 2;
      }
      if (item.card.rank === Rank.Ace || item.card.rank === Rank.King) {
        item.score += 1;
      }
    }

    scored.sort((a, b) => b.score - a.score);
    return scored.slice(0, 3).map(s => s.card);
  }

  buildSuitCounts(hand: Card[]): SuitCount[] {
    const suits: Suit[] = [Suit.Spades, Suit.Hearts, Suit.Diamonds, Suit.Clubs];
    const counts: SuitCount[] = [];
    for (const suit of suits) {
      let count = 0;
      for (const card of hand) {
        if (card.suit === suit) {
          count++;
        }
      }
      const item: SuitCount = { suit: suit, count: count };
      counts.push(item);
    }
    return counts;
  }

  getSuitCount(counts: SuitCount[], suit: Suit): number {
    for (const item of counts) {
      if (item.suit === suit) {
        return item.count;
      }
    }
    return 0;
  }

  passScore(card: Card): number {
    let score = 0;
    if (card.suit === Suit.Spades && card.rank === Rank.Queen) {
      score += 20; // Highest priority to pass
    }
    if (card.suit === Suit.Hearts) {
      score += 3;
      if (card.rank >= Rank.Ten) {
        score += 3; // High hearts extra dangerous
      }
    }
    if (card.suit === Suit.Spades && card.rank >= Rank.Ten) {
      score += 2; // High spades dangerous
    }
    return score;
  }

  getPassOffset(): number {
    switch (this.passDirection) {
      case 'left':
        return 1;
      case 'right':
        return 3;
      case 'across':
        return 2;
      default:
        return 0;
    }
  }

  playCard(card: Card): boolean {
    const player = this.players[this.currentPlayerIndex];
    const validCards = player.getValidCards(
      this.currentTrick.leadSuit,
      this.isFirstTrick,
      this.heartsBroken
    );

    if (!validCards.some(c => c.id === card.id)) {
      return false;
    }

    player.removeCard(card);
    this.currentTrick.addCard(player.id, card);
    this.cardsPlayedInRound.push(card);

    if (card.suit === Suit.Hearts) {
      this.heartsBroken = true;
    }

    if (this.currentTrick.cards.length < 4) {
      this.currentPlayerIndex = (this.currentPlayerIndex + 1) % 4;
    }

    return true;
  }

  finishTrick(): void {
    const winnerId = this.currentTrick.getWinner();
    const points = this.currentTrick.getPoints();
    this.players[winnerId].roundScore += points;

    this.currentPlayerIndex = winnerId;
    this.currentTrick = new Trick();
    this.isFirstTrick = false;
    this.trickNumber++;

    if (this.players[0].hand.length === 0) {
      this.finishRound();
    }
  }

  finishRound(): void {
    this.gamePhase = 'roundEnd';

    let shooter: Player | null = null;
    for (const player of this.players) {
      if (player.roundScore === 26) {
        shooter = player;
        break;
      }
    }

    if (shooter) {
      for (const player of this.players) {
        if (player !== shooter) {
          player.score += 26;
        }
      }
    } else {
      for (const player of this.players) {
        player.score += player.roundScore;
      }
    }

    if (this.checkGameEnd()) {
      this.gamePhase = 'gameEnd';
    }
  }

  isShootTheMoon(): boolean {
    for (const player of this.players) {
      if (player.roundScore === 26) {
        return true;
      }
    }
    return false;
  }

  getShooter(): Player | null {
    for (const player of this.players) {
      if (player.roundScore === 26) {
        return player;
      }
    }
    return null;
  }

  checkGameEnd(): boolean {
    const target: number = this.settings.targetScore;
    return this.players.some(player => player.score >= target);
  }

  getWinner(): Player | null {
    if (this.gamePhase !== 'gameEnd') {
      return null;
    }

    let winner = this.players[0];
    for (let i = 1; i < 4; i++) {
      if (this.players[i].score < winner.score) {
        winner = this.players[i];
      }
    }
    return winner;
  }

  getRankedPlayers(): Player[] {
    return [...this.players].sort((a, b) => a.score - b.score);
  }

  getCurrentPlayer(): Player {
    return this.players[this.currentPlayerIndex];
  }

  isHumanTurn(): boolean {
    return this.getCurrentPlayer().isHuman;
  }

  getValidCardsForCurrentPlayer(): Card[] {
    const player = this.getCurrentPlayer();
    return player.getValidCards(
      this.currentTrick.leadSuit,
      this.isFirstTrick,
      this.heartsBroken
    );
  }

  selectCard(card: Card): void {
    if (this.gamePhase === 'passing') {
      if (this.selectedCards.some(c => c.id === card.id)) {
        this.selectedCards = this.selectedCards.filter(c => c.id !== card.id);
      } else if (this.selectedCards.length < 3) {
        const newCards = [...this.selectedCards, card];
        this.selectedCards = newCards;
      }
    }
  }

  canPassCards(): boolean {
    return this.selectedCards.length === 3;
  }

  getAIPlay(): Card {
    const player = this.getCurrentPlayer();
    const validCards = player.getValidCards(
      this.currentTrick.leadSuit,
      this.isFirstTrick,
      this.heartsBroken
    );

    if (validCards.length === 1) {
      return validCards[0];
    }

    if (this.settings.difficulty === Difficulty.EASY) {
      return this.getEasyPlay(validCards);
    } else if (this.settings.difficulty === Difficulty.HARD) {
      return this.getHardPlay(validCards);
    }

    return this.getNormalPlay(validCards);
  }

  getEasyPlay(validCards: Card[]): Card {
    // Random play
    return validCards[Math.floor(Math.random() * validCards.length)];
  }

  getNormalPlay(validCards: Card[]): Card {
    // Original AI behavior
    if (!this.currentTrick.leadSuit) {
      return this.getLeadCard(validCards);
    }
    return this.getFollowCard(validCards);
  }

  getHardPlay(validCards: Card[]): Card {
    if (!this.currentTrick.leadSuit) {
      return this.getHardLeadCard(validCards);
    }
    return this.getHardFollowCard(validCards);
  }

  getLeadCard(validCards: Card[]): Card {
    const nonHearts = validCards.filter(c => c.suit !== Suit.Hearts);
    const cardsToPlay = nonHearts.length > 0 ? nonHearts : validCards;
    return cardsToPlay[Math.floor(Math.random() * cardsToPlay.length)];
  }

  getFollowCard(validCards: Card[]): Card {
    const sameSuit = validCards.filter(c => c.suit === this.currentTrick.leadSuit);
    if (sameSuit.length > 0) {
      const highestPlayed = Math.max(
        ...this.currentTrick.cards
          .filter(c => c.card.suit === this.currentTrick.leadSuit)
          .map(c => c.card.rank)
      );

      const lowerCards = sameSuit.filter(c => c.rank < highestPlayed);
      if (lowerCards.length > 0) {
        return lowerCards[Math.floor(Math.random() * lowerCards.length)];
      }

      return sameSuit[0];
    }

    const queenOfSpades = validCards.find(c => c.suit === Suit.Spades && c.rank === Rank.Queen);
    if (queenOfSpades) {
      return queenOfSpades;
    }

    const hearts = validCards.filter(c => c.suit === Suit.Hearts);
    if (hearts.length > 0) {
      return hearts[hearts.length - 1];
    }

    return validCards[validCards.length - 1];
  }

  getHardLeadCard(validCards: Card[]): Card {
    const nonHearts = validCards.filter(c => c.suit !== Suit.Hearts);
    const pool = nonHearts.length > 0 ? nonHearts : validCards;

    const hand = this.getCurrentPlayer().hand;
    const suitCounts: SuitCount[] = this.buildSuitCounts(hand);

    let bestCard = pool[0];
    for (const card of pool) {
      const count = this.getSuitCount(suitCounts, card.suit);
      const bestCount = this.getSuitCount(suitCounts, bestCard.suit);
      if (count > bestCount || (count === bestCount && card.rank < bestCard.rank)) {
        bestCard = card;
      }
    }

    return bestCard;
  }

  getHardFollowCard(validCards: Card[]): Card {
    const sameSuit = validCards.filter(c => c.suit === this.currentTrick.leadSuit);

    if (sameSuit.length > 0) {
      // Can follow suit — avoid taking the trick
      const highestPlayed = Math.max(
        ...this.currentTrick.cards
          .filter(c => c.card.suit === this.currentTrick.leadSuit)
          .map(c => c.card.rank)
      );

      // Check if this is the last card in the trick (3 out of 4 played)
      if (this.currentTrick.cards.length === 3) {
        // If we're last to play and can duck (play lower), do so
        const lowerCards = sameSuit.filter(c => c.rank < highestPlayed);
        if (lowerCards.length > 0) {
          return lowerCards[lowerCards.length - 1]; // Play highest under
        }
        // Must take the trick — play lowest possible
        return sameSuit.sort((a, b) => a.rank - b.rank)[0];
      }

      // Not last — try to play lower than current highest
      const lowerCards = sameSuit.filter(c => c.rank < highestPlayed);
      if (lowerCards.length > 0) {
        // Play second-highest under (save lowest for later)
        lowerCards.sort((a, b) => a.rank - b.rank);
        return lowerCards.length > 1 ? lowerCards[1] : lowerCards[0];
      }

      // Must play higher — play lowest possible
      sameSuit.sort((a, b) => a.rank - b.rank);
      return sameSuit[0];
    }

    // Can play any card (no matching suit)
    // Prioritize discarding dangerous cards
    const queenOfSpades = validCards.find(c => c.suit === Suit.Spades && c.rank === Rank.Queen);
    if (queenOfSpades) {
      return queenOfSpades;
    }

    // Dump high hearts
    const hearts = validCards.filter(c => c.suit === Suit.Hearts);
    if (hearts.length > 0) {
      hearts.sort((a, b) => b.rank - a.rank);
      return hearts[0]; // Highest heart
    }

    // Dump highest card of any suit
    validCards.sort((a, b) => b.rank - a.rank);
    return validCards[0];
  }
}
