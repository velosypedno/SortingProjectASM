import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        String substring = "aa";
        String line = "abaaba";
        System.out.println(atIndexSubstring(line, substring, 2));
        System.out.println(atIndexSubstring(line, substring, 3));


    }

    private static boolean atIndexSubstring(String string, String substring, int index) {
        int substringLength = substring.length();
        for (int i = 0; i < substringLength; i++) {
            if (string.charAt(index + i) != substring.charAt(i)) return false;
        }
        return true;
    }
}