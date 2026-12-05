// =========================================
// PetHome - Search Filter (script.js)
// Ye file sirf search.html page use karta hai.
// Kaam: user jo filter choose kare, sirf wahi pets dikhana.
// =========================================

// 1. Page ke zaroori elements ko pakadna (select karna)
var form = document.getElementById("filterForm");
var cards = document.querySelectorAll(".pet-card");
var noResult = document.getElementById("noResult");
var resultCount = document.getElementById("resultCount");

// 2. Filter karne wala function
function filterPets() {
    // User ne dropdown mein kya choose kiya, wo value lena
    var type = document.getElementById("petType").value;
    var age = document.getElementById("petAge").value;
    var location = document.getElementById("petLocation").value;

    var count = 0; // kitne pets dikh rahe hain

    // Har pet card ko ek-ek karke check karna
    for (var i = 0; i < cards.length; i++) {
        var card = cards[i];

        // Card ke data-type, data-age, data-location ko match karna
        // (filter khaali "" hai matlab "All", to sab match hoga)
        var typeMatch = (type === "" || card.dataset.type === type);
        var ageMatch = (age === "" || card.dataset.age === age);
        var locationMatch = (location === "" || card.dataset.location === location);

        // Teeno match hue to card dikhao, warna chhupa do
        if (typeMatch && ageMatch && locationMatch) {
            card.style.display = "block";
            count = count + 1;
        } else {
            card.style.display = "none";
        }
    }

    // Kitne pets mile, wo dikhana
    resultCount.textContent = count + " pet(s) found";

    // Ek bhi pet nahi mila to "No pet found" message dikhao
    if (count === 0) {
        noResult.style.display = "block";
    } else {
        noResult.style.display = "none";
    }
}

// 3. Search button dabane par filter chalana
form.addEventListener("submit", function (event) {
    event.preventDefault(); // page reload hone se rokna
    filterPets();
});

// 4. Dropdown badalte hi turant filter chalana
form.addEventListener("change", filterPets);

// 5. Reset button dabane par sab pets wapas dikhana
form.addEventListener("reset", function () {
    // reset hone ke baad filter chalana (thoda ruk ke)
    setTimeout(filterPets, 0);
});

// 6. Page khulte hi ek baar chalana (count dikhane ke liye)
filterPets();
