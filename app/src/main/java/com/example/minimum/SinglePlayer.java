package com.example.minimum;

import static com.example.minimum.Constants.CURRENT_ROUND_SCORES;
import static com.example.minimum.Constants.GAME;
import static com.example.minimum.Constants.IS_OLD_GAME;
import static com.example.minimum.Constants.TOTAL_SCORES;

import android.app.Activity;
import android.content.Intent;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.util.Pair;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;
import androidx.lifecycle.MutableLiveData;
import androidx.lifecycle.Observer;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Objects;

public class SinglePlayer extends AppCompatActivity {

    public static Activity AcSinglePlayer;
    public static View rootViewShare;

    public ArrayList<Card> selectedCards;
    public ArrayList<Card> currentPlayedTurn;
    private MutableLiveData<Integer> liveVariable;
    private CountDownTimer timer;

    private int playerNumber = 0;
    private int computerPlayer = 1;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_single_player);

        AcSinglePlayer = this;
        rootViewShare = getWindow().getDecorView().findViewById(R.id.constraint);

        Intent currentIntent = getIntent();
        Boolean isOldGame = currentIntent.getBooleanExtra(IS_OLD_GAME, false);
        Game game;
        Round round;
        if (isOldGame) {
            Bundle extras = currentIntent.getExtras();
            game = (Game) extras.get(GAME);
        }
        else {
            Player user = new Player("You");
            Player computer = new Player("Computer");
            Player[] players = new Player[2];
            players[0] = user;
            players[1] = computer;
            game = new Game(players);
        }
        round = game.startRound();

        showPlayerCards(round.getPlayerCards(), playerNumber);
        liveVariable =new MutableLiveData<>();
        liveVariable.setValue(-1);
        enablePlayAndShowButtons();

        ArrayList<ImageView> cardViews = getCardViews();
        selectedCards = new ArrayList<>();
        View.OnClickListener clickListener = new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                int i = 0;
                for (ImageView cardView : cardViews) {
                    if (view.getId() == cardView.getId() && i < round.getPlayerCards()[playerNumber].size()) {
                        toggleCardSelection(selectedCards, cardView, playerNumber, i, round.getPlayerCards());
                    }
                    i++;
                }
            }
        };
        for (ImageView cardView : cardViews) {
            cardView.setOnClickListener(clickListener);
        }

        liveVariable.observe(SinglePlayer.this, new Observer<Integer>() {
            @Override
            public void onChanged(Integer integer) {
                System.out.println("live  variable on change triggered! Current player is " + round.getCurrentPlayer());
                if(round.getCurrentPlayer() == playerNumber) {
                    Button playButton = findViewById(R.id.play);
                    playButton.setOnClickListener(new View.OnClickListener() {
                        @Override
                        public void onClick(View view) {
                            if (Utils.isValidTurn(selectedCards)) {
                                System.out.println("printing selected cards before playing");
                                Utils.printListOfCards(selectedCards);
                                System.out.println("printing last turn before playing");
                                Utils.printListOfCards(round.getLastTurn());

                                round.playCards(playerNumber, selectedCards);
                                currentPlayedTurn = Utils.cloneListOfCards(selectedCards);
                                selectedCards = new ArrayList<>();
                                if(Utils.toPickCard(currentPlayedTurn, round.getLastTurn())) {
                                    boolean lastTurnExists = Objects.nonNull(round.getLastTurn()) && round.getLastTurn().size() > 0;
                                    enablePickButtons(lastTurnExists);
                                } else {
                                    Toast.makeText(getApplicationContext(), "Great move! No need to pick card.", Toast.LENGTH_LONG).show();
                                    resetCardViews();
                                    showPlayerCards(round.getPlayerCards(), playerNumber);
                                    changeTurnToComputer(round);
                                }
                            } else {
                                Toast.makeText(getApplicationContext(), "Invalid turn. See help if you are confused.", Toast.LENGTH_LONG).show();
                            }
                        }
                    });

                    Button pickNewCardButton = findViewById(R.id.pickNewCardButton);
                    pickNewCardButton.setOnClickListener(new View.OnClickListener() {
                        @Override
                        public void onClick(View view) {
                            round.pickRemainingCard(playerNumber);
                            round.updateLastTurn(currentPlayedTurn);
                            updateLastTurnCardViews(round.getLastTurn());
                            resetCardViews();
                            showPlayerCards(round.getPlayerCards(), playerNumber);
                            changeTurnToComputer(round);
                        }
                    });

                    Button pickLastTurnButton = findViewById(R.id.pickLastTurnButton);
                    pickLastTurnButton.setOnClickListener(new View.OnClickListener() {
                        @Override
                        public void onClick(View view) {
                            if(Objects.nonNull(round.getLastTurn()) && round.getLastTurn().size() > 0) {
                                round.pickMarketCards(playerNumber);
                                round.updateLastTurn(currentPlayedTurn);
                                updateLastTurnCardViews(round.getLastTurn());
                                resetCardViews();
                                showPlayerCards(round.getPlayerCards(), playerNumber);
                                changeTurnToComputer(round);
                            } else {
                                Toast.makeText(getApplicationContext(), "There is no last turn.", Toast.LENGTH_LONG).show();
                            }
                        }
                    });

                    Button showButton = findViewById(R.id.showButton);
                    showButton.setOnClickListener(new View.OnClickListener() {
                        @Override
                        public void onClick(View view) {
                            Pair<int[], int[]> scoreBoard = game.finishRoundAndReturnRoundAndGameScores(playerNumber);
                            System.out.println("computers cards:");
                            Utils.printListOfCards(game.getCurrentRound().getPlayerCards()[1]);
                            Intent singlePlayerRoundEndIntent = new Intent(SinglePlayer.this, SinglePlayerRoundEnd.class);
                            singlePlayerRoundEndIntent.putExtra(CURRENT_ROUND_SCORES, scoreBoard.first);
                            singlePlayerRoundEndIntent.putExtra(TOTAL_SCORES, scoreBoard.second);
                            singlePlayerRoundEndIntent.putExtra(GAME, game);
                            startActivity(singlePlayerRoundEndIntent);
//                            finish();
                        }
                    });
                }
                else {
                    System.out.println("Computer's Turn!!");
                    timer = new CountDownTimer(3000,100) {
                        @Override
                        public void onTick(long millisUntilFinished) {

                        }

                        @Override
                        public void onFinish() {
                            System.out.println("Timer finished!!");
                            ArrayList<Card> computerTurn = ComputerHelper.makeNextTurnEasy(round.getPlayerCards()[1]);
                            round.playAndPickNewCard(computerPlayer, computerTurn);
                            updateLastTurnCardViews(round.getLastTurn());
                            round.nextTurn();
                            TextView turnMessageView = findViewById(R.id.turnMessage);
                            enablePlayAndShowButtons();
                            turnMessageView.setVisibility(View.VISIBLE);
                            turnMessageView.setText("Computer played and picked a new card.");
                            CountDownTimer turnMessageTimer = new CountDownTimer(2000, 1000) {

                                @Override
                                public void onTick(long millisUntilFinished) {
                                }

                                @Override
                                public void onFinish() {
                                    turnMessageView.setVisibility(View.INVISIBLE); //(or GONE)
                                }
                            }.start();
                        }
                    }.start();
                }
            }
        });


    }

    public void changeTurnToComputer(Round round) {
        disablePickButtons();
        round.nextTurn();
        System.out.println("Changing turn to computer. Changing live variable!");
        liveVariable.setValue(liveVariable.getValue() + 1);
    }

    public void togglePlayButton(ArrayList<Card> selectedCards) {

    }

    public void enablePlayAndShowButtons() {
        Button playButton = findViewById(R.id.play);
        playButton.setEnabled(true);
        Button showButton = findViewById(R.id.showButton);
        if(liveVariable.getValue() == -1) {
            showButton.setEnabled(false);
        } else {
            showButton.setEnabled(true);
        }
        disablePickButtons();
    }

    public void enablePickButtons(boolean lastTurnExists) {
        Button playButton = findViewById(R.id.play);
        playButton.setEnabled(false);
        Button showButton = findViewById(R.id.showButton);
        showButton.setEnabled(false);
        Button pickLastTurnButton = findViewById(R.id.pickLastTurnButton);
        if(lastTurnExists) {
            pickLastTurnButton.setEnabled(true);
        }
        Button pickNewCardButton = findViewById(R.id.pickNewCardButton);
        pickNewCardButton.setEnabled(true);
    }

    public void disablePickButtons() {
        Button pickLastTurnButton = findViewById(R.id.pickLastTurnButton);
        pickLastTurnButton.setEnabled(false);
        Button pickNewCardButton = findViewById(R.id.pickNewCardButton);
        pickNewCardButton.setEnabled(false);
    }

    public void toggleCardSelection(ArrayList<Card> selectedCards, ImageView cardView, int playerNumber, int cardNumber, ArrayList<Card>[] playerCards) {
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
        ArrayList<ImageView> cardViews = getCardViews();
        for (int i=0;i<n;i++) {
            cardViews.get(i).setImageResource(getCardDrawable(playerCards[playerNumber].get(i)));
//            cardViews.get(i).setLayoutParams(new ViewGroup.LayoutParams(Utils.dpToPx(50), Utils.dpToPx(150)));
        }
        for (int i = n; i < cardViews.size(); i++) {
            int width = Utils.dpToPx(1);
            int height = (int) getResources().getDimension(R.dimen.main_card_height);
            System.out.println("height and width for " + i + " is " + width + " " + height);
            cardViews.get(i).getLayoutParams().width = 1;
//            cardViews.get(i).setLayoutParams(new ViewGroup.LayoutParams(1, 150));
        }
    }

    public void resetCardViews() {
        ArrayList<ImageView> cardViews = getCardViews();
        for(int i=0;i<cardViews.size();i++) {
            ImageView cardView = cardViews.get(i);
            cardView.setBackgroundResource(0);
//            cardView.setImageDrawable(null);
            cardView.setImageResource(0);
//            ViewGroup.LayoutParams params = cardView.getLayoutParams();
            cardView.getLayoutParams().width = (int) getResources().getDimension(R.dimen.main_card_width);;
//            params.width = ViewGroup.LayoutParams.WRAP_CONTENT;
//            cardView.setLayoutParams(params);
        }
    }

    public int getCardDrawable(Card c) {
        int resId = getResources().getIdentifier(c.getDrawableId(), "drawable", this.getPackageName());
        System.out.println("resId for card is " + resId);
        return resId;
    }

    public String getCardTextToShow(Card c) {
        return c.getNumber() + " " + c.getSuit().getShortNotation();
    }

    public ArrayList<ImageView> getCardViews() {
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
