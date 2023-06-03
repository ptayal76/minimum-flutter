package com.example.minimum;

public class Card implements Comparable<Card> {
    private int number;

    private Suit suit;

    public Card(int n, Suit s){
        this.number = n;
        this.suit = s;
    }

    public int getNumber(){
        return this.number;
    }

    public Suit getSuit(){
        return this.suit;
    }

    public void setNumber(int number){
        this.number = number;
    }

    public void setSuit(Suit suit){
        this.suit = suit;
    }

    @Override
    public int compareTo(Card comparedCard) {
        int comparedNumber = comparedCard.getNumber();
        return this.number - comparedNumber;
    }
}
