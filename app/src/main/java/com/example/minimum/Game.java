package com.example.minimum;

import java.util.ArrayList;

public class Game {
    private Player players[];
    private ArrayList<Round> rounds;

    public Game(int n) {
        players = new Player[n];
        for(int i=0;i<n; i++){
            players[i] = new Player("Player" + i);
        }
        this.rounds = new ArrayList<>();
    }

    public Game(Player[] players) {
        this.players = players;
        this.rounds = new ArrayList<>();
    }

    public Round startRound() {
        Round round = new Round(this.players);
        rounds.add(round);
        return round;
    }

    public Player[] getPlayers() {
        return this.players;
    }

    public Round getRoundNumber(int n) {
        return rounds.get(n);
    }

}
