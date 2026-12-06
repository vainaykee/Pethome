<?php
// =========================================
// logout.php - User ko logout karta hai
// =========================================
include "db.php";

// Session ka saara data mita dena
session_destroy();

// Home page pe wapas bhejna
header("Location: index.php");
exit;
?>
