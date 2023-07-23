package com.example.minimum;

import android.util.Pair;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Objects;

public class Game implements Serializable {
    private Player players[];
    private ArrayList<Round> rounds;
    private int currentRoundIndex;
    private int[] totalScores;

    public Game(int n) {
        players = new Player[n];
        for(int i=0;i<n; i++){
            players[i] = new Player("Player" + i);
        }
        this.rounds = new ArrayList<>();
        this.currentRoundIndex = -1;
    }

    public Game(Player[] players) {
        this.players = players;
        this.rounds = new ArrayList<>();
        this.currentRoundIndex = -1;
    }

    public Round startRound() {
        Round round = new Round(this.players);
        rounds.add(round);
        currentRoundIndex++;
        return round;
    }

    public Pair<int[], int[]> finishRoundAndReturnRoundAndGameScores(int playerNumber) {
        Round currentRound = this.rounds.get(this.currentRoundIndex);
        int[] currentRoundScores = currentRound.declareShowAndReturnRoundScores(playerNumber);
        if(currentRoundIndex == 0) {
            this.totalScores = new int[this.players.length];
            for(int i=0;i<this.players.length; i++){
                this.totalScores[i] = currentRoundScores[i];
            }
        } else {
            for(int i=0;i<this.players.length; i++){
                this.totalScores[i] += currentRoundScores[i];
            }
        }
        Pair<int[], int[]> scores = new Pair<>(currentRoundScores, this.totalScores);
        return scores;
    }

    public boolean isGameOver() {
        if(Objects.nonNull(this.totalScores)) {
            for(int i=0;i<this.players.length; i++){
                if(this.totalScores[i] >= 100) {
                    return true;
                }
            }
        }
        return false;
    }

    public ArrayList<Integer> getLostPlayers() {
        ArrayList<Integer> lostPlayers = new ArrayList<>();
        if(Objects.nonNull(this.totalScores)) {
            for(int i=0;i<this.players.length; i++){
                if(this.totalScores[i] >= 100) {
                    lostPlayers.add(i);
                }
            }
        }
        return lostPlayers;
    }

    public Player[] getPlayers() {
        return this.players;
    }

    public Round getRoundNumber(int n) {
        return rounds.get(n);
    }

    public Round getCurrentRound() {
        return rounds.get(this.currentRoundIndex);
    }

}
