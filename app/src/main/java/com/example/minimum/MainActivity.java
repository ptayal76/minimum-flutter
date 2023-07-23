package com.example.minimum;

import android.content.Intent;
import android.os.Bundle;

import com.google.android.material.snackbar.Snackbar;

import androidx.appcompat.app.AppCompatActivity;

import android.view.View;

import androidx.navigation.NavController;
import androidx.navigation.Navigation;
import androidx.navigation.ui.AppBarConfiguration;
import androidx.navigation.ui.NavigationUI;

import android.view.Menu;
import android.view.MenuItem;

public class MainActivity extends AppCompatActivity {

    private AppBarConfiguration appBarConfiguration;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
    }

    public void onClickSinglePlayer(View view){
        Intent intent=new Intent(MainActivity.this, SinglePlayer.class);
        startActivity(intent);
        finish();
    }

    public void onClickMultiPlayerOnline(View view) {
        Intent intent= new Intent(MainActivity.this, SinglePlayer.class);
        startActivity(intent);
    }
}