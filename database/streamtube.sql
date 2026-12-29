-- ============================================
-- Streamtube Database - Created 2024
-- ============================================

DROP DATABASE IF EXISTS streamtube;
CREATE DATABASE streamtube CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE streamtube;

-- ============================================
-- Table: membership_packages
-- ============================================
CREATE TABLE membership_packages (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(50) NOT NULL UNIQUE,
    price INT NOT NULL DEFAULT 0,
    duration_days INT NOT NULL DEFAULT 30,
    benefits TEXT NOT NULL,
    badge_color VARCHAR(30) DEFAULT '#e50914',
    comment_banner VARCHAR(100) DEFAULT NULL,
    sort_order INT DEFAULT 1,
    is_active BOOLEAN DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================
-- Table: users
-- ============================================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    avatar VARCHAR(255) DEFAULT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('user', 'admin') DEFAULT 'user',
    membership_package_id INT DEFAULT NULL,
    membership_status ENUM('none', 'active') DEFAULT 'none',
    membership_started_at DATETIME DEFAULT NULL,
    membership_expired_at DATETIME DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (membership_package_id) REFERENCES membership_packages(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================
-- Table: movies
-- ============================================
CREATE TABLE movies (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100) NOT NULL,
    type ENUM('movie', 'series', 'trending') NOT NULL,
    year INT NOT NULL,
    synopsis TEXT,
    poster VARCHAR(500),
    banner VARCHAR(500),
    video_url VARCHAR(500),
    is_hero BOOLEAN DEFAULT 0,
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================
-- Table: hero_slides
-- ============================================
CREATE TABLE hero_slides (
    id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    title VARCHAR(255),
    subtitle TEXT,
    banner VARCHAR(500),
    slide_order INT DEFAULT 1,
    is_active BOOLEAN DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================
-- Table: my_lists
-- ============================================
CREATE TABLE my_lists (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_movie (user_id, movie_id)
) ENGINE=InnoDB;

-- ============================================
-- Table: histories
-- ============================================
CREATE TABLE histories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    watched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    INDEX idx_user_watched (user_id, watched_at)
) ENGINE=InnoDB;

-- ============================================
-- Table: comments
-- ============================================
CREATE TABLE comments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    comment TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    INDEX idx_movie_created (movie_id, created_at)
) ENGINE=InnoDB;

-- ============================================
-- Table: ratings
-- ============================================
CREATE TABLE ratings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_movie_rating (user_id, movie_id)
) ENGINE=InnoDB;

-- ============================================
-- Table: membership_transactions
-- ============================================
CREATE TABLE membership_transactions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    package_id INT NOT NULL,
    amount INT NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_account_name VARCHAR(100) NOT NULL,
    payment_reference VARCHAR(100) NOT NULL,
    payment_note TEXT DEFAULT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    admin_note TEXT DEFAULT NULL,
    verified_by INT DEFAULT NULL,
    verified_at DATETIME DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (package_id) REFERENCES membership_packages(id) ON DELETE CASCADE,
    FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_membership_status (status),
    INDEX idx_membership_user (user_id)
) ENGINE=InnoDB;

-- ============================================
-- INSERT DEFAULT DATA
-- NOTE: Password hash di-generate dari password_hash()
-- ============================================

-- Membership Packages
INSERT INTO membership_packages (name, slug, price, duration_days, benefits, badge_color, comment_banner, sort_order, is_active) VALUES
('Bronze', 'bronze', 15000, 30, 'Nama tampil dengan badge Bronze\nAkses benefit dasar membership\nPrioritas komentar ringan', '#cd7f32', 'Member Bronze', 1, 1),
('Silver', 'silver', 30000, 30, 'Nama warna-warni dengan badge Silver\nBanner khusus saat komentar\nPrioritas komentar lebih terlihat', '#c0c0c0', 'Silver Member Banner', 2, 1),
('Gold', 'gold', 50000, 30, 'Badge Gold di profil dan komentar\nNama lebih menonjol\nBenefit eksklusif member Gold', '#ffd700', 'Gold Member Banner', 3, 1),
('Platinum', 'platinum', 75000, 30, 'Badge Platinum premium\nTulisan menonton sepuasnya\nBenefit paling lengkap di Streamtube', '#8de6ff', 'Platinum Unlimited Banner', 4, 1);

-- Admin Account
INSERT INTO users (name, email, password, role) VALUES
('Administrator', 'admin@streamtube.com', '$2y$12$Z93EMuJl4VAjHpEX95uzc.JYIjwkBfIJa//Z39CNHzTikIv22Z50e', 'admin');

-- Regular Users
INSERT INTO users (name, email, password, role, membership_package_id, membership_status, membership_started_at, membership_expired_at) VALUES
('User Demo', 'user@email.com', '$2y$12$Z93EMuJl4VAjHpEX95uzc.JYIjwkBfIJa//Z39CNHzTikIv22Z50e', 'user', NULL, 'none', NULL, NULL),
('Budi Santoso', 'budi@email.com', '$2y$12$Z93EMuJl4VAjHpEX95uzc.JYIjwkBfIJa//Z39CNHzTikIv22Z50e', 'user', 1, 'active', NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 27 DAY),
('Siti Rahayu', 'siti@email.com', '$2y$12$Z93EMuJl4VAjHpEX95uzc.JYIjwkBfIJa//Z39CNHzTikIv22Z50e', 'user', NULL, 'none', NULL, NULL),
('Ahmad Fauzi', 'ahmad@email.com', '$2y$12$Z93EMuJl4VAjHpEX95uzc.JYIjwkBfIJa//Z39CNHzTikIv22Z50e', 'user', NULL, 'none', NULL, NULL);

-- Movies Data
INSERT INTO movies (title, genre, type, year, synopsis, poster, banner, video_url, is_hero, view_count) VALUES

-- TRENDING / HERO MOVIES
('The Last Kingdom', 'Action, Drama, History', 'trending', 2022, 'Menceritakan kisah Uhtred, seorang Saxon yang dibesarkan oleh orang-orang Denmark setelah orphaned. Ia berjuang untuk memenuhi tujuan hidupnya dan mendapatkan kembali tanah leluhurnya.', 'https://image.tmdb.org/t/p/w500/8eJf0hxgIhE6QSxbtuNCekTddy1.jpg', 'https://image.tmdb.org/t/p/w780/8eJf0hxgIhE6QSxbtuNCekTddy1.jpg', 'https://www.youtube.com/embed', 1, 15234),

('Stranger Things', 'Sci-Fi, Horror, Drama', 'trending', 2024, 'Quando a jovem Will desaparece, sua mãe, o chefe de polícia e seus amigos tentam entender o que aconteceu.', 'https://image.tmdb.org/t/p/w500/uOOtwVbSr4QDjAGIifLDwpb2Pdl.jpg', 'https://image.tmdb.org/t/p/w780/uOOtwVbSr4QDjAGIifLDwpb2Pdl.jpg', 'https://www.youtube.com/embed', 1, 23456),

('Wednesday', 'Comedy, Mystery, Horror', 'trending', 2022, 'Follows Wednesday Addams series of murders at Nevermore Academy.', 'https://image.tmdb.org/t/p/w500/9PFonBhy4cQy7Jz20NpMygczOkv.jpg', 'https://image.tmdb.org/t/p/w780/9PFonBhy4cQy7Jz20NpMygczOkv.jpg', 'https://www.youtube.com/embed', 1, 18976),

-- MOVIES
('Dune', 'Sci-Fi, Adventure', 'movie', 2021, 'A noble family becomes embroiled in a war for control over the galaxy most valuable asset.', 'https://image.tmdb.org/t/p/w500/v1tRXZ4JtD2Iv6fjkPvT4GiwslV.jpg', 'https://image.tmdb.org/t/p/w780/v1tRXZ4JtD2Iv6fjkPvT4GiwslV.jpg', 'https://www.youtube.com/embed', 0, 8765),

('The Batman', 'Action, Crime, Drama', 'movie', 2022, 'When a sadistic serial killer begins murdering key political figures in Gotham, Batman is forced to investigate.', 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg', 'https://image.tmdb.org/t/p/w780/74xTEgt7R36Fpooo50r9T25onhq.jpg', 'https://www.youtube.com/embed', 0, 12340),

('Spider-Man: No Way Home', 'Action, Adventure, Sci-Fi', 'movie', 2021, 'With Spider identity revealed, Peter asks Doctor Strange for help.', 'https://image.tmdb.org/t/p/w500/1g0dhYtq4irTY1GPXvft6k4YLjm.jpg', 'https://image.tmdb.org/t/p/w780/1g0dhYtq4irTY1GPXvft6k4YLjm.jpg', 'https://www.youtube.com/embed', 0, 19234),

('The Dark Knight', 'Action, Crime, Drama', 'movie', 2008, 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham.', 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg', 'https://image.tmdb.org/t/p/w780/qJ2tW6WMUDux911r6m7haRef0WH.jpg', 'https://www.youtube.com/embed', 0, 28765),

('Oppenheimer', 'Biography, Drama, History', 'movie', 2023, 'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.', 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg', 'https://image.tmdb.org/t/p/w780/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg', 'https://www.youtube.com/embed', 0, 14532),

('Inception', 'Action, Adventure, Sci-Fi', 'movie', 2010, 'A thief who steals corporate secrets through dream-sharing technology is given the inverse task.', 'https://image.tmdb.org/t/p/w500/ljsZTbVsrQSqZgWeep2B1QiDKuh.jpg', 'https://image.tmdb.org/t/p/w780/ljsZTbVsrQSqZgWeep2B1QiDKuh.jpg', 'https://www.youtube.com/embed', 0, 21345),

('Interstellar', 'Adventure, Drama, Sci-Fi', 'movie', 2014, 'A team of explorers travel through a wormhole in space in an attempt to ensure humanity survival.', 'https://image.tmdb.org/t/p/w500/yQvGrMoipbRoddT0ZR8tPoR7NfX.jpg', 'https://image.tmdb.org/t/p/w780/yQvGrMoipbRoddT0ZR8tPoR7NfX.jpg', 'https://www.youtube.com/embed', 0, 25678),

('Avengers: Endgame', 'Action, Adventure, Drama', 'movie', 2019, 'After devastating events, the Avengers assemble once more to reverse Thanos actions.', 'https://image.tmdb.org/t/p/w500/jtDv3lCnST0fZRvdYFwR5CVwK2x.jpg', 'https://image.tmdb.org/t/p/w780/jtDv3lCnST0fZRvdYFwR5CVwK2x.jpg', 'https://www.youtube.com/embed', 0, 29876),

('Joker', 'Crime, Drama, Thriller', 'movie', 2019, 'In Gotham City, mentally troubled comedian Arthur Fleck is disregarded and mistreated by society.', 'https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg', 'https://image.tmdb.org/t/p/w780/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg', 'https://www.youtube.com/embed', 0, 17890),

-- SERIES
('Breaking Bad', 'Crime, Drama, Thriller', 'series', 2013, 'A high school chemistry teacher diagnosed with lung cancer turns to manufacturing methamphetamine.', 'https://image.tmdb.org/t/p/w500/anFx9aTOOYqgS3v7x3R84Kz67ly.jpg', 'https://image.tmdb.org/t/p/w780/anFx9aTOOYqgS3v7x3R84Kz67ly.jpg', 'https://www.youtube.com/embed', 0, 32456),

('Game of Thrones', 'Action, Adventure, Drama', 'series', 2019, 'Nine noble families fight for control over the lands of Westeros, while an ancient enemy returns.', 'https://image.tmdb.org/t/p/w500/1XS1oqL89opfnbLl8WnZY1O1uJx.jpg', 'https://image.tmdb.org/t/p/w780/1XS1oqL89opfnbLl8WnZY1O1uJx.jpg', 'https://www.youtube.com/embed', 0, 45678),

('The Witcher', 'Action, Adventure, Fantasy', 'series', 2023, 'Geralt of Rivia, a mutated monster-hunter for hire, struggles to find his place in a world where people often prove more wicked than beasts.', 'https://image.tmdb.org/t/p/w500/AoGsDM02UVt0npBA8OvpDcZbaMi.jpg', 'https://image.tmdb.org/t/p/w780/AoGsDM02UVt0npBA8OvpDcZbaMi.jpg', 'https://www.youtube.com/embed', 0, 23456),

('Money Heist', 'Action, Crime, Drama', 'series', 2021, 'Eight thieves take hostages and lock themselves in the Royal Mint of Spain as a criminal mastermind manipulates the police.', 'https://image.tmdb.org/t/p/w500/reEMJA1uzscCbkpeRJeTT2bjqUp.jpg', 'https://image.tmdb.org/t/p/w780/reEMJA1uzscCbkpeRJeTT2bjqUp.jpg', 'https://www.youtube.com/embed', 0, 28901),

('House of Dragon', 'Action, Adventure, Fantasy', 'series', 2022, 'The internal succession war within House Targaryen at the end of its reign.', 'https://image.tmdb.org/t/p/w500/7V0Ebks0GgpKvQ7QbLAIdX5dos4.jpg', 'https://image.tmdb.org/t/p/w780/7V0Ebks0GgpKvQ7QbLAIdX5dos4.jpg', 'https://www.youtube.com/embed', 0, 19876),

('Squid Game', 'Action, Drama, Mystery', 'series', 2021, 'Hundreds of cash-strapped players accept a strange invitation to compete in children games.', 'https://image.tmdb.org/t/p/w500/1QdXdRYfktUSONkl1oD5gc6Be0s.jpg', 'https://image.tmdb.org/t/p/w780/1QdXdRYfktUSONkl1oD5gc6Be0s.jpg', 'https://www.youtube.com/embed', 0, 35678),

('The Office', 'Comedy', 'series', 2013, 'A mockumentary on a group of typical office workers, where the workday consists of ego clashes.', 'https://image.tmdb.org/t/p/w500/dg9e5fPRRId8PoBE0F6jl5y85Eu.jpg', 'https://image.tmdb.org/t/p/w780/dg9e5fPRRId8PoBE0F6jl5y85Eu.jpg', 'https://www.youtube.com/embed', 0, 12345),

('Friends', 'Comedy, Romance', 'series', 2004, 'Follows the personal and professional lives of six twenty to thirty-something-year-old friends.', 'https://image.tmdb.org/t/p/w500/2koX1xLkpTQM4IZebYvKysFW1Nh.jpg', 'https://image.tmdb.org/t/p/w780/2koX1xLkpTQM4IZebYvKysFW1Nh.jpg', 'https://www.youtube.com/embed', 0, 34567),

-- More TRENDING
('Gladiator', 'Action, Adventure, Drama', 'trending', 2000, 'A former Roman General sets out to exact vengeance against the corrupt emperor who murdered his family.', 'https://image.tmdb.org/t/p/w500/aDb548BOkFfI4nFm0kx8A3Ezh7H.jpg', 'https://image.tmdb.org/t/p/w780/aDb548BOkFfI4nFm0kx8A3Ezh7H.jpg', 'https://www.youtube.com/embed', 0, 15678),

('Avatar: The Way of Water', 'Action, Adventure, Fantasy', 'trending', 2022, 'Jake Sully and Neytiri form a family and do everything to protect each other.', 'https://image.tmdb.org/t/p/w500/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg', 'https://image.tmdb.org/t/p/w780/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg', 'https://www.youtube.com/embed', 0, 28765);

-- Hero Slides
INSERT INTO hero_slides (movie_id, title, subtitle, banner, slide_order, is_active) VALUES
(1, 'The Last Kingdom', 'Pertarungan untuk tahta dan kehormatan. Saksikan kisah epik Uhtred dalam memulihkan tanah Saxon.', 'https://image.tmdb.org/t/p/w780/8eJf0hxgIhE6QSxbtuNCekTddy1.jpg', 1, 1),
(2, 'Stranger Things', 'Kejutan yang mengerikan datang dari dimensi lain. Apakah kamu siap?', 'https://image.tmdb.org/t/p/w780/uOOtwVbSr4QDjAGIifLDwpb2Pdl.jpg', 2, 1),
(3, 'Wednesday', 'Wednesday Addams kembali dengan teka-teki murder mystery yang menegangkan!', 'https://image.tmdb.org/t/p/w780/9PFonBhy4cQy7Jz20NpMygczOkv.jpg', 3, 1);

-- Sample My Lists
INSERT INTO my_lists (user_id, movie_id) VALUES
(2, 1), (2, 4), (2, 6),
(3, 2), (3, 8), (3, 13),
(4, 3), (4, 7), (4, 14);

-- Sample Histories
INSERT INTO histories (user_id, movie_id, watched_at) VALUES
(2, 1, NOW() - INTERVAL 2 DAY),
(2, 4, NOW() - INTERVAL 5 DAY),
(2, 6, NOW() - INTERVAL 1 DAY),
(3, 2, NOW() - INTERVAL 3 DAY),
(3, 13, NOW() - INTERVAL 7 DAY),
(4, 3, NOW() - INTERVAL 4 DAY),
(4, 14, NOW() - INTERVAL 6 DAY);

-- Sample Comments
INSERT INTO comments (user_id, movie_id, comment) VALUES
(2, 1, 'Film ini luar biasa! Ceritanya sangat menarik dan aksi yang luar biasa.'),
(2, 4, 'Visual yang memukau. Christopher Nolan memang master!'),
(3, 2, 'Serie ini bikin ketagihan! Episode selanjutnya kapan?'),
(3, 13, 'Walter White adalah karakter paling kompleks yang pernah saya lihat.'),
(4, 3, 'Wednesday Addams pergi, tapi vibes nya tetap keren!'),
(4, 14, 'Game of Thrones adalah salah satu serie terbaik sepanjang masa.');

-- Sample Ratings
INSERT INTO ratings (user_id, movie_id, rating) VALUES
(2, 1, 5), (2, 4, 5), (2, 6, 4),
(3, 2, 5), (3, 8, 4), (3, 13, 5),
(4, 3, 4), (4, 7, 5), (4, 14, 5);

-- Sample Membership Transactions
INSERT INTO membership_transactions (user_id, package_id, amount, payment_method, payment_account_name, payment_reference, payment_note, status, admin_note, verified_by, verified_at, created_at) VALUES
(3, 1, 15000, 'E-Wallet', 'Budi Santoso', 'TRX-BRONZE-001', 'Pembayaran membership Bronze.', 'approved', 'Pembayaran valid.', 1, NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 3 DAY),
(4, 2, 30000, 'Bank Transfer', 'Siti Rahayu', 'TRX-SILVER-002', 'Mohon dicek admin.', 'pending', NULL, NULL, NULL, NOW() - INTERVAL 1 HOUR);

