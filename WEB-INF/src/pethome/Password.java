package pethome;

// =========================================
// Password.java - Password ko safe banana (Hashing)
// Asli password kabhi save nahi karte. Uska "hash" (code) save karte hain.
// Java ka built-in PBKDF2 algorithm use kiya hai (koi extra library nahi chahiye).
// =========================================

import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class Password {

    private static final int ITERATIONS = 65536;   // kitni baar hash karna hai (zyada = zyada safe)
    private static final int KEY_LENGTH = 256;     // hash ki length (bits)

    // Naya password -> hash banana (registration ke time)
    // Result aisa dikhta hai: 65536:salt:hash
    public static String hash(String password) {
        byte[] salt = new byte[16];
        new SecureRandom().nextBytes(salt);   // har user ka alag random "salt"
        byte[] hash = pbkdf2(password, salt, ITERATIONS);
        return ITERATIONS + ":" + Base64.getEncoder().encodeToString(salt)
                          + ":" + Base64.getEncoder().encodeToString(hash);
    }

    // Login ke time: likha hua password saved hash se match karta hai ya nahi
    public static boolean verify(String password, String stored) {
        try {
            String[] parts = stored.split(":");
            int iterations = Integer.parseInt(parts[0]);
            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] expected = Base64.getDecoder().decode(parts[2]);
            byte[] actual = pbkdf2(password, salt, iterations);
            return MessageDigest.isEqual(expected, actual);
        } catch (Exception e) {
            return false;   // galat format = match nahi
        }
    }

    private static byte[] pbkdf2(String password, byte[] salt, int iterations) {
        try {
            PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, iterations, KEY_LENGTH);
            SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            return factory.generateSecret(spec).getEncoded();
        } catch (Exception e) {
            throw new RuntimeException("Password hashing failed", e);
        }
    }

    // Sample data ke liye hash banane ka chhota tool:
    // java -cp WEB-INF/classes pethome.Password admin123
    public static void main(String[] args) {
        for (String p : args) {
            System.out.println(p + " -> " + hash(p));
        }
    }
}
