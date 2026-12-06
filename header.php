<?php
// =========================================
// header.php - Har page ka upar wala hissa (logo + menu)
// Use: $pageTitle set karo, phir include "header.php";
// =========================================

// Abhi kaunsa page khula hai (menu mein us link ko highlight karne ke liye)
$currentPage = basename($_SERVER["PHP_SELF"]);

// Menu link banane ka chhota function
function navLink($file, $text, $currentPage) {
    $class = ($file == $currentPage) ? ' class="active"' : '';
    echo '<a href="' . $file . '"' . $class . '>' . $text . '</a>';
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo safe($pageTitle); ?> - PetHome</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

    <!-- Header / Navigation Bar -->
    <header>
        <div class="logo">🐾 PetHome</div>
        <nav>
            <?php
            navLink("index.php", "Home", $currentPage);
            navLink("about.php", "About", $currentPage);
            navLink("search.php", "Search Pets", $currentPage);

            if (isLoggedIn()) {
                // Sirf Foster aur Admin pet post kar sakte hain
                if (userRole() == "foster" || userRole() == "admin") {
                    navLink("post-pet.php", "Post a Pet", $currentPage);
                }
                // Sirf Admin ko Admin Panel dikhega
                if (userRole() == "admin") {
                    navLink("admin.php", "Admin Panel", $currentPage);
                }
                echo '<a href="logout.php">Logout (' . safe($_SESSION["name"]) . ')</a>';
            } else {
                navLink("login.php", "Login", $currentPage);
                navLink("register.php", "Register", $currentPage);
            }
            ?>
        </nav>
    </header>
