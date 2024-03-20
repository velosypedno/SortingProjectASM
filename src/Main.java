import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Pair[] pairs = new Pair[100];
        String substring = args[0];
        int substringLength = substring.length();
        String line = "";
        Scanner scanner = new Scanner(System.in);

        int index = 0;

        while (scanner.hasNextLine()) {
            line = scanner.nextLine();
            int lineLength = line.length();
            int i = 0;
            int counter = 0;
            while (i + substringLength <= lineLength) {
                if (atIndexSubstring(line, substring, i)) {
                    i += substringLength;
                    counter++;
                } else {
                    i++;
                }
            }
            pairs[index] = new Pair(counter, index);
            index++;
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