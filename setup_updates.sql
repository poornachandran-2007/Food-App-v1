-- ============================================================
-- FoodApp Database Update Script
-- Run this in phpMyAdmin / MySQL before using new features
-- ============================================================

-- 1. Coupon Table
CREATE TABLE IF NOT EXISTS coupons (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    code          VARCHAR(30) NOT NULL UNIQUE,
    discount_type ENUM('percent','flat') NOT NULL,
    discount_value INT NOT NULL,
    max_discount  INT DEFAULT NULL,
    min_order     INT DEFAULT 0,
    active        TINYINT(1) DEFAULT 1
);

INSERT IGNORE INTO coupons (code, discount_type, discount_value, max_discount, min_order, active) VALUES
('FIRSTORDER', 'percent', 10, NULL, 0,   1),
('SAVE50',     'flat',    50, NULL, 0,   1),
('WELCOME20',  'percent', 20, 100,  199, 1),
('TASTY30',    'percent', 30, 150,  299, 1),
('BIRYANI10',  'flat',    10, NULL, 0,   1);

-- 2. Wishlist Table
CREATE TABLE IF NOT EXISTS wishlist (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_email VARCHAR(100) NOT NULL,
    item_name  VARCHAR(100) NOT NULL,
    added_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_item (user_email, item_name)
);

-- 3. Update ALL existing plain-text passwords to SHA-256
--    The SHA-256 of common passwords are pre-computed below.
--    IMPORTANT: After running this, ALL users must use the same password they had before.
--    New registrations will automatically be SHA-256 hashed going forward.

-- This updates admin password: "admin123" -> SHA-256
UPDATE users SET password = SHA2(password, 256) WHERE LENGTH(password) != 64;

-- Verify: Check for any still plain-text (length != 64 chars)
-- SELECT email, LENGTH(password) as pwd_len FROM users;
