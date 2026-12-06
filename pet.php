<?php
// =========================================
// pet.php - Ek pet ki poori details + Foster ka contact
// URL: pet.php?id=3
// =========================================
include "db.php";

// 1. URL se pet ki id lena (intval = number mein badalna)
$id = isset($_GET["id"]) ? intval($_GET["id"]) : 0;

// 2. Pet ki details + usko post karne wale foster ki details (JOIN)
$stmt = mysqli_prepare($conn,
    "SELECT pets.*, users.name AS owner_name, users.phone, users.email, users.city
     FROM pets
     JOIN users ON pets.user_id = users.id
     WHERE pets.id = ?");
mysqli_stmt_bind_param($stmt, "i", $id);
mysqli_stmt_execute($stmt);
$pet = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));

$pageTitle = $pet ? $pet["name"] : "Pet Not Found";
include "header.php";
?>

    <?php if (!$pet) { ?>

        <div class="form-box">
            <h2>Pet not found 😿</h2>
            <p class="small-text"><a href="search.php">Go back to Search</a></p>
        </div>

    <?php } else { ?>

        <div class="form-box pet-detail">
            <div class="pet-img">
                <?php if ($pet["photo"] != "") { ?>
                    <img src="uploads/<?php echo safe($pet["photo"]); ?>" alt="<?php echo safe($pet["name"]); ?>">
                <?php } else { ?>
                    <?php echo petEmoji($pet["type"]); ?>
                <?php } ?>
            </div>

            <h2><?php echo safe($pet["name"]); ?></h2>

            <table class="detail-table">
                <tr><th>Type</th>     <td><?php echo safe($pet["type"]); ?></td></tr>
                <tr><th>Breed</th>    <td><?php echo safe($pet["breed"]); ?></td></tr>
                <tr><th>Age</th>      <td><?php echo safe($pet["age"]); ?></td></tr>
                <tr><th>Gender</th>   <td><?php echo safe($pet["gender"]); ?></td></tr>
                <tr><th>Location</th> <td><?php echo safe($pet["location"]); ?></td></tr>
                <tr><th>About</th>    <td><?php echo safe($pet["about"]); ?></td></tr>
            </table>

            <h3 style="margin-top:20px; color:#c4621c;">📞 Contact Foster to Adopt</h3>

            <?php if (isLoggedIn()) { ?>
                <!-- Login user ko hi foster ka contact dikhta hai -->
                <table class="detail-table">
                    <tr><th>Name</th>  <td><?php echo safe($pet["owner_name"]); ?></td></tr>
                    <tr><th>Phone</th> <td><?php echo safe($pet["phone"]); ?></td></tr>
                    <tr><th>Email</th> <td><?php echo safe($pet["email"]); ?></td></tr>
                    <tr><th>City</th>  <td><?php echo safe($pet["city"]); ?></td></tr>
                </table>
            <?php } else { ?>
                <p class="msg msg-error">Please <a href="login.php">login</a> to see the foster's contact details.</p>
            <?php } ?>

            <p class="small-text"><a href="search.php">&larr; Back to Search</a></p>
        </div>

    <?php } ?>

<?php include "footer.php"; ?>
