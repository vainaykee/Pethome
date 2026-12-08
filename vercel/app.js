// =========================================
// app.js - PetHome (Vercel version)
// Vercel Java nahi chalata, isliye is copy mein saara kaam JavaScript karta hai.
// Database ki jagah browser ka localStorage use hota hai.
// =========================================

// ---------- 1. Helper functions ----------

// User ka text page pe safely dikhana (HTML / script attack se bachav)
function safe(value) {
    return String(value == null ? "" : value)
        .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

// Photo nahi hai to type ke hisaab se emoji
function petEmoji(type) {
    if (type === "Dog") return "🐶";
    if (type === "Cat") return "🐱";
    return "🐾";
}

// Password ko seedha save nahi karte: SHA-256 hash banate hain
async function hashPassword(password) {
    const data = new TextEncoder().encode("pethome:" + password);
    const buf = await crypto.subtle.digest("SHA-256", data);
    return Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, "0")).join("");
}

// Date ko aasan format mein dikhana, jaise "08 Dec 2026"
function formatDate(iso) {
    if (!iso) return "";
    return new Date(iso).toLocaleDateString("en-GB", { day: "2-digit", month: "short", year: "numeric" });
}

// URL se value lena (jaise search.html?type=Dog)
function param(name) {
    return new URLSearchParams(location.search).get(name) || "";
}

// ---------- 2. "Database" (localStorage) ----------

function load(key) { return JSON.parse(localStorage.getItem(key) || "[]"); }
function save(key, list) { localStorage.setItem(key, JSON.stringify(list)); }
function getUsers() { return load("ph_users"); }
function getPets() { return load("ph_pets"); }
function nextId(list) { return list.reduce((max, x) => Math.max(max, x.id), 0) + 1; }

// Pehli baar website khulne pe sample data daalna (database.sql jaisa hi)
async function setupData() {
    if (localStorage.getItem("ph_users")) return;
    save("ph_users", [
        { id: 1, name: "Admin",       email: "admin@pethome.com",  phone: "9999999999", city: "Delhi",   role: "admin",  password: await hashPassword("admin123") },
        { id: 2, name: "Riya Sharma", email: "foster@pethome.com", phone: "9876543210", city: "Delhi",   role: "foster", password: await hashPassword("foster123") },
        { id: 3, name: "Aman Verma",  email: "seeker@pethome.com", phone: "9123456780", city: "Lucknow", role: "seeker", password: await hashPassword("seeker123") }
    ]);
    const p = (id, name, type, breed, age, age_group, gender, location, about) =>
        ({ id, user_id: 2, name, type, breed, age, age_group, gender, location, photo: "", about, created_at: new Date().toISOString() });
    save("ph_pets", [
        p(1, "Moti",  "Dog",   "Indie",           "3 Years",  "young", "Male",   "Pune",    "Indie dog, very loyal."),
        p(2, "Bunny", "Other", "Rabbit",          "1 Year",   "young", "Female", "Mumbai",  "Small rabbit, eats carrots."),
        p(3, "Snowy", "Cat",   "Persian",         "8 Months", "baby",  "Female", "Lucknow", "White kitten, very playful."),
        p(4, "Rocky", "Dog",   "German Shepherd", "4 Years",  "adult", "Male",   "Jaipur",  "German Shepherd, well trained."),
        p(5, "Luna",  "Cat",   "Indian",          "3 Years",  "young", "Female", "Delhi",   "Indoor cat, very loving."),
        p(6, "Sheru", "Dog",   "Indie",           "6 Months", "baby",  "Male",   "Lucknow", "Active puppy, loves to run."),
        p(7, "Kitty", "Cat",   "Persian",         "1 Year",   "young", "Female", "Mumbai",  "Calm and cute Persian cat."),
        p(8, "Bruno", "Dog",   "Labrador",        "2 Years",  "young", "Male",   "Delhi",   "Friendly and playful Labrador.")
    ]);
}

// ---------- 3. Login (session) ----------

function currentUser() {
    const id = Number(localStorage.getItem("ph_login"));
    return getUsers().find(u => u.id === id) || null;
}

// ---------- 4. Header (menu) aur pet card ----------

function renderHeader() {
    const user = currentUser();
    const page = location.pathname.split("/").pop() || "index.html";
    const link = (file, text) =>
        `<a href="${file}"${(file === page || (page === "index" && file === "index.html") || file === page + ".html") ? ' class="active"' : ""}>${text}</a>`;

    let nav = link("index.html", "Home") + link("about.html", "About") + link("search.html", "Search Pets");
    if (user) {
        if (user.role === "foster" || user.role === "admin") nav += link("post-pet.html", "Post a Pet");
        if (user.role === "admin") nav += link("admin.html", "Admin Panel");
        nav += `<a href="logout.html">Logout (${safe(user.name)})</a>`;
    } else {
        nav += link("login.html", "Login") + link("register.html", "Register");
    }
    document.getElementById("site-header").innerHTML =
        `<div class="logo">🐾 PetHome</div><nav>${nav}</nav>`;

}

function petCard(pet) {
    const img = pet.photo ? `<img src="${pet.photo}" alt="${safe(pet.name)}">` : petEmoji(pet.type);
    return `
    <div class="pet-card">
        <div class="pet-img">${img}</div>
        <div class="pet-info">
            <span class="tag">${safe(pet.type)}</span>
            <h3>${safe(pet.name)}</h3>
            <p><b>Age:</b> ${safe(pet.age)}</p>
            <p><b>Location:</b> ${safe(pet.location)}</p>
            <a href="pet.html?id=${pet.id}" class="btn">View &amp; Adopt</a>
        </div>
    </div>`;
}

function showMsg(id, text, ok) {
    document.getElementById(id).innerHTML = text ? `<p class="msg ${ok ? "msg-success" : "msg-error"}">${text}</p>` : "";
}

// ---------- 5. Har page ka kaam ----------

const pages = {

    // Home: sabse naye 4 pets
    home() {
        const pets = getPets().sort((a, b) => b.id - a.id).slice(0, 4);
        document.getElementById("recentPets").innerHTML = pets.map(petCard).join("");

        // Ginti: kitne pets, cities aur fosters
        const all = getPets();
        document.getElementById("petCount").textContent = all.length;
        document.getElementById("cityCount").textContent = new Set(all.map(p => p.location)).size;
        document.getElementById("fosterCount").textContent = getUsers().filter(u => u.role === "foster").length;
        if (currentUser()) document.getElementById("joinBtn").remove();
    },

    about() {},

    notFound() {},

    // Registration
    register() {
        document.getElementById("registerForm").onsubmit = async (e) => {
            e.preventDefault();
            const f = e.target;
            const role = (f.role.value || "");
            const name = f.name.value.trim(), email = f.email.value.trim().toLowerCase();
            const phone = f.phone.value.trim(), city = f.city.value.trim(), pass = f.password.value;
            let error = "";

            if (!["foster", "seeker", "admin"].includes(role)) error = "Please select Foster, Seeker or Admin.";
            else if (!name || !email || !phone || !city) error = "Please fill all the fields.";
            else if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) error = "Please enter a valid email.";
            else if (!/^[0-9]{10}$/.test(phone)) error = "Phone number must be 10 digits.";
            else if (pass.length < 6) error = "Password must be at least 6 characters.";
            else if (getUsers().some(u => u.email === email)) error = "This email is already registered. Please login.";

            if (error) return showMsg("message", safe(error), false);

            const users = getUsers();
            users.push({ id: nextId(users), name, email, phone, city, role, password: await hashPassword(pass) });
            save("ph_users", users);
            f.reset();
            showMsg("message", 'Registration successful! You can now login. <a href="login.html">Login here</a>', true);
        };
    },

    // Login: role ke hisaab se sahi page pe bhejna
    login() {
        document.getElementById("loginForm").onsubmit = async (e) => {
            e.preventDefault();
            const email = e.target.email.value.trim().toLowerCase();
            const hash = await hashPassword(e.target.password.value);
            const user = getUsers().find(u => u.email === email && u.password === hash);

            if (!user) return showMsg("message", "Wrong email or password.", false);

            localStorage.setItem("ph_login", user.id);
            location.href = user.role === "admin" ? "admin.html" : user.role === "foster" ? "post-pet.html" : "search.html";
        };
    },

    // Search with filters (type, age, location)
    search() {
        const type = param("type"), age = param("age"), loc = param("location");
        const all = getPets();

        // Location dropdown: jitni cities pets mein hain
        const cities = [...new Set(all.map(p => p.location))].sort();
        document.getElementById("petLocation").innerHTML += cities.map(c => `<option value="${safe(c)}">${safe(c)}</option>`).join("");
        document.getElementById("petType").value = type;
        document.getElementById("petAge").value = age;
        document.getElementById("petLocation").value = loc;

        // Filter lagana (SQL ke "WHERE type = ? AND ..." jaisa)
        const pets = all.filter(p =>
            (!type || p.type === type) && (!age || p.age_group === age) && (!loc || p.location === loc)
        ).sort((a, b) => b.id - a.id);

        document.getElementById("resultCount").textContent = pets.length + " pet(s) found";
        document.getElementById("noResult").style.display = pets.length ? "none" : "block";
        document.getElementById("results").innerHTML = pets.map(petCard).join("");
    },

    // Pet details + foster ka contact (sirf login user ko)
    pet() {
        const pet = getPets().find(p => p.id === Number(param("id")));
        const box = document.getElementById("petBox");
        if (!pet) {
            document.title = "Pet Not Found - PetHome";
            box.className = "form-box";
            box.innerHTML = `<h2>Pet not found 😿</h2><p class="small-text"><a href="search.html">Go back to Search</a></p>`;
            return;
        }
        document.title = pet.name + " - PetHome";
        const owner = getUsers().find(u => u.id === pet.user_id) || {};
        const img = pet.photo ? `<img src="${pet.photo}" alt="${safe(pet.name)}">` : petEmoji(pet.type);
        const row = (k, v) => `<tr><th>${k}</th><td>${safe(v)}</td></tr>`;

        const contact = currentUser()
            ? `<table class="detail-table">${row("Name", owner.name)}${row("Phone", owner.phone)}${row("Email", owner.email)}${row("City", owner.city)}</table>`
            : `<p class="msg msg-error">Please <a href="login.html">login</a> to see the foster's contact details.</p>`;

        box.innerHTML = `
            <div class="pet-img">${img}</div>
            <h2>${safe(pet.name)}</h2>
            <table class="detail-table">
                ${row("Type", pet.type)}${row("Breed", pet.breed)}${row("Age", pet.age)}
                ${row("Gender", pet.gender)}${row("Location", pet.location)}${row("About", pet.about)}
                ${pet.created_at ? row("Posted On", formatDate(pet.created_at)) : ""}
            </table>
            <h3 style="margin-top:20px; color:#c4621c;">📞 Contact Foster to Adopt</h3>
            ${contact}
            <p class="small-text"><a href="search.html">&larr; Back to Search</a></p>`;
    },

    // Post a pet (sirf Foster / Admin)
    postPet() {
        const user = currentUser();
        if (!user) { location.href = "login.html"; return; }
        if (user.role !== "foster" && user.role !== "admin") {
            document.querySelector("main").innerHTML = `<p class="msg msg-error" style="margin:40px">Only Foster or Admin can post a pet. <a href="index.html">Go Home</a></p>`;
            return;
        }

        const showMyPets = () => {
            const mine = getPets().filter(p => p.user_id === user.id).sort((a, b) => b.id - a.id);
            document.getElementById("myPets").innerHTML = mine.length === 0
                ? `<p class="no-result">You have not posted any pet yet.</p>`
                : `<table class="data-table"><tr><th>Name</th><th>Type</th><th>Age</th><th>Location</th><th>Action</th></tr>` +
                  mine.map(p => `<tr><td><a href="pet.html?id=${p.id}">${safe(p.name)}</a></td><td>${safe(p.type)}</td>
                      <td>${safe(p.age)}</td><td>${safe(p.location)}</td>
                      <td><button class="btn btn-small btn-danger" data-del="${p.id}">Delete</button></td></tr>`).join("") +
                  `</table>`;
            document.querySelectorAll("[data-del]").forEach(btn => btn.onclick = () => {
                if (!confirm("Delete this pet?")) return;
                // Sirf apna pet delete ho (user_id bhi check)
                save("ph_pets", getPets().filter(p => !(p.id === Number(btn.dataset.del) && p.user_id === user.id)));
                showMsg("message", "Pet post deleted.", true);
                showMyPets();
            });
        };
        showMyPets();

        document.getElementById("petForm").onsubmit = async (e) => {
            e.preventDefault();
            const f = e.target;
            const name = f.petName.value.trim(), age = f.age.value.trim(), loc = f.location.value.trim();
            let error = "";
            if (!name || !age || !loc) error = "Please fill Pet Name, Age and Location.";
            else if (!["Dog", "Cat", "Other"].includes(f.type.value)) error = "Please select pet type.";
            else if (!["baby", "young", "adult"].includes(f.age_group.value)) error = "Please select age group.";

            // Photo (optional): sirf image, 2 MB tak; chhota karke save karte hain
            let photo = "";
            const file = f.photo.files[0];
            if (!error && file) {
                const ext = file.name.split(".").pop().toLowerCase();
                if (!["jpg", "jpeg", "png", "gif", "webp"].includes(ext)) error = "Only JPG, PNG, GIF or WEBP images are allowed.";
                else if (file.size > 2 * 1024 * 1024) error = "Photo must be smaller than 2 MB.";
                else photo = await shrinkPhoto(file);
            }
            if (error) return showMsg("message", safe(error), false);

            const pets = getPets();
            pets.push({ id: nextId(pets), user_id: user.id, name, type: f.type.value, breed: f.breed.value.trim(), age,
                        age_group: f.age_group.value, gender: f.gender.value, location: loc, photo, about: f.about.value.trim(),
                        created_at: new Date().toISOString() });
            try {
                save("ph_pets", pets);
            } catch (err) {
                return showMsg("message", "Storage is full. Please use a smaller photo.", false);
            }
            f.reset();
            showMsg("message", "Pet posted successfully! It is now visible on the Search page.", true);
            showMyPets();
        };
    },

    // Admin panel
    admin() {
        const me = currentUser();
        if (!me) { location.href = "login.html"; return; }
        if (me.role !== "admin") {
            document.querySelector("main").innerHTML = `<p class="msg msg-error" style="margin:40px">Only Admin can open this page. <a href="index.html">Go Home</a></p>`;
            return;
        }
        document.getElementById("welcome").textContent = "Welcome, " + me.name;

        const draw = () => {
            const users = getUsers().sort((a, b) => b.id - a.id), pets = getPets().sort((a, b) => b.id - a.id);
            document.getElementById("totalUsers").textContent = users.length;
            document.getElementById("totalFosters").textContent = users.filter(u => u.role === "foster").length;
            document.getElementById("totalSeekers").textContent = users.filter(u => u.role === "seeker").length;
            document.getElementById("totalPets").textContent = pets.length;

            document.getElementById("usersTable").innerHTML =
                `<tr><th>ID</th><th>Name</th><th>Email</th><th>Phone</th><th>City</th><th>Role</th><th>Action</th></tr>` +
                users.map(u => `<tr><td>${u.id}</td><td>${safe(u.name)}</td><td>${safe(u.email)}</td><td>${safe(u.phone)}</td>
                    <td>${safe(u.city)}</td><td><span class="tag">${safe(u.role)}</span></td>
                    <td>${u.id === me.id ? "(You)" : `<button class="btn btn-small btn-danger" data-user="${u.id}">Delete</button>`}</td></tr>`).join("");

            const ownerName = (id) => (users.find(u => u.id === id) || {}).name;
            document.getElementById("petsTable").innerHTML =
                `<tr><th>ID</th><th>Pet Name</th><th>Type</th><th>Age</th><th>Location</th><th>Posted By</th><th>Action</th></tr>` +
                pets.map(p => `<tr><td>${p.id}</td><td><a href="pet.html?id=${p.id}">${safe(p.name)}</a></td><td>${safe(p.type)}</td>
                    <td>${safe(p.age)}</td><td>${safe(p.location)}</td><td>${safe(ownerName(p.user_id))}</td>
                    <td><button class="btn btn-small btn-danger" data-pet="${p.id}">Delete</button></td></tr>`).join("");

            document.querySelectorAll("[data-user]").forEach(b => b.onclick = () => {
                if (!confirm("Delete this user and all their pets?")) return;
                const id = Number(b.dataset.user);
                save("ph_users", getUsers().filter(u => u.id !== id));
                save("ph_pets", getPets().filter(p => p.user_id !== id));   // CASCADE jaisa
                showMsg("message", "User and their pets deleted.", true);
                draw();
            });
            document.querySelectorAll("[data-pet]").forEach(b => b.onclick = () => {
                if (!confirm("Delete this pet?")) return;
                save("ph_pets", getPets().filter(p => p.id !== Number(b.dataset.pet)));
                showMsg("message", "Pet deleted.", true);
                draw();
            });
        };
        draw();
    }
};

// Photo ko chhota (max 600px) JPEG bana dena, taaki browser storage mein aa jaye
function shrinkPhoto(file) {
    return new Promise((resolve) => {
        const img = new Image();
        img.onload = () => {
            const scale = Math.min(1, 600 / Math.max(img.width, img.height));
            const c = document.createElement("canvas");
            c.width = Math.round(img.width * scale);
            c.height = Math.round(img.height * scale);
            c.getContext("2d").drawImage(img, 0, 0, c.width, c.height);
            resolve(c.toDataURL("image/jpeg", 0.8));
        };
        img.onerror = () => resolve("");
        img.src = URL.createObjectURL(file);
    });
}

// ---------- 6. Shuru karna ----------
(async () => {
    await setupData();
    renderHeader();
    pages[document.body.dataset.page]();
})();
