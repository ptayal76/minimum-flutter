package com.example.minimum;

import static com.example.minimum.Constants.CURRENT_ROUND_SCORES;
import static com.example.minimum.Constants.GAME;
import static com.example.minimum.Constants.IS_OLD_GAME;
import static com.example.minimum.Constants.TOTAL_SCORES;

import androidx.appcompat.app.AppCompatActivity;

import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;

public class SinglePlayerRoundEnd extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_single_player_round_end);

        System.out.println("in SinglePlayerRoundEnd");
        Intent currentIntent = getIntent();
        Bundle extras = currentIntent.getExtras();
        int[] currentRoundScores = (int[]) extras.get(CURRENT_ROUND_SCORES);
        int[] totalScores = (int[]) extras.get(TOTAL_SCORES);
        Game game = (Game) extras.get(GAME);
        for(int i=0; i < currentRoundScores.length; i++) {
            System.out.println(currentRoundScores[i]);
        }
        Boolean isGameOver = game.isGameOver();
        Button actionButton = findViewById(R.id.actionButton);
        if (isGameOver) {
            actionButton.setText("Home");
        } else {
            actionButton.setText("Next Round");
        }
        setSinglePlayerScoresInView(currentRoundScores, totalScores);
        if (isGameOver) {
            actionButton.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    Intent intent=new Intent(SinglePlayerRoundEnd.this, MainActivity.class);
                    startActivity(intent);
                    finish();
                }
            });
        } else {
            actionButton.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View view) {
                    Intent intent=new Intent(SinglePlayerRoundEnd.this, SinglePlayer.class);
                    intent.putExtra(IS_OLD_GAME, true);
                    intent.putExtra(GAME, game);
                    startActivity(intent);
                    finish();
                }
            });
        }
    }

    private void setSinglePlayerScoresInView(int[] currentRoundScores, int[] totalScores) {
        ((TextView) findViewById(R.id.current_round_player)).setText(String.valueOf(currentRoundScores[0]));
        ((TextView) findViewById(R.id.current_round_computer)).setText(String.valueOf(currentRoundScores[1]));
        ((TextView) findViewById(R.id.total_column_player)).setText(String.valueOf(totalScores[0]));
        ((TextView) findViewById(R.id.total_column_computer)).setText(String.valueOf(totalScores[1]));
    }
}