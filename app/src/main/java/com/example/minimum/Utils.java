package com.example.minimum;

import java.util.ArrayList;
import java.util.Collections;

public class Utils {
    public static boolean isValidTurn(ArrayList<Card> turn) {
        if(turn.size() == 1 || isSeries(turn) || areAllNumbersSame(turn)){
            return true;
        }
        return false;
    }

    public static boolean areAllNumbersSameExactly(ArrayList<Card> turn) {
        int n = turn.size();
        for(int i = 1; i<n; i++){
            if(turn.get(i).getNumber() != turn.get(i-1).getNumber()){
                return false;
            }
        }
        return true;
    }

    public static boolean areAllNumbersSame(ArrayList<Card> turn) {
        ArrayList<Card> withoutSpecialCards = new ArrayList<>();
        int n = turn.size();
        for(int i=0;i< n;i++){
            if(turn.get(i).getNumber() != Constants.SPECIAL_CARD){
                withoutSpecialCards.add(turn.get(i));
            }
        }
        return areAllNumbersSameExactly(withoutSpecialCards);
    }

    public static boolean isSeriesExactly(ArrayList<Card> turn) {
        int n = turn.size();
        if(n<3)
            return false;
        // sort turn with cards
        Collections.sort(turn);
        printListOfCards(turn);
        for(int i = 1; i < n ;i++) {
            if((!turn.get(i).getSuit().getName().equals(turn.get(i-1).getSuit().getName())) || (turn.get(i).getNumber() != turn.get(i-1).getNumber() + 1))
                return false;
        }
        return true;
    }

    public static boolean isSeries(ArrayList<Card> turn){
        if(turn.size() < 3)
            return false;
        ArrayList<Card> withoutSpecialCards = new ArrayList<>();
        int n = turn.size();
        int numberOfNormalCards = n;
        for(int i=0;i< n;i++){
            if(turn.get(i).getNumber() != Constants.SPECIAL_CARD){
                withoutSpecialCards.add(turn.get(i));
            } else {
                numberOfNormalCards--;
            }
        }
        for(int i=1;i<numberOfNormalCards;i++){
            if(!withoutSpecialCards.get(i).getSuit().getName().equals(withoutSpecialCards.get(i-1).getSuit().getName())){
                return false;
            }
        }
        Collections.sort(withoutSpecialCards);
        int specialDiff = 0;
        for(int i=1; i<numberOfNormalCards; i++){
            specialDiff += withoutSpecialCards.get(i).getNumber() - withoutSpecialCards.get(i-1).getNumber() - 1;
        }
        if (specialDiff <= n - numberOfNormalCards) {
            return true;
        } else {
            return false;
        }
    }

    public static void printListOfCards(ArrayList<Card> cards){
        for (int i=0;i<cards.size(); i++){
            System.out.print(cards.get(i).getNumber() + cards.get(i).getSuit().getShortNotation() + " ");
        }
        System.out.println("");
    }
}
