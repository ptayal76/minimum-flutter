package com.example.minimum;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.TextView;

import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;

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
        int playerNumber = 0;
        showPlayerCards(round.getPlayerCards(), playerNumber);

        ArrayList<TextView> cardViews = getCardViews();
        ArrayList<Card> selectedCards = new ArrayList<>();
        View.OnClickListener clickListener = new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                int i = 0;
                for (TextView cardView : cardViews) {
                    if (view.getId() == cardView.getId() && i < round.getPlayerCards()[playerNumber].size()) {
                        toggleCardSelection(selectedCards, cardView, playerNumber, i, round.getPlayerCards());
                    }
                    i++;
                }
            }
        };
        for (TextView cardView : cardViews) {
            cardView.setOnClickListener(clickListener);
        }
    }

    public void toggleCardSelection(ArrayList<Card> selectedCards, TextView cardView, int playerNumber, int cardNumber, ArrayList<Card>[] playerCards) {
        int n = selectedCards.size();
        boolean isCardAlreadySelected = false;
        int selectedCardIndex = -1;
        Card currentCard = playerCards[playerNumber].get(cardNumber);
        for (int i=0;i<n;i++) {
            Card selectedCard = selectedCards.get(i);
            if (selectedCard.getSuit() == currentCard.getSuit() && selectedCard.getNumber() == currentCard.getNumber()) {
                isCardAlreadySelected = true;
                selectedCardIndex = i;
                break;
            }
        }
        if (isCardAlreadySelected) {
            cardView.setBackgroundResource(0);
            selectedCards.remove(selectedCardIndex);
        } else {
            cardView.setBackground(getResources().getDrawable(R.drawable.highlighted_card));
            selectedCards.add(currentCard);
        }
    }

    public void showPlayerCards(ArrayList<Card>[] playerCards, int playerNumber) {
        int n = playerCards[playerNumber].size();
        ArrayList<TextView> cardViews = getCardViews();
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

    public ArrayList<TextView> getCardViews() {
        return new ArrayList<>(Arrays.asList(findViewById(R.id.card1), findViewById(R.id.card2), findViewById(R.id.card3), findViewById(R.id.card4), findViewById(R.id.card5), findViewById(R.id.card6), findViewById(R.id.card7)));
    }
}
