package com.example.minimum;

import java.io.Serializable;

public enum Suit implements Serializable {
    PAAN ("Paan", "P"),
    CHIDI ("Chidi", "C"),
    EENT ("Eent", "E"),
    HUKUM ("Hukum", "H");

    private final String name;
    private final String shortNotation;
    Suit(String name, String shortNotation) {
        this.name = name;
        this.shortNotation = shortNotation;
    }

    public String getName(){
        return this.name;
    }

    public String getShortNotation(){
        return this.shortNotation;
    }
    Suit(String name){
        this.name = name;
        switch (name) {
            case "Paan":
                this.shortNotation = "P";
                break;
            case "Chidi":
                this.shortNotation = "C";
                break;
            case "Eent":
                this.shortNotation = "E";
                break;
            default:
                this.shortNotation = "H";
        }
    }
}
