<?php
// =========================================
// register.php - Registration Page
// Form bhara jaata hai -> data "users" table mein save hota hai
// =========================================
include "db.php";

$error = "";
$success = "";

// Jab form submit ho (method POST)
if ($_SERVER["REQUEST_METHOD"] == "POST") {

    // 1. Form se data lena (trim = aage-peeche ke space hatana)
    $role     = isset($_POST["role"]) ? $_POST["role"] : "";
    $name     = trim($_POST["name"]);
    $email    = trim($_POST["email"]);
    $phone    = trim($_POST["phone"]);
    $city     = trim($_POST["city"]);
    $pass     = $_POST["password"];

    // 2. Check karna (validation)
    if ($role != "foster" && $role != "seeker" && $role != "admin") {
        $error = "Please select Foster, Seeker or Admin.";
    } elseif ($name == "" || $email == "" || $phone == "" || $city == "") {
        $error = "Please fill all the fields.";
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = "Please enter a valid email.";
    } elseif (!preg_match("/^[0-9]{10}$/", $phone)) {
        $error = "Phone number must be 10 digits.";
    } elseif (strlen($pass) < 6) {
        $error = "Password must be at least 6 characters.";
    } else {

        // 3. Check karna ki ye email pehle se registered to nahi
        $stmt = mysqli_prepare($conn, "SELECT id FROM users WHERE email = ?");
        mysqli_stmt_bind_param($stmt, "s", $email);
        mysqli_stmt_execute($stmt);
        $result = mysqli_stmt_get_result($stmt);

        if (mysqli_num_rows($result) > 0) {
            $error = "This email is already registered. Please login.";
        } else {
            // 4. Password ko seedha save nahi karte, "hash" (code) bana ke save karte hain
            $hashedPass = password_hash($pass, PASSWORD_DEFAULT);

            // 5. Naya user database mein INSERT karna
            //    ? ki jagah values baad mein bharte hain (SQL Injection se bachav)
            $stmt = mysqli_prepare($conn,
                "INSERT INTO users (name, email, phone, city, password, role) VALUES (?, ?, ?, ?, ?, ?)");
            mysqli_stmt_bind_param($stmt, "ssssss", $name, $email, $phone, $city, $hashedPass, $role);

            if (mysqli_stmt_execute($stmt)) {
                $success = "Registration successful! You can now login.";
            } else {
                $error = "Something went wrong. Please try again.";
            }
        }
    }
}

$pageTitle = "Register";
include "header.php";
?>

    <div class="form-box">
        <h2>Create an Account</h2>

        <!-- Error / Success message -->
        <?php if ($error != "") { ?>
            <p class="msg msg-error"><?php echo safe($error); ?></p>
        <?php } ?>
        <?php if ($success != "") { ?>
            <p class="msg msg-success"><?php echo safe($success); ?> <a href="login.php">Login here</a></p>
        <?php } ?>

        <form action="register.php" method="post">

            <label>Register As</label>
            <div class="role-options">
                <label><input type="radio" name="role" value="foster" required> 🏠 Foster</label>
                <label><input type="radio" name="role" value="seeker"> 🔍 Seeker</label>
                <label><input type="radio" name="role" value="admin"> 🛡️ Admin</label>
            </div>

            <label for="name">Full Name</label>
            <input type="text" id="name" name="name" placeholder="Enter your name" required>

            <label for="email">Email</label>
            <input type="email" id="email" name="email" placeholder="Enter your email" required>

            <label for="phone">Phone Number</label>
            <input type="tel" id="phone" name="phone" placeholder="10 digit phone number" pattern="[0-9]{10}" required>

            <label for="city">City</label>
            <input type="text" id="city" name="city" placeholder="Enter your city" required>

            <label for="password">Password</label>
            <input type="password" id="password" name="password" placeholder="Minimum 6 characters" minlength="6" required>

            <button type="submit" class="btn">Register</button>
        </form>

        <p class="small-text">Already have an account? <a href="login.php">Login here</a></p>
    </div>

<?php include "footer.php"; ?>
