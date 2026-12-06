<?php
// =========================================
// search.php - Search Pets Page
// Filter (type, age, location) ke hisaab se database se pets nikalta hai
// =========================================
include "db.php";

// 1. URL se filter values lena (jaise search.php?type=Dog&age=young&location=Delhi)
$type     = isset($_GET["type"]) ? $_GET["type"] : "";
$age      = isset($_GET["age"]) ? $_GET["age"] : "";
$location = isset($_GET["location"]) ? $_GET["location"] : "";

// 2. SQL query banana. "WHERE 1=1" se shuru karte hain taaki
//    har filter ke liye aaram se "AND ..." jod sakein
$sql    = "SELECT * FROM pets WHERE 1=1";
$types  = "";       // bind_param ke liye types ("s" = string)
$values = array();  // ? ki jagah aane wali values

if ($type != "") {
    $sql .= " AND type = ?";
    $types .= "s";
    $values[] = $type;
}
if ($age != "") {
    $sql .= " AND age_group = ?";
    $types .= "s";
    $values[] = $age;
}
if ($location != "") {
    $sql .= " AND location = ?";
    $types .= "s";
    $values[] = $location;
}
$sql .= " ORDER BY id DESC";

// 3. Query chalana
$stmt = mysqli_prepare($conn, $sql);
if ($types != "") {
    mysqli_stmt_bind_param($stmt, $types, ...$values);
}
mysqli_stmt_execute($stmt);
$result = mysqli_stmt_get_result($stmt);
$count = mysqli_num_rows($result);

// 4. Location dropdown ke liye database mein jitni cities hain wo lena
$cities = mysqli_query($conn, "SELECT DISTINCT location FROM pets ORDER BY location");

// Dropdown mein pehle chuna hua option "selected" rakhne ke liye
function selected($a, $b) {
    return ($a == $b) ? "selected" : "";
}

$pageTitle = "Search Pets";
include "header.php";
?>

    <div class="page-title">
        <h1>Search Pets</h1>
        <p>Use the filters to find the right pet for you</p>
    </div>

    <section class="section">
        <!-- Filter Box (GET method: filters URL mein dikhte hain) -->
        <form class="filter-box" action="search.php" method="get">
            <div class="filter-item">
                <label for="petType">Pet Type</label>
                <select id="petType" name="type">
                    <option value="">All</option>
                    <option value="Dog" <?php echo selected($type, "Dog"); ?>>Dog</option>
                    <option value="Cat" <?php echo selected($type, "Cat"); ?>>Cat</option>
                    <option value="Other" <?php echo selected($type, "Other"); ?>>Other</option>
                </select>
            </div>

            <div class="filter-item">
                <label for="petAge">Age</label>
                <select id="petAge" name="age">
                    <option value="">Any Age</option>
                    <option value="baby" <?php echo selected($age, "baby"); ?>>Below 1 Year</option>
                    <option value="young" <?php echo selected($age, "young"); ?>>1 - 3 Years</option>
                    <option value="adult" <?php echo selected($age, "adult"); ?>>Above 3 Years</option>
                </select>
            </div>

            <div class="filter-item">
                <label for="petLocation">Location</label>
                <select id="petLocation" name="location">
                    <option value="">All Cities</option>
                    <?php while ($c = mysqli_fetch_assoc($cities)) { ?>
                        <option value="<?php echo safe($c["location"]); ?>" <?php echo selected($location, $c["location"]); ?>>
                            <?php echo safe($c["location"]); ?>
                        </option>
                    <?php } ?>
                </select>
            </div>

            <div class="filter-item">
                <button type="submit" class="btn">🔍 Search</button>
                <a href="search.php" class="btn btn-outline">Reset</a>
            </div>
        </form>

        <p class="result-count"><?php echo $count; ?> pet(s) found</p>

        <?php if ($count == 0) { ?>
            <p class="no-result">😿 Sorry, no pet found. Try other filters.</p>
        <?php } ?>

        <!-- Pet Results -->
        <div class="pet-list">
            <?php
            while ($pet = mysqli_fetch_assoc($result)) {
                include "pet-card.php";
            }
            ?>
        </div>
    </section>

<?php include "footer.php"; ?>
