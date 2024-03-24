import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Pair[] pairs = new Pair[100];
        String substring = args[0];
        int substringLength = substring.length();
        String line = "";
        Scanner scanner = new Scanner(System.in);

        int pairIndex = 0;

        while (scanner.hasNextLine()) {
            line = scanner.nextLine();
            int lineLength = line.length();
            int indexArLine = 0;
            int counter = 0;
            while (indexArLine + substringLength <= lineLength) {
                if (atIndexSubstring(line, substring, indexArLine)) {
                    indexArLine += substringLength;
                    counter++;
                } else {
                    indexArLine++;
                }
            }
            pairs[pairIndex] = new Pair(counter, pairIndex);
            pairIndex++;
        }
        pairIndex--;

        boolean isSwapped = true;

        while (isSwapped) {
            isSwapped = false;
            for (int i = 0; i < pairIndex; i++) {
                if (pairs[i].arg1 > pairs[i+1].arg1) {
                    Pair temp = pairs[i];
                    pairs[i] = pairs[i+1];
                    pairs[i+1] = temp;
                    isSwapped = true;
                }
            }
        }


        for (Pair pair : pairs) {
            if (pair == null) break;
            System.out.println(pair.arg1 + " " + pair.arg2);
        }
    }

    private static boolean atIndexSubstring(String string, String substring, int index) {
        int substringLength = substring.length();
        for (int i = 0; i < substringLength; i++) {
            if (string.charAt(index + i) != substring.charAt(i)) return false;
        }
        return true;
    }
}