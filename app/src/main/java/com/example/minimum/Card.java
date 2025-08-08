package com.example.minimum;

import java.io.Serializable;
import java.util.Locale;
import java.util.Objects;

public class Card implements Comparable<Card>, Serializable {
    private int number;

    private Suit suit;

    private String drawableId;

    public Card(int n, Suit s){
        this.number = n;
        this.suit = s;
        this.drawableId = s.getShortNotation().toLowerCase(Locale.ROOT) + "_" + n;
    }

    public int getNumber(){
        return this.number;
    }

    public Suit getSuit(){
        return this.suit;
    }

    public String getDrawableId() {
        return this.drawableId;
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

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Card card = (Card) o;
        return number == card.number && suit == card.suit;
    }

    @Override
    public int hashCode() {
        return Objects.hash(number, suit);
    }
}
