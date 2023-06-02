package com.example.minimum;

import java.util.ArrayList;
import java.util.Collections;

public class Deck {
    ArrayList<Card> cards;

    public Deck(){
        cards = new ArrayList<>();
        for(int i=0;i <13; i++) {
            cards.add(new Card(i, Suit.HUKUM));
        }
        for(int i=13;i <26; i++) {
            cards.add(new Card(i, Suit.PAAN));
        }
        for(int i=26;i <39; i++) {
            cards.add(new Card(i, Suit.CHIDI));
        }
        for(int i=39;i <52; i++) {
            cards.add(new Card(i, Suit.EENT));
        }
    }

    public ArrayList<Card>[] shuffleAndAssignDeckToPlayers(int numberOfPlayers, int cardsPerPlayer){
        Collections.shuffle(this.cards);
        ArrayList<Card>[] playerCards = new ArrayList[numberOfPlayers];
        int shuffleNumber = 0;
        for(int i=0;i<numberOfPlayers;i++){
            ArrayList<Card> currentPlayerCards = new ArrayList<>();
            for(int j=0;j<cardsPerPlayer;j++){
                currentPlayerCards.add(this.cards.get(shuffleNumber));
                shuffleNumber++;
            }
            playerCards[i] = currentPlayerCards;
        }
        return playerCards;
    }

    public ArrayList<Card> getRemainingCardFromPlayerCards(int numberOfPlayers, int cardsPerPlayer){
        ArrayList<Card> remainingCards = new ArrayList<>();
        for (int i = numberOfPlayers*cardsPerPlayer; i<this.cards.size(); i++){
            remainingCards.add(this.cards.get(i));
        }
        return remainingCards;
    }

    public static void printListOfCards(ArrayList<Card> cards){
        for (int i=0;i<cards.size(); i++){
            System.out.print(cards.get(i).getNumber() + cards.get(i).getSuit().toString());
        }
        System.out.println("");
    }
}
