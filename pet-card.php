<?php
// =========================================
// pet-card.php - Ek pet ka card dikhata hai
// Isse include karne se pehle $pet variable mein database ki ek row honi chahiye
// (index.php aur search.php dono isi file ko use karte hain)
// =========================================
?>
<div class="pet-card">
    <div class="pet-img">
        <?php if ($pet["photo"] != "") { ?>
            <img src="uploads/<?php echo safe($pet["photo"]); ?>" alt="<?php echo safe($pet["name"]); ?>">
        <?php } else { ?>
            <?php echo petEmoji($pet["type"]); ?>
        <?php } ?>
    </div>
    <div class="pet-info">
        <span class="tag"><?php echo safe($pet["type"]); ?></span>
        <h3><?php echo safe($pet["name"]); ?></h3>
        <p><b>Age:</b> <?php echo safe($pet["age"]); ?></p>
        <p><b>Location:</b> <?php echo safe($pet["location"]); ?></p>
        <a href="pet.php?id=<?php echo $pet["id"]; ?>" class="btn">View &amp; Adopt</a>
    </div>
</div>
