package com.example.minimum;

import java.util.ArrayList;

public class Round {
    private Player players[];
    private ArrayList<Card> playerCards[];
    private ArrayList<Card> remainingCards;
    private ArrayList<Card> marketCards;
    private Deck deck;
    private ArrayList<Card> lastTurn;

    public Round(Player [] players){
        int n = players.length;
        this.players = players;
        deck = new Deck();
        playerCards = deck.shuffleAndAssignDeckToPlayers(n, 5);
        remainingCards = deck.getRemainingCardFromPlayerCards(n, 5);
        marketCards = new ArrayList<>();
        for(int i=0;i<n;i++) {
            Utils.printListOfCards(playerCards[i]);
        }
        Utils.printListOfCards(remainingCards);
    }

    public void playCards(int playerNumber, ArrayList<Card> turn) {
        if(Utils.isValidTurn(turn)) {
            for(int i=0;i<turn.size();i++){
                playerCards[playerNumber].remove(turn.get(i));
            }
        }
        Utils.printListOfCards(playerCards[playerNumber]);
    }

    public void pickMarketCard(int playerNumber) {

    }

    public void pickLastTurn(int playerNumber) {

    }

    public void declareShow(int playerNumber) {

    }

    public void calculatePlayersScore() {

    }

    public int calculateSinglePlayerScore(int playerNumber) {
        return 0;
    }
}
