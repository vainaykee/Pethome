# 🐾 PetHome - Pet Adoption Website

A simple, beginner-level pet adoption website made with **HTML and CSS**, plus a little **JavaScript** for the search filter (BCA 2nd year project).

## How to open
Open `index.html` in any browser (Chrome, Edge). No internet or server is needed.

## Pages
| File | Page | What it has |
|------|------|-------------|
| `index.html` | Home | Banner, How it works (Foster / Seeker / Admin), recent pets |
| `about.html` | About | About the website, aim, types of users, technology used |
| `register.html` | Registration | Register as **Foster**, **Seeker** or **Admin** + name, email, phone, city, password |
| `login.html` | Login | Login as Foster / Seeker / Admin, email, password |
| `search.html` | Search Pets | Filters: **Pet type** (Dog/Cat/Other), **Age**, **Location** + pet cards |
| `post-pet.html` | Post a Pet | Form for a foster to post a pet (name, type, breed, age, gender, city, photo, about) |
| `style.css` | - | One CSS file used by all pages |
| `script.js` | - | Search filter: shows only the pets that match type, age and location |

## Users
- **Foster** – takes care of a pet and posts it for adoption.
- **Seeker** – searches pets and adopts.
- **Admin** – manages users and posts.

## Age groups used in the filter
- Below 1 Year = `baby`
- 1 - 3 Years = `young`
- Above 3 Years = `adult`

Each pet card in `search.html` has `data-type`, `data-age` and `data-location`, and `script.js` compares them with the selected filters.

## Note
This is a front-end (design) project only. Forms do not save data, because that needs a
backend (PHP/MySQL etc.), which can be added in the future.
