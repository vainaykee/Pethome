<?php
// =========================================
// login.php - Login Page
// Email + password check karke user ko login karta hai (session mein save)
// =========================================
include "db.php";

$error = "";

if ($_SERVER["REQUEST_METHOD"] == "POST") {

    $email = trim($_POST["email"]);
    $pass  = $_POST["password"];

    // 1. Is email wala user database mein dhundhna
    $stmt = mysqli_prepare($conn, "SELECT * FROM users WHERE email = ?");
    mysqli_stmt_bind_param($stmt, "s", $email);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);
    $user = mysqli_fetch_assoc($result);

    // 2. User mila aur password sahi hai?
    //    password_verify() likhe hue password ko saved hash se match karta hai
    if ($user && password_verify($pass, $user["password"])) {

        // 3. User ki details session mein save karna (ab user "logged in" hai)
        $_SESSION["user_id"] = $user["id"];
        $_SESSION["name"]    = $user["name"];
        $_SESSION["role"]    = $user["role"];

        // 4. Role ke hisaab se sahi page pe bhejna
        if ($user["role"] == "admin") {
            header("Location: admin.php");
        } elseif ($user["role"] == "foster") {
            header("Location: post-pet.php");
        } else {
            header("Location: search.php");
        }
        exit;
    } else {
        $error = "Wrong email or password.";
    }
}

$pageTitle = "Login";
include "header.php";
?>

    <div class="form-box">
        <h2>Login to PetHome</h2>

        <?php if ($error != "") { ?>
            <p class="msg msg-error"><?php echo safe($error); ?></p>
        <?php } ?>

        <form action="login.php" method="post">

            <label for="loginEmail">Email</label>
            <input type="email" id="loginEmail" name="email" placeholder="Enter your email" required>

            <label for="loginPassword">Password</label>
            <input type="password" id="loginPassword" name="password" placeholder="Enter your password" required>

            <button type="submit" class="btn">Login</button>
        </form>

        <p class="small-text">New user? <a href="register.php">Register here</a></p>
        <p class="small-text" style="font-size:13px; color:#777;">
            Your role (Foster / Seeker / Admin) is taken from your account automatically.
        </p>
    </div>

<?php include "footer.php"; ?>
