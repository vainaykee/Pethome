# 🐾 PetHome - Pet Adoption Website

A simple pet adoption website (BCA 3rd year project).

**Live site:** https://pethome-sage.vercel.app

- **Front-end:** HTML, CSS
- **Back-end:** Java (JSP + JDBC)
- **Database:** MySQL
- **Server:** Apache Tomcat 10 (runs the Java pages) + XAMPP (only for MySQL)

## What you need
- **JDK 11 or newer** (Java)
- **Apache Tomcat 10.1** (download the zip from tomcat.apache.org and unzip it, e.g. `C:\tomcat`)
- **XAMPP** (only for MySQL and phpMyAdmin)

## How to run
1. Open the **XAMPP Control Panel** and click **Start** next to **Apache** and **MySQL**
   (XAMPP's Apache is only needed for phpMyAdmin; the website itself runs on Tomcat).
2. Open `http://localhost/phpmyadmin` → **Import** tab → choose `database.sql` → **Go**.
   This creates the `pethome` database with tables and sample data.
3. Copy the whole `Pethome` folder into `C:\tomcat\webapps\`.
4. Start Tomcat: open `C:\tomcat\bin` and double-click **startup.bat**
   (Linux/Mac: `bin/startup.sh`).
5. Open `http://localhost:8080/Pethome/` in the browser.

> The pages are `.jsp` files, so double-clicking them will NOT work. Always open them through `http://localhost:8080/...`.
> If your MySQL root user has a password, write it in `WEB-INF/src/pethome/DB.java` and compile again (see below).

## Put it live on Vercel (online demo copy)
Vercel cannot run Java, so the `vercel/` folder has a **static copy** of the same website
(same pages and design) where JavaScript does the work and the browser's **localStorage** acts as the database.
The Java (JSP) project above is not changed.

1. Sign in at `vercel.com` with GitHub → **Add New… → Project** → **Import** the `Pethome` repo (branch `main`).
2. Do not change any setting (`vercel.json` already tells Vercel to publish the `vercel/` folder) → **Deploy**.
3. The site is live at `https://pethome-xxxx.vercel.app/` in about a minute. Demo accounts are the same.

Note: in this copy every visitor's data (new users, posted pets) is saved only in their own browser.

## Put it live on the internet (Render.com + Aiven MySQL, free)
Vercel cannot run Java (JSP/Tomcat), so the website is hosted on **Render** (runs the `Dockerfile`)
and the database on **Aiven** (free online MySQL).

1. **Database:** sign up at `aiven.io` → **Create service** → **MySQL** → **Free plan** → Create.
   When it is *Running*, note **Host**, **Port**, **User** (`avnadmin`) and **Password**.
2. **Website:** sign up at `render.com` with GitHub → **New +** → **Blueprint** → choose the `Pethome` repo.
   Render reads `render.yaml` and asks for 3 values:
   - `DB_URL` = `jdbc:mysql://HOST:PORT/defaultdb?sslMode=REQUIRED&characterEncoding=UTF-8`
   - `DB_USER` = `avnadmin`
   - `DB_PASSWORD` = the Aiven password
3. Click **Apply**. After the build (5–10 min) the site is live at `https://pethome-xxxx.onrender.com/`.
   On the first visit the tables and sample data are created automatically (from `database.sql`).

Notes: the free Render plan sleeps after 15 minutes without visitors, so the first page can take ~1 minute.
Uploaded photos are stored on the server's temporary disk and are lost when Render restarts the app.

## Compile the Java classes (only if you change a .java file)
The compiled `.class` files are already in `WEB-INF/classes`, so this step is not needed to run the project.
Double-click **`compile.bat`** (Windows) or run `./compile.sh` (Linux/Mac). It runs:
```
javac --release 11 -encoding UTF-8 -d WEB-INF/classes WEB-INF/src/pethome/*.java
```
Then restart Tomcat.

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
| `WEB-INF/src/pethome/DB.java` | Connects to MySQL with **JDBC** and runs SQL queries (online: settings from `DB_URL`, `DB_USER`, `DB_PASSWORD`) |
| `WEB-INF/src/pethome/Password.java` | Makes a secure **hash** of the password and checks it at login |
| `WEB-INF/src/pethome/Util.java` | Small helpers: `safe()` (HTML escape), `clean()`, `petEmoji()`, `toInt()` |
| `WEB-INF/classes/` | Compiled Java classes (`.class`) that Tomcat runs |
| `WEB-INF/lib/mysql-connector-j-9.1.0.jar` | MySQL JDBC driver (lets Java talk to MySQL) |
| `WEB-INF/web.xml` | Project settings for Tomcat (home page = `index.jsp`, session time) |
| `META-INF/context.xml` | Allows photo upload (`multipart/form-data`) |
| `WEB-INF/includes/header.jspf` / `footer.jspf` | Common top menu and footer, included on every page |
| `WEB-INF/includes/pet-card.jspf` | Design of one pet card (used on Home and Search) |
| `index.jsp` | Home page – shows the 4 newest pets from the database |
| `about.jsp` | About page |
| `register.jsp` | Registration – register as **Foster / Seeker / Admin**, saves into the `users` table |
| `login.jsp` | Login – checks email + password, then opens the right page for the role |
| `logout.jsp` | Logout |
| `search.jsp` | Search with filters: **Pet type, Age, Location** (SQL `WHERE` query) |
| `pet.jsp` | Full details of one pet + foster's contact (only for logged-in users) |
| `post-pet.jsp` | Foster posts a pet (with photo) and can delete their own posts |
| `admin.jsp` | Admin panel – counts, all users, all pets, delete user / pet |
| `style.css` | Design of all pages |
| `vercel/`, `vercel.json` | Static JavaScript copy of the website for Vercel hosting |
| `Dockerfile`, `render.yaml` | Settings to put the website live on Render.com |
| `uploads/` | Pet photos uploaded by fosters are saved here |
| `docs/PetHome_Complete_Details_Hinglish.pdf` | Full Hinglish explanation: development steps, every table and column, every query, JDBC connection, each page |
| `docs/PetHome_Voiceover_Hinglish.mp3` | Hinglish voiceover (about 20 minutes) explaining the whole website |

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
- Passwords are saved as a **hash** (PBKDF2 with a random salt, in `Password.java`), never as plain text.
- **PreparedStatement** (`?` in SQL) protects against SQL injection.
- `Util.safe()` escapes `< > & " '` and protects against HTML/script injection.
- Pages check the user's role before allowing posting or the admin panel.
- Only image files up to 2 MB can be uploaded.

## Future scope
- Adoption request system (a seeker sends a request, the foster accepts it).
- Admin approval for new admin accounts (right now anyone can register as Admin, for the demo).
- Email / OTP verification.
