package com.example.minimum;

import static com.example.minimum.Constants.SPECIAL_CARD;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collections;

public class Round implements Serializable {
    private Player players[];
    private ArrayList<Card> playerCards[];
    private ArrayList<Card> remainingCards;
    private ArrayList<Card> marketCards;
    private Deck deck;
    private ArrayList<Card> lastTurn;

    private int cardsPerPlayer;
    private int currentPlayer;

    public Round(Player [] players){
        int n = players.length;
        this.players = players;
        deck = new Deck();
        cardsPerPlayer = 5;
        playerCards = deck.shuffleAndAssignDeckToPlayers(n, cardsPerPlayer);
        remainingCards = deck.getRemainingCardFromPlayerCards(n, cardsPerPlayer);
        marketCards = new ArrayList<>();
        for(int i=0;i<n;i++) {
            Utils.printListOfCards(playerCards[i]);
        }
        Utils.printListOfCards(remainingCards);
        this.currentPlayer = 0;
    }

    public ArrayList<Card>[] getPlayerCards() {
        return this.playerCards;
    }

    public void playAndPickLastTurn(int playerNumber, ArrayList<Card> turn) {
        if(Utils.isValidTurn(turn)) {
            playCards(playerNumber, turn);
            pickMarketCards(playerNumber);
            updateLastTurn(turn);
        }
    }

    public void playAndPickNewCard(int playerNumber, ArrayList<Card> turn) {
        if(Utils.isValidTurn(turn)) {
            playCards(playerNumber, turn);
            pickRemainingCard(playerNumber);
            updateLastTurn(turn);
        }
    }

    public void playCards(int playerNumber, ArrayList<Card> turn) {
        if(Utils.isValidTurn(turn)) {
            for(int i=0;i<turn.size();i++){
                playerCards[playerNumber].remove(turn.get(i));
                marketCards.add(turn.get(i));
            }
        }
        Utils.printListOfCards(playerCards[playerNumber]);
    }

    public void updateLastTurn(ArrayList<Card> turn) {
        lastTurn = turn;
    }

    public void pickMarketCards(int playerNumber) {
        for(int i=0;i<lastTurn.size();i++) {
            playerCards[playerNumber].add(lastTurn.get(i));
            marketCards.remove(lastTurn.get(i));
        }
        Utils.printListOfCards(playerCards[playerNumber]);
    }

    public void pickRemainingCard(int playerNumber) {
        if(remainingCards.size() == 0) {
            mergeMarketCardsInRemainingCards();
        }
        playerCards[playerNumber].add(remainingCards.get(0));
        remainingCards.remove(0);
    }

    public void mergeMarketCardsInRemainingCards() {
        for(int i=0;i<lastTurn.size();i++) {
            marketCards.remove(lastTurn.get(i));
        }
        Collections.shuffle(marketCards);
        remainingCards = Utils.cloneListOfCards(marketCards);
        marketCards = Utils.cloneListOfCards(lastTurn);
    }

    public int[] declareShowAndReturnRoundScores(int playerNumber) {
        int[] playersScore = calculateAllPlayersScore();
        boolean isPlayerScoreMin = true;
        for(int i=0;i<playersScore.length;i++){
            if(i!=playerNumber && playersScore[playerNumber] >= playersScore[i]) {
                isPlayerScoreMin = false;
                playersScore[i] = 0;
            }
        }

        if(isPlayerScoreMin) {
            playersScore[playerNumber] = 0;
        }
        else {
            playersScore[playerNumber] = 50;
        }
        return playersScore;
    }

    public int[] calculateAllPlayersScore() {
        int[] playersScore = new int[players.length];
        for(int i=0;i<players.length;i++) {
            playersScore[i] = calculateSinglePlayerScore(i);
        }
        return playersScore;
    }

    public int calculateSinglePlayerScore(int playerNumber) {
        int sum = 0;
        for(int i=0;i<playerCards[playerNumber].size();i++){
            if (playerCards[playerNumber].get(i).getNumber() != SPECIAL_CARD) {
                sum += playerCards[playerNumber].get(i).getNumber();
            }
        }
        return sum;
    }

    public ArrayList<Card> getLastTurn() {
        return this.lastTurn;
    }

    public int getCurrentPlayer() {
        return this.currentPlayer;
    }

    public void nextTurn(){
        System.out.println("in next turn function. Current player " + this.currentPlayer);
        if (this.currentPlayer == this.players.length - 1) {
            this.currentPlayer = 0;
        }
        else {
            System.out.println("increasing current player value");
            this.currentPlayer++;
        }
    }
}
