export enum Suit {
  Spades = '♠',
  Hearts = '♥',
  Diamonds = '♦',
  Clubs = '♣'
}

export enum Rank {
  Two = 2,
  Three = 3,
  Four = 4,
  Five = 5,
  Six = 6,
  Seven = 7,
  Eight = 8,
  Nine = 9,
  Ten = 10,
  Jack = 11,
  Queen = 12,
  King = 13,
  Ace = 14
}

export class Card {
  suit: Suit;
  rank: Rank;
  id: string;

  constructor(suit: Suit, rank: Rank) {
    this.suit = suit;
    this.rank = rank;
    this.id = `${suit}${rank}`;
  }

  getPoints(): number {
    if (this.suit === Suit.Spades && this.rank === Rank.Queen) {
      return 13;
    }
    if (this.suit === Suit.Hearts) {
      return 1;
    }
    return 0;
  }

  toString(): string {
    const rankStr = this.getRankString();
    return `${rankStr}${this.suit}`;
  }

  getRankString(): string {
    switch (this.rank) {
      case Rank.Jack:
        return 'J';
      case Rank.Queen:
        return 'Q';
      case Rank.King:
        return 'K';
      case Rank.Ace:
        return 'A';
      default:
        return this.rank.toString();
    }
  }

  getDisplayColor(): string {
    return this.suit === Suit.Hearts || this.suit === Suit.Diamonds ? '#FF0000' : '#000000';
  }
}