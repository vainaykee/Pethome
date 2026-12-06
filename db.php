<?php
// =========================================
// db.php - Database Connection
// Har PHP page sabse upar ise include karta hai:  include "db.php";
// =========================================

// Session start karna (login yaad rakhne ke liye)
session_start();

// XAMPP ki default settings
$host     = "localhost";   // server
$username = "root";        // XAMPP ka default user
$password = "";            // XAMPP mein root ka password khaali hota hai
$database = "pethome";     // hamara database (database.sql se banta hai)

// MySQL se connect karna
$conn = mysqli_connect($host, $username, $password, $database);

// Agar connection fail ho jaye to error dikhana
if (!$conn) {
    die("Database connection failed: " . mysqli_connect_error());
}

// Hindi/emoji jaise characters sahi save hon
mysqli_set_charset($conn, "utf8mb4");


// ---------- Chhote helper functions ----------

// User ka likha text page pe safely dikhana (HTML/script attack se bachav)
function safe($text) {
    return htmlspecialchars($text, ENT_QUOTES, "UTF-8");
}

// Kya koi user login hai?
function isLoggedIn() {
    return isset($_SESSION["user_id"]);
}

// Login user ka role (foster / seeker / admin), login nahi to ""
function userRole() {
    return isset($_SESSION["role"]) ? $_SESSION["role"] : "";
}

// Pet ki photo nahi hai to type ke hisaab se emoji dikhana
function petEmoji($type) {
    if ($type == "Dog") return "🐶";
    if ($type == "Cat") return "🐱";
    return "🐾";
}
?>
