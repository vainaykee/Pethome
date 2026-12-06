<?php
// =========================================
// post-pet.php - Foster naya pet post karta hai + apne posted pets dekh/delete kar sakta hai
// Sirf Foster aur Admin ke liye
// =========================================
include "db.php";

// 1. Login nahi hai ya Seeker hai -> is page pe aane ki permission nahi
if (!isLoggedIn()) {
    header("Location: login.php");
    exit;
}
if (userRole() != "foster" && userRole() != "admin") {
    die("Only Foster or Admin can post a pet. <a href='index.php'>Go Home</a>");
}

$userId = $_SESSION["user_id"];
$error = "";
$success = "";

// ---------- A. Apna pet DELETE karna ----------
if (isset($_POST["delete_id"])) {
    $deleteId = intval($_POST["delete_id"]);
    // user_id bhi check karte hain taaki koi doosre ka pet delete na kar sake
    $stmt = mysqli_prepare($conn, "DELETE FROM pets WHERE id = ? AND user_id = ?");
    mysqli_stmt_bind_param($stmt, "ii", $deleteId, $userId);
    mysqli_stmt_execute($stmt);
    $success = "Pet post deleted.";
}

// ---------- B. Naya pet POST karna ----------
elseif ($_SERVER["REQUEST_METHOD"] == "POST") {

    $name      = trim($_POST["petName"]);
    $type      = $_POST["type"];
    $breed     = trim($_POST["breed"]);
    $age       = trim($_POST["age"]);
    $ageGroup  = $_POST["age_group"];
    $gender    = $_POST["gender"];
    $location  = trim($_POST["location"]);
    $about     = trim($_POST["about"]);
    $photoName = "";   // photo nahi di to khaali rahega (card pe emoji dikhega)

    // Validation
    if ($name == "" || $age == "" || $location == "") {
        $error = "Please fill Pet Name, Age and Location.";
    } elseif (!in_array($type, array("Dog", "Cat", "Other"))) {
        $error = "Please select pet type.";
    } elseif (!in_array($ageGroup, array("baby", "young", "adult"))) {
        $error = "Please select age group.";
    }

    // Photo upload (agar user ne photo choose ki hai)
    if ($error == "" && isset($_FILES["photo"]) && $_FILES["photo"]["name"] != "") {
        $allowed = array("jpg", "jpeg", "png", "gif", "webp");
        $ext = strtolower(pathinfo($_FILES["photo"]["name"], PATHINFO_EXTENSION));

        if (!in_array($ext, $allowed)) {
            $error = "Only JPG, PNG, GIF or WEBP images are allowed.";
        } elseif ($_FILES["photo"]["size"] > 2 * 1024 * 1024) {
            $error = "Photo must be smaller than 2 MB.";
        } else {
            // Har photo ko alag naam dena (time + random number), taaki naam same na ho
            $photoName = time() . "_" . rand(1000, 9999) . "." . $ext;
            // Photo ko "uploads" folder mein save karna
            move_uploaded_file($_FILES["photo"]["tmp_name"], "uploads/" . $photoName);
        }
    }

    // Sab sahi hai to database mein INSERT karna
    if ($error == "") {
        $stmt = mysqli_prepare($conn,
            "INSERT INTO pets (user_id, name, type, breed, age, age_group, gender, location, photo, about)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
        mysqli_stmt_bind_param($stmt, "isssssssss",
            $userId, $name, $type, $breed, $age, $ageGroup, $gender, $location, $photoName, $about);

        if (mysqli_stmt_execute($stmt)) {
            $success = "Pet posted successfully! It is now visible on the Search page.";
        } else {
            $error = "Something went wrong. Please try again.";
        }
    }
}

// ---------- C. Is user ke posted pets lena ----------
$stmt = mysqli_prepare($conn, "SELECT * FROM pets WHERE user_id = ? ORDER BY id DESC");
mysqli_stmt_bind_param($stmt, "i", $userId);
mysqli_stmt_execute($stmt);
$myPets = mysqli_stmt_get_result($stmt);

$pageTitle = "Post a Pet";
include "header.php";
?>

    <div class="form-box">
        <h2>Post a Pet for Adoption</h2>

        <?php if ($error != "") { ?>
            <p class="msg msg-error"><?php echo safe($error); ?></p>
        <?php } ?>
        <?php if ($success != "") { ?>
            <p class="msg msg-success"><?php echo safe($success); ?></p>
        <?php } ?>

        <!-- enctype="multipart/form-data" photo upload ke liye zaroori hai -->
        <form action="post-pet.php" method="post" enctype="multipart/form-data">

            <label for="petName">Pet Name</label>
            <input type="text" id="petName" name="petName" placeholder="Eg. Bruno" required>

            <label for="type">Pet Type</label>
            <select id="type" name="type" required>
                <option value="">-- Select --</option>
                <option value="Dog">Dog</option>
                <option value="Cat">Cat</option>
                <option value="Other">Other</option>
            </select>

            <label for="breed">Breed</label>
            <input type="text" id="breed" name="breed" placeholder="Eg. Labrador">

            <label for="age">Age</label>
            <input type="text" id="age" name="age" placeholder="Eg. 2 Years or 6 Months" required>

            <label for="age_group">Age Group (used in search filter)</label>
            <select id="age_group" name="age_group" required>
                <option value="">-- Select --</option>
                <option value="baby">Below 1 Year</option>
                <option value="young">1 - 3 Years</option>
                <option value="adult">Above 3 Years</option>
            </select>

            <label for="gender">Gender</label>
            <select id="gender" name="gender">
                <option value="Male">Male</option>
                <option value="Female">Female</option>
            </select>

            <label for="location">Location (City)</label>
            <input type="text" id="location" name="location" placeholder="Eg. Delhi" required>

            <label for="photo">Pet Photo (optional)</label>
            <input type="file" id="photo" name="photo" accept="image/*">

            <label for="about">About the Pet</label>
            <textarea id="about" name="about" rows="4" placeholder="Write something about the pet"></textarea>

            <button type="submit" class="btn">Post Pet</button>
        </form>
    </div>

    <!-- Is foster ke apne posted pets -->
    <section class="section">
        <h2>My Posted Pets</h2>
        <?php if (mysqli_num_rows($myPets) == 0) { ?>
            <p class="no-result">You have not posted any pet yet.</p>
        <?php } else { ?>
            <table class="data-table">
                <tr>
                    <th>Name</th><th>Type</th><th>Age</th><th>Location</th><th>Action</th>
                </tr>
                <?php while ($p = mysqli_fetch_assoc($myPets)) { ?>
                    <tr>
                        <td><a href="pet.php?id=<?php echo $p["id"]; ?>"><?php echo safe($p["name"]); ?></a></td>
                        <td><?php echo safe($p["type"]); ?></td>
                        <td><?php echo safe($p["age"]); ?></td>
                        <td><?php echo safe($p["location"]); ?></td>
                        <td>
                            <form method="post" action="post-pet.php" onsubmit="return confirm('Delete this pet?');">
                                <input type="hidden" name="delete_id" value="<?php echo $p["id"]; ?>">
                                <button type="submit" class="btn btn-small btn-danger">Delete</button>
                            </form>
                        </td>
                    </tr>
                <?php } ?>
            </table>
        <?php } ?>
    </section>

<?php include "footer.php"; ?>
