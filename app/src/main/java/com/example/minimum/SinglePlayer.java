package com.example.minimum;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.TextView;

import androidx.appcompat.app.AppCompatActivity;

import java.util.ArrayList;
import java.util.Arrays;

public class SinglePlayer extends AppCompatActivity {

    public static Activity AcSinglePlayer;
    public static View rootViewShare;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_single_player);

        AcSinglePlayer = this;
        rootViewShare = getWindow().getDecorView().findViewById(R.id.constraint);

        Player user = new Player("You");
        Player computer = new Player("Computer");

        Player[] players = new Player[2];
        players[0] = user;
        players[1] = computer;

        Game game = new Game(players);
        Round round = game.startRound();
        showPlayerCards(round.getPlayerCards(), 0);

    }

    public void showPlayerCards(ArrayList<Card>[] playerCards, int playerNumber) {
        int n = playerCards[playerNumber].size();
        ArrayList<TextView> cardViews = new ArrayList<>(Arrays.asList(findViewById(R.id.card1), findViewById(R.id.card2), findViewById(R.id.card3), findViewById(R.id.card4), findViewById(R.id.card5), findViewById(R.id.card6), findViewById(R.id.card7)));
        for (int i=0;i<n;i++) {
            cardViews.get(i).setText(getCardTextToShow(playerCards[playerNumber].get(i)));
        }
        for (int i=6;i>=n;i--){
            cardViews.get(i).setWidth(0);
        }
    }

    public String getCardTextToShow(Card c) {
        return c.getNumber() + " " + c.getSuit().getShortNotation();
    }
}
