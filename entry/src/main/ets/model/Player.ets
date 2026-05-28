import { Card, Suit, Rank } from './Card';

export class Player {
  id: number;
  name: string;
  hand: Card[];
  score: number;
  roundScore: number;
  isHuman: boolean;

  constructor(id: number, name: string, isHuman: boolean = false) {
    this.id = id;
    this.name = name;
    this.hand = [];
    this.score = 0;
    this.roundScore = 0;
    this.isHuman = isHuman;
  }

  addCard(card: Card): void {
    this.hand.push(card);
  }

  removeCard(card: Card): void {
    const index = this.hand.findIndex(c => c.id === card.id);
    if (index !== -1) {
      this.hand.splice(index, 1);
    }
  }

  hasSuit(suit: Suit): boolean {
    return this.hand.some(card => card.suit === suit);
  }

  hasCard(suit: Suit, rank: Rank): boolean {
    return this.hand.some(card => card.suit === suit && card.rank === rank);
  }

  sortHand(): void {
    const getSuitOrder = (suit: Suit): number => {
      switch (suit) {
        case Suit.Spades:
          return 0;
        case Suit.Hearts:
          return 1;
        case Suit.Diamonds:
          return 2;
        case Suit.Clubs:
          return 3;
        default:
          return 0;
      }
    };
    this.hand.sort((a, b) => {
      const orderA = getSuitOrder(a.suit);
      const orderB = getSuitOrder(b.suit);
      if (orderA !== orderB) {
        return orderA - orderB;
      }
      return a.rank - b.rank;
    });
  }

  getValidCards(leadSuit: Suit | null, isFirstTrick: boolean, heartsBroken: boolean): Card[] {
    if (!leadSuit) {
      if (isFirstTrick) {
        const twoOfClubs = this.hand.find(c => c.suit === Suit.Clubs && c.rank === Rank.Two);
        if (twoOfClubs) {
          return [twoOfClubs];
        }
      }
      if (!heartsBroken) {
        const nonHearts = this.hand.filter(c => c.suit !== Suit.Hearts);
        if (nonHearts.length > 0) {
          return nonHearts;
        }
      }
      return this.hand;
    }

    const sameSuit = this.hand.filter(c => c.suit === leadSuit);
    if (sameSuit.length > 0) {
      return sameSuit;
    }

    if (isFirstTrick) {
      const nonPointCards = this.hand.filter(c => c.getPoints() === 0);
      if (nonPointCards.length > 0) {
        return nonPointCards;
      }
    }

    return this.hand;
  }
}