# 🐾 PetHome - Pet Adoption Website

A simple pet adoption website (BCA 2nd year project).

- **Front-end:** HTML, CSS
- **Back-end:** PHP
- **Database:** MySQL
- **Server:** XAMPP (Apache + MySQL)

## How to run (XAMPP)
1. Install **XAMPP** and open the **XAMPP Control Panel**.
2. Click **Start** next to **Apache** and **MySQL**.
3. Copy the `Pethome` folder into `C:\xampp\htdocs\`.
4. Open `http://localhost/phpmyadmin` → click the **Import** tab → choose `database.sql` → click **Go**.
   This creates the `pethome` database with tables and sample data.
5. Open `http://localhost/Pethome/` in the browser.

> The pages are `.php` files, so double-clicking them will NOT work. Always open them through `http://localhost/...`.

## Demo accounts
| Role | Email | Password |
|------|-------|----------|
| Admin | admin@pethome.com | admin123 |
| Foster | foster@pethome.com | foster123 |
| Seeker | seeker@pethome.com | seeker123 |

## Files
| File | What it does |
|------|--------------|
| `database.sql` | Creates the database, the `users` and `pets` tables, and sample data |
| `db.php` | Connects to MySQL, starts the session, small helper functions |
| `header.php` / `footer.php` | Common top menu and footer, included on every page |
| `pet-card.php` | Design of one pet card (used on Home and Search) |
| `index.php` | Home page – shows the 4 newest pets from the database |
| `about.php` | About page |
| `register.php` | Registration – register as **Foster / Seeker / Admin**, saves into the `users` table |
| `login.php` | Login – checks email + password, then opens the right page for the role |
| `logout.php` | Logout |
| `search.php` | Search with filters: **Pet type, Age, Location** (SQL `WHERE` query) |
| `pet.php` | Full details of one pet + foster's contact (only for logged-in users) |
| `post-pet.php` | Foster posts a pet (with photo) and can delete their own posts |
| `admin.php` | Admin panel – counts, all users, all pets, delete user / pet |
| `style.css` | Design of all pages |
| `uploads/` | Pet photos uploaded by fosters are saved here |

## Database tables
**users** – id, name, email, phone, city, password, role (foster / seeker / admin), created_at

**pets** – id, user_id (which foster posted it), name, type (Dog / Cat / Other), breed, age,
age_group (baby / young / adult), gender, location, photo, about, created_at

`pets.user_id` is a **foreign key** to `users.id`. If a user is deleted, their pets are deleted too (`ON DELETE CASCADE`).

## Who can do what
| Feature | Visitor | Seeker | Foster | Admin |
|---------|:-------:|:------:|:------:|:-----:|
| See and search pets | ✅ | ✅ | ✅ | ✅ |
| See foster's contact | ❌ | ✅ | ✅ | ✅ |
| Post a pet | ❌ | ❌ | ✅ | ✅ |
| Delete own pet posts | ❌ | ❌ | ✅ | ✅ |
| Delete any user or pet | ❌ | ❌ | ❌ | ✅ |

## Age groups used in the filter
- Below 1 Year = `baby`
- 1 - 3 Years = `young`
- Above 3 Years = `adult`

## Security used (simple level)
- Passwords are saved as a **hash** with `password_hash()` and checked with `password_verify()`.
- **Prepared statements** (`?` in SQL) protect against SQL injection.
- `htmlspecialchars()` (the `safe()` function) protects against HTML/script injection.
- Pages check the user's role before allowing posting or the admin panel.
- Only image files up to 2 MB can be uploaded.

## Future scope
- Adoption request system (a seeker sends a request, the foster accepts it).
- Admin approval for new admin accounts (right now anyone can register as Admin, for the demo).
- Email / OTP verification.
