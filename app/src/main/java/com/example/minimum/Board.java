package com.example.minimum;

import java.util.ArrayList;

public class Board {
    private Player players[];
    private ArrayList<Card> playerCards[];
    private ArrayList<Card> remainingCards;
    private ArrayList<Card> marketCards;
    private Deck deck;
    private ArrayList<Card> lastTurn;

    public Board(Player [] players){
        int n = players.length;
        this.players = players;
        deck = new Deck();
        playerCards = deck.shuffleAndAssignDeckToPlayers(n, 5);
        remainingCards = deck.getRemainingCardFromPlayerCards(n, 5);
        marketCards = new ArrayList<>();
        for(int i=0;i<5;i++) {
            Deck.printListOfCards(playerCards[i]);
        }
        Deck.printListOfCards(remainingCards);
    }


}
