package com.example.minimum;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;

import androidx.appcompat.app.AppCompatActivity;

public class SinglePlayer extends AppCompatActivity {

    public static Activity AcSinglePlayer;
    public static View rootViewShare;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_single_player);

        AcSinglePlayer = this;
        rootViewShare = getWindow().getDecorView().findViewById(R.id.constraint);


    }
}
