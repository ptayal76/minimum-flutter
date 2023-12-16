package com.example.minimum;

import android.content.res.Resources;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Objects;

public class Utils {
    public static boolean isValidTurn(ArrayList<Card> turn) {
        if(Objects.isNull(turn) || turn.size() == 0) {
            return false;
        }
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
        if(turn.size() < 3 || turn.size() > 13)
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
        if(Objects.isNull(cards)) {
            System.out.println("empty list");
            return;
        }
        for (int i=0;i<cards.size(); i++){
            System.out.print(cards.get(i).getNumber() + cards.get(i).getSuit().getShortNotation() + " ");
        }
        System.out.println("");
    }

    public static ArrayList<ArrayList<Integer> > getAllSeriesOfSize(int size) {
        ArrayList<ArrayList<Integer> > allSeries = new ArrayList<>();
        if (size<3 || size>13)
            return allSeries;
        ArrayList<Integer> firstSeries = new ArrayList<>();
        for(int i=1;i<=size;i++){
            firstSeries.add(i);
        }
        allSeries.add(firstSeries);
        int seriesAdded = 1;
        for(int i = size+1; i<=13; i++){
            ArrayList<Integer> temp = (ArrayList<Integer>) allSeries.get(seriesAdded - 1).clone();
            temp.remove(0);
            temp.add(i);
            allSeries.add(temp);
            seriesAdded ++;
        }
        System.out.println("printing all series generated!");
        for(int i=0;i<allSeries.size(); i++){
            for(int j = 0;j<allSeries.get(i).size(); j++){
                System.out.print(allSeries.get(i).get(j) + " ");
            }
            System.out.println("");
        }
        return allSeries;
    }

    public static int dpToPx(int dp) {
        return (int) (dp * Resources.getSystem().getDisplayMetrics().density);
    }

    public static ArrayList<ArrayList<Integer>> getAllSeriesContainingSubSeries(ArrayList<ArrayList<Integer>> allSeries, ArrayList<Integer> subSeries) {
        ArrayList<ArrayList<Integer>> answer = new ArrayList<>();
        for(int i=0;i<allSeries.size();i++){
            boolean toAddSeries = true;
            for(int j = 0;j<subSeries.size(); j++){
                if(!allSeries.get(i).contains(subSeries.get(j))) {
                    toAddSeries = false;
                    break;
                }
            }
            if(toAddSeries) {
                answer.add(allSeries.get(i));
            }
        }
        System.out.println("printing subset of all series!");
        for(int i=0;i<answer.size(); i++){
            for(int j = 0;j<answer.get(i).size(); j++){
                System.out.print(answer.get(i).get(j) + " ");
            }
            System.out.println("");
        }
        return answer;
    }

    public static boolean areTwoSeriesEquivalent(ArrayList<Card> series1, ArrayList<Card> series2) {
        int n1 = series1.size();
        int n2 = series2.size();
        if(n1!=n2)
            return false;
        ArrayList<Integer> series1WithoutSpecialCards = new ArrayList<>(), series2WithoutSpecialCards = new ArrayList<>();
        for(int i=0;i< n1;i++){
            if(series1.get(i).getNumber() != Constants.SPECIAL_CARD) {
                series1WithoutSpecialCards.add(series1.get(i).getNumber());
            }
        }
        for(int i=0;i< n2;i++){
            if(series2.get(i).getNumber() != Constants.SPECIAL_CARD) {
                series2WithoutSpecialCards.add(series2.get(i).getNumber());
            }
        }
        ArrayList<ArrayList<Integer>> allSeries = getAllSeriesOfSize(n1);
        ArrayList<ArrayList<Integer>> subset1 = getAllSeriesContainingSubSeries(allSeries, series1WithoutSpecialCards);
        ArrayList<ArrayList<Integer>> finalSubset = getAllSeriesContainingSubSeries(subset1, series2WithoutSpecialCards);
        if(finalSubset.size() > 0)
            return true;
        return false;
    }

    public static boolean toPickCard(ArrayList<Card> playerTurn, ArrayList<Card> lastTurn) {
        if(Objects.isNull(lastTurn) || lastTurn.size() < 1) {
            return true;
        }
        if (playerTurn.size() == 1 || areAllNumbersSame(playerTurn)) {
            if(lastTurn.size() == 1 || areAllNumbersSame(lastTurn)) {
                ArrayList<Card> tempCards = new ArrayList<>();
                for (int i = 0; i<playerTurn.size(); i++){
                    tempCards.add(playerTurn.get(i));
                }
                for (int i=0; i<lastTurn.size(); i++){
                    tempCards.add(lastTurn.get(i));
                }
                return !areAllNumbersSame(tempCards);
            }
            else return true;
        }
        if(Utils.isSeries(playerTurn)) {
            if(Utils.isSeries(lastTurn)) {
                return !areTwoSeriesEquivalent(playerTurn, lastTurn);
            }
            else {
                return true;
            }
        }
        return true;
    }

    public static ArrayList<Card> cloneListOfCards(ArrayList<Card> cards) {
        ArrayList<Card> result = new ArrayList<>();
        for(int i=0;i<cards.size();i++) {
            result.add(new Card(cards.get(i).getNumber(), cards.get(i).getSuit()));
        }
        return result;
    }
}
