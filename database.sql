-- ============================================================
-- Silver Spoon — Database Setup Script
-- Run this in MySQL Workbench, phpMyAdmin, or CLI:
--   mysql -u root -p < database.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS silverspoon;
USE silverspoon;

-- ============================================================
-- TABLE: menu_items
-- ============================================================
CREATE TABLE IF NOT EXISTS menu_items (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(150)   NOT NULL,
  category     ENUM('veg-starters','nonveg-starters','main-course','desserts','drinks') NOT NULL,
  price        DECIMAL(10,2)  NOT NULL,
  description  TEXT,
  is_available TINYINT(1)     DEFAULT 1,
  created_at   TIMESTAMP      DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: reservations
-- ============================================================
CREATE TABLE IF NOT EXISTS reservations (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100)  NOT NULL,
  phone      VARCHAR(20)   NOT NULL,
  date       DATE          NOT NULL,
  time       TIME          NOT NULL,
  guests     INT           DEFAULT 2,
  notes      TEXT,
  status     ENUM('pending','confirmed','cancelled') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: orders
-- ============================================================
CREATE TABLE IF NOT EXISTS orders (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  customer_name VARCHAR(100)  NOT NULL,
  total         DECIMAL(10,2) NOT NULL,
  status        ENUM('pending','preparing','ready','completed') DEFAULT 'pending',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: order_items  (child of orders)
-- ============================================================
CREATE TABLE IF NOT EXISTS order_items (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  order_id  INT          NOT NULL,
  item_name VARCHAR(150) NOT NULL,
  price     DECIMAL(10,2) NOT NULL,
  quantity  INT           DEFAULT 1,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: contact_messages
-- ============================================================
CREATE TABLE IF NOT EXISTS contact_messages (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL,
  message    TEXT         NOT NULL,
  is_read    TINYINT(1)   DEFAULT 0,
  created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- SEED DATA — Menu Items
-- ============================================================
INSERT INTO menu_items (name, category, price, description) VALUES
-- Veg Starters
('Paneer Tikka',    'veg-starters', 120.00, 'Tandoor-grilled cottage cheese with mint chutney'),
('Veg Manchurian',  'veg-starters', 100.00, 'Crispy veg balls in tangy Manchurian sauce'),
('Gobi 65',         'veg-starters',  90.00, 'Spicy deep-fried cauliflower, Chennai style'),
('Spring Rolls',    'veg-starters', 110.00, 'Crispy rolls stuffed with mixed vegetables'),
('Chilli Potato',   'veg-starters',  95.00, 'Wok-tossed potato in Indo-Chinese chilli sauce'),
('Cheese Balls',    'veg-starters', 130.00, 'Golden fried mozzarella cheese balls'),
('Veg Cutlet',      'veg-starters', 105.00, 'Pan-fried mixed vegetable cutlets'),
('Mushroom Tikka',  'veg-starters', 125.00, 'Marinated mushroom grilled in tandoor'),
('Sweet Corn Fry',  'veg-starters',  90.00, 'Crispy sweet corn in spiced batter'),
('Paneer Pakoda',   'veg-starters', 115.00, 'Soft paneer dipped in spiced gram flour batter'),
-- Non-Veg Starters
('Chicken 65',       'nonveg-starters', 180.00, 'Iconic spicy fried chicken, Chennai style'),
('Chicken Tikka',    'nonveg-starters', 200.00, 'Smoky marinated chicken from the tandoor'),
('Mutton Pepper Fry','nonveg-starters', 220.00, 'Dry pepper-spiced mutton, South Indian style'),
('Chilli Chicken',   'nonveg-starters', 170.00, 'Boneless chicken in chilli-soy sauce'),
('Chicken Lollipop', 'nonveg-starters', 160.00, 'Frenched chicken drumettes, spiced and fried'),
('Fish Fry',         'nonveg-starters', 210.00, 'Coastal-style marinated fish, crispy fried'),
('Prawn Masala Fry', 'nonveg-starters', 190.00, 'Juicy prawns in South Indian masala'),
('Egg Pepper Fry',   'nonveg-starters', 175.00, 'Boiled eggs tossed with pepper and onions'),
('Chicken Wings',    'nonveg-starters', 205.00, 'Crispy buffalo-style chicken wings'),
('BBQ Chicken',      'nonveg-starters', 195.00, 'Slow-cooked chicken in smoky BBQ glaze'),
-- Main Course
('Veg Biryani',          'main-course', 220.00, 'Fragrant basmati with seasonal vegetables'),
('Chicken Biryani',      'main-course', 260.00, 'Slow-cooked Hyderabadi-style chicken biryani'),
('Mutton Biryani',       'main-course', 300.00, 'Tender mutton biryani, slow dum cooked'),
('Paneer Butter Masala', 'main-course', 210.00, 'Rich tomato-cream gravy with soft paneer'),
('Butter Chicken',       'main-course', 240.00, 'Creamy tomato-based chicken curry'),
('Veg Fried Rice',       'main-course', 180.00, 'Wok-tossed rice with fresh vegetables'),
('Chicken Fried Rice',   'main-course', 200.00, 'Egg fried rice with tender chicken'),
('Veg Noodles',          'main-course', 190.00, 'Hakka noodles with crispy vegetables'),
('Chicken Noodles',      'main-course', 210.00, 'Wok-tossed chicken Hakka noodles'),
('Fish Curry Meal',      'main-course', 250.00, 'Traditional South Indian fish curry with rice and accompaniments'),
-- Desserts
('Gulab Jamun',    'desserts',  90.00, 'Soft milk dumplings in rose-flavored sugar syrup'),
('Ice Cream Sundae','desserts', 120.00, 'Three scoops with chocolate sauce and nuts'),
('Brownie',        'desserts', 100.00, 'Warm chocolate brownie with ice cream'),
('Rasmalai',       'desserts',  95.00, 'Soft cheese patties in sweet saffron milk'),
('Chocolate Cake', 'desserts', 110.00, 'Warm molten-center chocolate cake'),
('Fruit Salad',    'desserts',  85.00, 'Fresh seasonal fruits with honey drizzle'),
('Cheesecake',     'desserts', 130.00, 'Classic New York-style baked cheesecake'),
('Payasam',        'desserts',  90.00, 'Traditional Tamil milk-based sweet pudding'),
('Kulfi',          'desserts', 115.00, 'Creamy Indian ice cream — pista and mango'),
('Waffles',        'desserts', 125.00, 'Belgian waffles with cream and chocolate sauce');
