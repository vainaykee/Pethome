-- =========================================
-- PetHome Database (MySQL)
-- Kaise chalayein: phpMyAdmin kholo -> "Import" tab -> ye file choose karo -> "Go"
-- =========================================

-- 1. Database banana
DROP DATABASE IF EXISTS pethome;
CREATE DATABASE pethome CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE pethome;

-- 2. USERS table: Foster, Seeker aur Admin teeno isi table mein save hote hain
CREATE TABLE users (
    id         INT AUTO_INCREMENT PRIMARY KEY,      -- har user ka unique number
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,        -- ek email se ek hi account
    phone      VARCHAR(15)  NOT NULL,
    city       VARCHAR(50)  NOT NULL,
    password   VARCHAR(255) NOT NULL,               -- password ka hash (asli password nahi)
    role       ENUM('foster', 'seeker', 'admin') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. PETS table: Foster jo pets post karta hai
CREATE TABLE pets (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,                        -- kis foster ne post kiya (users.id)
    name       VARCHAR(50)  NOT NULL,
    type       ENUM('Dog', 'Cat', 'Other') NOT NULL,
    breed      VARCHAR(50),
    age        VARCHAR(30)  NOT NULL,               -- jaise "2 Years" (dikhane ke liye)
    age_group  ENUM('baby', 'young', 'adult') NOT NULL,  -- search filter ke liye
    gender     ENUM('Male', 'Female') NOT NULL,
    location   VARCHAR(50)  NOT NULL,
    photo      VARCHAR(255) DEFAULT '',             -- uploads folder mein photo ka naam
    about      TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- Foreign key: user delete ho to uske pets bhi delete ho jaayein
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Sample users (demo ke liye)
--    Admin  : admin@pethome.com  / admin123
--    Foster : foster@pethome.com / foster123
--    Seeker : seeker@pethome.com / seeker123
INSERT INTO users (name, email, phone, city, password, role) VALUES
('Admin',       'admin@pethome.com',  '9999999999', 'Delhi',   '$2y$10$IcfXMepIVMsAsuCk8XisWuJP6BrUeQ09d0N345jLPRpwE.wltvn4e', 'admin'),
('Riya Sharma', 'foster@pethome.com', '9876543210', 'Delhi',   '$2y$10$bHvvX1v9hv8UakveugKzRORlzeSKJe2WBrZZw9h2VJLSIwqbP9.uq', 'foster'),
('Aman Verma',  'seeker@pethome.com', '9123456780', 'Lucknow', '$2y$10$jNXlhq7Y4/gDoqktTMys2u0Vv8vnPitDfSaSMXN0EUIZ6u.1qnxFK', 'seeker');

-- 5. Sample pets (sab foster Riya ne post kiye hain, user_id = 2)
INSERT INTO pets (user_id, name, type, breed, age, age_group, gender, location, about) VALUES
(2, 'Moti',  'Dog',   'Indie',           '3 Years',  'young', 'Male',   'Pune',    'Indie dog, very loyal.'),
(2, 'Bunny', 'Other', 'Rabbit',          '1 Year',   'young', 'Female', 'Mumbai',  'Small rabbit, eats carrots.'),
(2, 'Snowy', 'Cat',   'Persian',         '8 Months', 'baby',  'Female', 'Lucknow', 'White kitten, very playful.'),
(2, 'Rocky', 'Dog',   'German Shepherd', '4 Years',  'adult', 'Male',   'Jaipur',  'German Shepherd, well trained.'),
(2, 'Luna',  'Cat',   'Indian',          '3 Years',  'young', 'Female', 'Delhi',   'Indoor cat, very loving.'),
(2, 'Sheru', 'Dog',   'Indie',           '6 Months', 'baby',  'Male',   'Lucknow', 'Active puppy, loves to run.'),
(2, 'Kitty', 'Cat',   'Persian',         '1 Year',   'young', 'Female', 'Mumbai',  'Calm and cute Persian cat.'),
(2, 'Bruno', 'Dog',   'Labrador',        '2 Years',  'young', 'Male',   'Delhi',   'Friendly and playful Labrador.');
