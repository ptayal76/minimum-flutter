package com.example.minimum;

import java.util.ArrayList;

public class ComputerHelper {
    public static ArrayList<Card> makeNextTurnEasy(ArrayList<Card> cards) {
        ArrayList<Card> nextTurn = new ArrayList<>();
        int max_card_number = -1;
        int max_card_index = -1;
        for(int i=0; i<cards.size(); i++){
            if(cards.get(i).getNumber() > max_card_number && cards.get(i).getNumber() != Constants.SPECIAL_CARD) {
                max_card_number = cards.get(i).getNumber();
                max_card_index = i;
            }
        }
        if (max_card_index >= 0) {
            nextTurn.add(cards.get(max_card_index));
        } else {
            nextTurn.add(cards.get(0));
        }
        return nextTurn;
    }
}
