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
        Round round = new Round(this.players);
    }

}
