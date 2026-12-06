<?php
// =========================================
// index.php - Home Page
// =========================================
include "db.php";

// Database se sabse naye 4 pets lena
$result = mysqli_query($conn, "SELECT * FROM pets ORDER BY id DESC LIMIT 4");

$pageTitle = "Home";
include "header.php";
?>

    <!-- Hero Section -->
    <section class="hero">
        <div class="big-emoji">🐶 🐱</div>
        <h1>Find Your New Best Friend</h1>
        <p>Adopt a pet, foster a pet, and give them a loving home.</p>
        <a href="search.php" class="btn">Search Pets</a>
        <?php if (!isLoggedIn()) { ?>
            <a href="register.php" class="btn btn-outline">Join Us</a>
        <?php } ?>
    </section>

    <!-- How It Works Section -->
    <section class="section">
        <h2>How It Works</h2>
        <div class="features">
            <div class="feature-box">
                <div class="icon">🏠</div>
                <h3>Foster</h3>
                <p>A foster takes care of a pet for some time and posts the pet on the website for adoption.</p>
            </div>
            <div class="feature-box">
                <div class="icon">🔍</div>
                <h3>Seeker</h3>
                <p>A seeker searches for pets by type, age and location and adopts the one they like.</p>
            </div>
            <div class="feature-box">
                <div class="icon">🛡️</div>
                <h3>Admin</h3>
                <p>The admin manages users and pet posts and keeps the website safe.</p>
            </div>
        </div>
    </section>

    <!-- Recent Pets Section (database se) -->
    <section class="section">
        <h2>Recently Added Pets</h2>
        <div class="pet-list">
            <?php
            // Har row (pet) ke liye ek card dikhana
            while ($pet = mysqli_fetch_assoc($result)) {
                include "pet-card.php";
            }
            ?>
        </div>
        <p style="text-align:center; margin-top:20px;">
            <a href="search.php" class="btn">View All Pets</a>
        </p>
    </section>

<?php include "footer.php"; ?>
