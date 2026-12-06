<?php
// =========================================
// admin.php - Admin Panel
// Admin saare users aur saare pets dekh sakta hai aur delete kar sakta hai
// =========================================
include "db.php";

// Sirf Admin hi ye page khol sakta hai
if (!isLoggedIn()) {
    header("Location: login.php");
    exit;
}
if (userRole() != "admin") {
    die("Only Admin can open this page. <a href='index.php'>Go Home</a>");
}

$message = "";

// ---------- Pet delete karna ----------
if (isset($_POST["delete_pet"])) {
    $petId = intval($_POST["delete_pet"]);
    $stmt = mysqli_prepare($conn, "DELETE FROM pets WHERE id = ?");
    mysqli_stmt_bind_param($stmt, "i", $petId);
    mysqli_stmt_execute($stmt);
    $message = "Pet deleted.";
}

// ---------- User delete karna ----------
if (isset($_POST["delete_user"])) {
    $delUserId = intval($_POST["delete_user"]);

    if ($delUserId == $_SESSION["user_id"]) {
        $message = "You cannot delete your own account.";
    } else {
        // User delete hote hi uske pets bhi delete ho jaate hain
        // (database.sql mein "ON DELETE CASCADE" ki wajah se)
        $stmt = mysqli_prepare($conn, "DELETE FROM users WHERE id = ?");
        mysqli_stmt_bind_param($stmt, "i", $delUserId);
        mysqli_stmt_execute($stmt);
        $message = "User and their pets deleted.";
    }
}

// ---------- Ginti (count) dikhane ke liye ----------
function countRows($conn, $sql) {
    $row = mysqli_fetch_row(mysqli_query($conn, $sql));
    return $row[0];
}
$totalUsers   = countRows($conn, "SELECT COUNT(*) FROM users");
$totalFosters = countRows($conn, "SELECT COUNT(*) FROM users WHERE role = 'foster'");
$totalSeekers = countRows($conn, "SELECT COUNT(*) FROM users WHERE role = 'seeker'");
$totalPets    = countRows($conn, "SELECT COUNT(*) FROM pets");

// ---------- Saare users aur pets ----------
$users = mysqli_query($conn, "SELECT * FROM users ORDER BY id DESC");
$pets  = mysqli_query($conn,
    "SELECT pets.*, users.name AS owner_name
     FROM pets JOIN users ON pets.user_id = users.id
     ORDER BY pets.id DESC");

$pageTitle = "Admin Panel";
include "header.php";
?>

    <div class="page-title">
        <h1>🛡️ Admin Panel</h1>
        <p>Welcome, <?php echo safe($_SESSION["name"]); ?></p>
    </div>

    <section class="section">

        <?php if ($message != "") { ?>
            <p class="msg msg-success"><?php echo safe($message); ?></p>
        <?php } ?>

        <!-- Stats boxes -->
        <div class="features">
            <div class="feature-box"><div class="icon">👥</div><h3><?php echo $totalUsers; ?></h3><p>Total Users</p></div>
            <div class="feature-box"><div class="icon">🏠</div><h3><?php echo $totalFosters; ?></h3><p>Fosters</p></div>
            <div class="feature-box"><div class="icon">🔍</div><h3><?php echo $totalSeekers; ?></h3><p>Seekers</p></div>
            <div class="feature-box"><div class="icon">🐾</div><h3><?php echo $totalPets; ?></h3><p>Pets Posted</p></div>
        </div>

        <!-- Users table -->
        <h2 style="margin-top:40px;">All Users</h2>
        <table class="data-table">
            <tr>
                <th>ID</th><th>Name</th><th>Email</th><th>Phone</th><th>City</th><th>Role</th><th>Action</th>
            </tr>
            <?php while ($u = mysqli_fetch_assoc($users)) { ?>
                <tr>
                    <td><?php echo $u["id"]; ?></td>
                    <td><?php echo safe($u["name"]); ?></td>
                    <td><?php echo safe($u["email"]); ?></td>
                    <td><?php echo safe($u["phone"]); ?></td>
                    <td><?php echo safe($u["city"]); ?></td>
                    <td><span class="tag"><?php echo safe($u["role"]); ?></span></td>
                    <td>
                        <?php if ($u["id"] != $_SESSION["user_id"]) { ?>
                            <form method="post" action="admin.php" onsubmit="return confirm('Delete this user and all their pets?');">
                                <input type="hidden" name="delete_user" value="<?php echo $u["id"]; ?>">
                                <button type="submit" class="btn btn-small btn-danger">Delete</button>
                            </form>
                        <?php } else { ?>
                            (You)
                        <?php } ?>
                    </td>
                </tr>
            <?php } ?>
        </table>

        <!-- Pets table -->
        <h2 style="margin-top:40px;">All Pet Posts</h2>
        <table class="data-table">
            <tr>
                <th>ID</th><th>Pet Name</th><th>Type</th><th>Age</th><th>Location</th><th>Posted By</th><th>Action</th>
            </tr>
            <?php while ($p = mysqli_fetch_assoc($pets)) { ?>
                <tr>
                    <td><?php echo $p["id"]; ?></td>
                    <td><a href="pet.php?id=<?php echo $p["id"]; ?>"><?php echo safe($p["name"]); ?></a></td>
                    <td><?php echo safe($p["type"]); ?></td>
                    <td><?php echo safe($p["age"]); ?></td>
                    <td><?php echo safe($p["location"]); ?></td>
                    <td><?php echo safe($p["owner_name"]); ?></td>
                    <td>
                        <form method="post" action="admin.php" onsubmit="return confirm('Delete this pet?');">
                            <input type="hidden" name="delete_pet" value="<?php echo $p["id"]; ?>">
                            <button type="submit" class="btn btn-small btn-danger">Delete</button>
                        </form>
                    </td>
                </tr>
            <?php } ?>
        </table>
    </section>

<?php include "footer.php"; ?>
