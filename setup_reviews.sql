-- ============================================================
--  FoodApp — Reviews Table Setup
--  Run this in phpMyAdmin > foodapp database > SQL tab
-- ============================================================

USE foodapp;

CREATE TABLE IF NOT EXISTS reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    item_name   VARCHAR(100)  NOT NULL,
    user_email  VARCHAR(200)  NOT NULL,
    rating      TINYINT       NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     VARCHAR(500)  DEFAULT '',
    created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- One review per user per food item (upsert support)
    UNIQUE KEY uq_user_item (user_email, item_name),

    INDEX idx_item (item_name),
    INDEX idx_created (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
