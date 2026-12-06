<?php
// =========================================
// about.php - About Page (sirf jaankari, database ka kaam nahi)
// =========================================
include "db.php";
$pageTitle = "About Us";
include "header.php";
?>

    <div class="page-title">
        <h1>About PetHome</h1>
        <p>Connecting pets with loving families</p>
    </div>

    <section class="section">
        <div class="about-text">
            <h3>🐾 Who We Are</h3>
            <p>PetHome is a simple pet adoption website. Many pets on the streets and in shelters
               need a home. Our website helps people find these pets and adopt them easily.</p>
        </div>

        <div class="about-text">
            <h3>🎯 Our Aim</h3>
            <ul>
                <li>Help homeless pets find a family.</li>
                <li>Make pet adoption easy and safe.</li>
                <li>Connect fosters (pet carers) with seekers (adopters).</li>
            </ul>
        </div>

        <div class="about-text">
            <h3>👥 Types of Users</h3>
            <ul>
                <li><b>Foster:</b> Takes care of pets and posts them for adoption.</li>
                <li><b>Seeker:</b> Searches pets and contacts the foster to adopt.</li>
                <li><b>Admin:</b> Manages users and pet posts.</li>
            </ul>
        </div>

        <div class="about-text">
            <h3>💻 Technology Used</h3>
            <ul>
                <li><b>HTML</b> - structure of the web pages (front-end).</li>
                <li><b>CSS</b> - design, colors and layout (front-end).</li>
                <li><b>PHP</b> - server side code: register, login, post pet, search (back-end).</li>
                <li><b>MySQL</b> - database to store users and pets (back-end).</li>
                <li><b>XAMPP</b> - to run Apache server and MySQL on the computer.</li>
            </ul>
        </div>
    </section>

<?php include "footer.php"; ?>
