package pethome;

// =========================================
// Util.java - Chhote helper functions jo har page use karta hai
// =========================================

public class Util {

    // User ka likha text page pe safely dikhana (HTML / script attack se bachav)
    // Jaise "<script>" ko "&lt;script&gt;" bana deta hai, taaki wo sirf text dikhe
    public static String safe(Object value) {
        if (value == null) return "";
        String text = value.toString();
        StringBuilder sb = new StringBuilder();
        for (char ch : text.toCharArray()) {
            switch (ch) {
                case '<':  sb.append("&lt;");   break;
                case '>':  sb.append("&gt;");   break;
                case '&':  sb.append("&amp;");  break;
                case '"':  sb.append("&quot;"); break;
                case '\'': sb.append("&#39;");  break;
                default:   sb.append(ch);
            }
        }
        return sb.toString();
    }

    // Form se aayi value lena: null ho to "" , aur aage-peeche ke space hatana
    public static String clean(String value) {
        return (value == null) ? "" : value.trim();
    }

    // Pet ki photo nahi hai to type ke hisaab se emoji dikhana
    public static String petEmoji(Object type) {
        if ("Dog".equals(type)) return "🐶";
        if ("Cat".equals(type)) return "🐱";
        return "🐾";
    }

    // Dropdown mein pehle chuna hua option "selected" rakhna
    public static String selected(String a, String b) {
        return a.equals(b) ? "selected" : "";
    }

    // Text ko number mein badalna (jaise "5" -> 5). Galat value ho to 0
    public static int toInt(String value) {
        try {
            return Integer.parseInt(value.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    // Database ki date ko aasan format mein dikhana, jaise "08 Dec 2026"
    public static String formatDate(Object value) {
        if (value == null) return "";
        if (value instanceof java.time.LocalDateTime) {
            return ((java.time.LocalDateTime) value).format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy"));
        }
        if (value instanceof java.util.Date) {
            return new java.text.SimpleDateFormat("dd MMM yyyy").format((java.util.Date) value);
        }
        return value.toString();
    }
}
