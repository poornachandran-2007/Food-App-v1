-- ============================================================
--  FoodApp — Orders Table Enhancement
--  Run this in phpMyAdmin > foodapp database > SQL tab
--  This adds delivery address, phone, payment mode columns to the existing orders table.
-- ============================================================

USE foodapp;

-- Add new columns if they don't already exist
ALTER TABLE orders
    ADD COLUMN IF NOT EXISTS full_name        VARCHAR(150) DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS phone            VARCHAR(15)  DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS delivery_address VARCHAR(400) DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS payment_mode     VARCHAR(20)  DEFAULT 'COD',
    ADD COLUMN IF NOT EXISTS items_summary    VARCHAR(500) DEFAULT NULL;
