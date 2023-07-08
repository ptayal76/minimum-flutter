package com.example.minimum;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Objects;

public class SinglePlayer extends AppCompatActivity {

    public static Activity AcSinglePlayer;
    public static View rootViewShare;

    public ArrayList<Card> selectedCards;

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
        selectedCards = new ArrayList<>();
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

        Button playAndPickNewCardButton = findViewById(R.id.playAndPickNewCardButton);
        playAndPickNewCardButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (Utils.isValidTurn(selectedCards)) {
                    System.out.println("printing selected cards before playing");
                    Utils.printListOfCards(selectedCards);
                    System.out.println("printing last turn before playing");
                    Utils.printListOfCards(round.getLastTurn());
                    round.playAndPickNewCard(playerNumber, selectedCards);
                    selectedCards = new ArrayList<>();
                    updateLastTurnCardViews(round.getLastTurn());
                    resetCardViews();
                    showPlayerCards(round.getPlayerCards(), playerNumber);
                } else {
                    Toast.makeText(getApplicationContext(), "Invalid turn. See help if you are confused.", Toast.LENGTH_LONG).show();
                }
            }
        });

        Button playAndPickLastTurnButton = findViewById(R.id.playAndPickLastTurnButton);
        playAndPickLastTurnButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if(Objects.nonNull(round.getLastTurn()) && round.getLastTurn().size() > 0) {
                    if (Utils.isValidTurn(selectedCards)) {
                        round.playAndPickLastTurn(playerNumber, selectedCards);
                        selectedCards = new ArrayList<>();
                        updateLastTurnCardViews(round.getLastTurn());
                        resetCardViews();
                        showPlayerCards(round.getPlayerCards(), playerNumber);
                    } else {
                        Toast.makeText(getApplicationContext(), "Invalid turn. See help if you are confused.", Toast.LENGTH_LONG).show();
                    }
                } else {
                    Toast.makeText(getApplicationContext(), "There is no last turn.", Toast.LENGTH_LONG).show();
                }
            }
        });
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

    public void updateLastTurnCardViews(ArrayList<Card> cards) {
        resetLastTurnCardViews();
        System.out.println("printing last new turn cards to show");
        Utils.printListOfCards(cards);
        int n = cards.size();
        ArrayList<TextView> cardViews = getLastTurnCardViews();
        for (int i=0;i<n;i++) {
            String cardText = getCardTextToShow(cards.get(i));
            System.out.println("Setting " + cardText + " for last turn card view number " + i);
            cardViews.get(i).setText(cardText);
        }
    }

    public void resetLastTurnCardViews() {
        ArrayList<TextView> cardViews = getLastTurnCardViews();
        for(int i=0;i<cardViews.size();i++) {
            TextView cardView = cardViews.get(i);
            cardView.setText("");
            ViewGroup.LayoutParams params = cardView.getLayoutParams();
            params.width = ViewGroup.LayoutParams.WRAP_CONTENT;
            System.out.println("reseting width of last turn card view number " + i);
            cardView.setLayoutParams(params);
        }
    }

    public void showPlayerCards(ArrayList<Card>[] playerCards, int playerNumber) {
        int n = playerCards[playerNumber].size();
        ArrayList<TextView> cardViews = getCardViews();
        for (int i=0;i<n;i++) {
            cardViews.get(i).setText(getCardTextToShow(playerCards[playerNumber].get(i)));
        }
    }

    public void resetCardViews() {
        ArrayList<TextView> cardViews = getCardViews();
        for(int i=0;i<cardViews.size();i++) {
            TextView cardView = cardViews.get(i);
            cardView.setBackgroundResource(0);
            cardView.setText("");
            ViewGroup.LayoutParams params = cardView.getLayoutParams();
            params.width = ViewGroup.LayoutParams.WRAP_CONTENT;
            cardView.setLayoutParams(params);
        }
    }

    public String getCardTextToShow(Card c) {
        return c.getNumber() + " " + c.getSuit().getShortNotation();
    }

    public ArrayList<TextView> getCardViews() {
        return new ArrayList<>(Arrays.asList(
                findViewById(R.id.card1),
                findViewById(R.id.card2),
                findViewById(R.id.card3),
                findViewById(R.id.card4),
                findViewById(R.id.card5),
                findViewById(R.id.card6),
                findViewById(R.id.card7)
        ));
    }

    public ArrayList<TextView> getLastTurnCardViews() {
        return new ArrayList<>(Arrays.asList(
                findViewById(R.id.lastTurnCard1),
                findViewById(R.id.lastTurnCard2),
                findViewById(R.id.lastTurnCard3),
                findViewById(R.id.lastTurnCard4),
                findViewById(R.id.lastTurnCard5)
        ));
    }
}
