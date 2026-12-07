-- OTT Streaming Platform project (MySQL 8)
-- run this file from top to bottom

CREATE DATABASE ott_db;
USE ott_db;

-- 2. TABLE DESIGN

CREATE TABLE USERS (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(15) UNIQUE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE SUBSCRIPTION_PLANS (
  plan_id INT PRIMARY KEY AUTO_INCREMENT,
  plan_name VARCHAR(50) NOT NULL UNIQUE,
  price DECIMAL(8,2) NOT NULL,
  duration_days INT NOT NULL,
  video_quality VARCHAR(20) NOT NULL
);

CREATE TABLE USER_SUBSCRIPTIONS (
  subscription_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  plan_id INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status VARCHAR(20) DEFAULT 'ACTIVE',
  FOREIGN KEY (user_id) REFERENCES USERS(user_id),
  FOREIGN KEY (plan_id) REFERENCES SUBSCRIPTION_PLANS(plan_id)
);

-- rating column added because we need it for sorting
CREATE TABLE CONTENT (
  content_id INT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  description TEXT,
  release_year INT,
  content_type VARCHAR(20) NOT NULL,
  age_rating VARCHAR(10),
  language VARCHAR(50),
  duration_minutes INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  rating DECIMAL(3,1)
);

CREATE TABLE GENRES (
  genre_id INT PRIMARY KEY AUTO_INCREMENT,
  genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE CONTENT_GENRE (
  content_id INT NOT NULL,
  genre_id INT NOT NULL,
  PRIMARY KEY (content_id, genre_id),
  FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE,
  FOREIGN KEY (genre_id) REFERENCES GENRES(genre_id) ON DELETE CASCADE
);

CREATE TABLE WATCH_HISTORY (
  history_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  content_id INT NOT NULL,
  watch_time INT,
  watched_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES USERS(user_id) ON DELETE CASCADE,
  FOREIGN KEY (content_id) REFERENCES CONTENT(content_id) ON DELETE CASCADE
);

CREATE TABLE PAYMENTS (
  payment_id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  subscription_id INT NOT NULL,
  amount DECIMAL(8,2) NOT NULL,
  payment_method VARCHAR(50) NOT NULL,
  payment_status VARCHAR(20) DEFAULT 'SUCCESS',
  payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES USERS(user_id),
  FOREIGN KEY (subscription_id) REFERENCES USER_SUBSCRIPTIONS(subscription_id)
);

-- 3. USER MANAGEMENT

-- 3.1 Add new user (procedure)
DELIMITER //
CREATE PROCEDURE register_user(
  IN p_name VARCHAR(100), IN p_email VARCHAR(150),
  IN p_password VARCHAR(255), IN p_phone VARCHAR(15))
BEGIN
  INSERT INTO USERS (full_name, email, password, phone)
  VALUES (p_name, p_email, p_password, p_phone);
END //
DELIMITER ;

CALL register_user('Amit Sharma', 'amit@example.com', 'hash1', '9000000001');
CALL register_user('Neha Patil', 'neha@example.com', 'hash2', '9000000002');
CALL register_user('Test User', 'test@example.com', 'hash3', '9000000003');

-- 3.2 Update user
UPDATE USERS SET full_name = 'Amit K Sharma', phone = '9000000011' WHERE user_id = 1;

-- 3.3 Delete user
DELETE FROM USERS WHERE user_id = 3;

-- 3.4 Fetch all users
SELECT user_id, full_name, email, phone, status, created_at FROM USERS;

-- 3.5 check if email already exists (1 = yes)
SELECT COUNT(*) AS email_exists FROM USERS WHERE email = 'amit@example.com';

-- 3.6 Count total users
SELECT COUNT(*) AS total_users FROM USERS;

-- 4. CONTENT MANAGEMENT

-- 4.1 Add content (procedure)
DELIMITER //
CREATE PROCEDURE add_content(
  IN p_title VARCHAR(200), IN p_desc TEXT, IN p_year INT, IN p_type VARCHAR(20),
  IN p_age VARCHAR(10), IN p_lang VARCHAR(50), IN p_minutes INT, IN p_rating DECIMAL(3,1))
BEGIN
  INSERT INTO CONTENT (title, description, release_year, content_type,
                       age_rating, language, duration_minutes, rating)
  VALUES (p_title, p_desc, p_year, p_type, p_age, p_lang, p_minutes, p_rating);
END //
DELIMITER ;

CALL add_content('The Journey', 'Drama film', 2022, 'Movie', 'U/A', 'Hindi', 130, 8.5);
CALL add_content('City Files', 'Crime series', 2019, 'Series', 'A', 'English', 45, 7.2);
CALL add_content('Old Tales', 'Classic', 2010, 'Movie', 'U', 'Marathi', 110, 6.0);

-- 4.2 Update content
UPDATE CONTENT SET rating = 8.8 WHERE content_id = 1;

-- 4.3 Delete content
DELETE FROM CONTENT WHERE content_id = 3;

-- 4.4 Sorted by rating
SELECT * FROM CONTENT ORDER BY rating DESC;

-- 4.5 High rated content (View)
CREATE VIEW high_rated_content AS
SELECT content_id, title, content_type, rating FROM CONTENT WHERE rating >= 8;

SELECT * FROM high_rated_content;

-- 4.6 Released after 2020 (Subquery)
SELECT * FROM CONTENT
WHERE content_id IN (SELECT content_id FROM CONTENT WHERE release_year > 2020);

-- 5. SUBSCRIPTION PLANS

-- 5.1 Add plan (procedure)
DELIMITER //
CREATE PROCEDURE add_plan(
  IN p_name VARCHAR(50), IN p_price DECIMAL(8,2), IN p_days INT, IN p_quality VARCHAR(20))
BEGIN
  INSERT INTO SUBSCRIPTION_PLANS (plan_name, price, duration_days, video_quality)
  VALUES (p_name, p_price, p_days, p_quality);
END //
DELIMITER ;

CALL add_plan('Basic', 199, 30, 'HD');
CALL add_plan('Premium', 499, 30, '4K');

-- 5.2 Update plan
UPDATE SUBSCRIPTION_PLANS SET price = 249 WHERE plan_id = 1;

-- 5.3 Count plans
SELECT COUNT(*) AS total_plans FROM SUBSCRIPTION_PLANS;

-- 5.4 plan name is unique (UNIQUE in table)

-- 6. SUBSCRIPTION MANAGEMENT

-- 6.1 Assign subscription (procedure)
DELIMITER //
CREATE PROCEDURE add_subscription(IN p_user INT, IN p_plan INT)
BEGIN
  DECLARE v_days INT;
  SELECT duration_days INTO v_days FROM SUBSCRIPTION_PLANS WHERE plan_id = p_plan;
  INSERT INTO USER_SUBSCRIPTIONS (user_id, plan_id, start_date, end_date)
  VALUES (p_user, p_plan, CURDATE(), DATE_ADD(CURDATE(), INTERVAL v_days DAY));
END //
DELIMITER ;

CALL add_subscription(1, 1);
CALL add_subscription(2, 2);

-- 6.2 Subscription details of a user (JOIN)
SELECT u.full_name, s.* FROM USERS u
JOIN USER_SUBSCRIPTIONS s ON u.user_id = s.user_id
WHERE u.user_id = 1;

-- 6.3 Active subscribers
SELECT DISTINCT u.user_id, u.full_name FROM USERS u
JOIN USER_SUBSCRIPTIONS s ON u.user_id = s.user_id
WHERE s.status = 'ACTIVE' AND s.end_date >= CURDATE();

-- 6.4 Users per plan (GROUP BY)
SELECT plan_id, COUNT(DISTINCT user_id) AS total_users
FROM USER_SUBSCRIPTIONS GROUP BY plan_id;

-- 6.5 plans with more than 10 users (no rows with our sample data)
SELECT plan_id, COUNT(DISTINCT user_id) AS total_users
FROM USER_SUBSCRIPTIONS GROUP BY plan_id
HAVING COUNT(DISTINCT user_id) > 10;

-- 6.6 Is subscription active? (Function)
DELIMITER //
CREATE FUNCTION check_subscription_status(p_sub INT)
RETURNS VARCHAR(20) READS SQL DATA
BEGIN
  DECLARE v_count INT;
  SELECT COUNT(*) INTO v_count FROM USER_SUBSCRIPTIONS
  WHERE subscription_id = p_sub AND status = 'ACTIVE' AND end_date >= CURDATE();
  RETURN IF(v_count > 0, 'ACTIVE', 'INACTIVE');
END //
DELIMITER ;

SELECT check_subscription_status(1);

-- 7. WATCH HISTORY

-- 7.1 Insert watch record (procedure)
DELIMITER //
CREATE PROCEDURE add_watch_history(IN p_user INT, IN p_content INT, IN p_time INT)
BEGIN
  INSERT INTO WATCH_HISTORY (user_id, content_id, watch_time)
  VALUES (p_user, p_content, p_time);
END //
DELIMITER ;

CALL add_watch_history(1, 1, 120);
CALL add_watch_history(2, 1, 90);
CALL add_watch_history(2, 2, 40);

-- 7.2 Watch history of a user
SELECT u.full_name, w.content_id, w.watch_time, w.watched_at
FROM USERS u JOIN WATCH_HISTORY w ON u.user_id = w.user_id
WHERE u.user_id = 2;

-- 7.3 Total views per content
SELECT content_id, COUNT(*) AS total_views FROM WATCH_HISTORY GROUP BY content_id;

-- 7.4 most watched content (shows only 1 row)
SELECT content_id, COUNT(*) AS total_views FROM WATCH_HISTORY
GROUP BY content_id ORDER BY total_views DESC LIMIT 1;

-- 7.5 User and content watched
SELECT w.user_id, c.title, w.watched_at
FROM WATCH_HISTORY w JOIN CONTENT c ON w.content_id = c.content_id;

-- 8. PAYMENTS

-- 8.1 Record payment (procedure)
DELIMITER //
CREATE PROCEDURE record_payment(
  IN p_user INT, IN p_sub INT, IN p_amount DECIMAL(8,2), IN p_method VARCHAR(50))
BEGIN
  INSERT INTO PAYMENTS (user_id, subscription_id, amount, payment_method)
  VALUES (p_user, p_sub, p_amount, p_method);
END //
DELIMITER ;

CALL record_payment(1, 1, 249, 'UPI');
CALL record_payment(2, 2, 499, 'Card');

-- 8.2 Payment history (JOIN)
SELECT s.subscription_id, s.user_id, p.payment_id, p.amount,
       p.payment_method, p.payment_status, p.payment_date
FROM USER_SUBSCRIPTIONS s JOIN PAYMENTS p ON s.subscription_id = p.subscription_id;

-- 8.3 Total revenue (Function)
DELIMITER //
CREATE FUNCTION get_total_revenue()
RETURNS DECIMAL(12,2) READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(12,2);
  SELECT IFNULL(SUM(amount), 0) INTO v_total FROM PAYMENTS
  WHERE payment_status = 'SUCCESS';
  RETURN v_total;
END //
DELIMITER ;

SELECT get_total_revenue();

-- 8.4 Revenue per plan
SELECT s.plan_id, SUM(p.amount) AS revenue
FROM USER_SUBSCRIPTIONS s JOIN PAYMENTS p ON s.subscription_id = p.subscription_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY s.plan_id;

-- 8.5 Payments above average (Subquery)
SELECT DISTINCT user_id, amount FROM PAYMENTS
WHERE amount > (SELECT AVG(amount) FROM PAYMENTS);

-- 9. VIEWS

-- 9.1 high rated content view is already made in 4.5

-- 9.2 User Subscription Details
CREATE VIEW user_subscription_details AS
SELECT u.user_id, u.full_name, u.email, s.subscription_id, p.plan_name,
       s.start_date, s.end_date, s.status
FROM USERS u
JOIN USER_SUBSCRIPTIONS s ON u.user_id = s.user_id
JOIN SUBSCRIPTION_PLANS p ON s.plan_id = p.plan_id;

SELECT * FROM user_subscription_details;

-- 9.3 Revenue Summary View
CREATE VIEW revenue_summary AS
SELECT payment_method, COUNT(*) AS total_payments, SUM(amount) AS total_revenue
FROM PAYMENTS WHERE payment_status = 'SUCCESS'
GROUP BY payment_method;

SELECT * FROM revenue_summary;

-- 10. STORED PROCEDURES
-- 10.1 to 10.4 are already made above:
-- register_user, add_subscription, add_watch_history, record_payment

-- 10.5 Cancel subscription
DELIMITER //
CREATE PROCEDURE cancel_subscription(IN p_sub INT)
BEGIN
  UPDATE USER_SUBSCRIPTIONS SET status = 'CANCELLED'
  WHERE subscription_id = p_sub;
END //
DELIMITER ;

CALL cancel_subscription(2);

-- 11. FUNCTIONS
-- 11.1 and 11.3 are already made above

-- 11.2 Count subscriptions of a user
DELIMITER //
CREATE FUNCTION count_user_subscriptions(p_user INT)
RETURNS INT READS SQL DATA
BEGIN
  DECLARE v_count INT;
  SELECT COUNT(*) INTO v_count FROM USER_SUBSCRIPTIONS WHERE user_id = p_user;
  RETURN v_count;
END //
DELIMITER ;

-- 11.4 Total views of content
DELIMITER //
CREATE FUNCTION get_content_views(p_content INT)
RETURNS INT READS SQL DATA
BEGIN
  DECLARE v_count INT;
  SELECT COUNT(*) INTO v_count FROM WATCH_HISTORY WHERE content_id = p_content;
  RETURN v_count;
END //
DELIMITER ;

SELECT count_user_subscriptions(1), get_content_views(1);

-- 12. DATA INTEGRITY

-- 12.1 every table has a primary key
-- 12.2 foreign keys are used in subscriptions, watch history, payments, content_genre

-- 12.3 duplicate email or plan name is blocked by UNIQUE
-- to test, run these (they give an error):
-- CALL register_user('Copy', 'amit@example.com', 'x', '9000000099');
-- CALL add_plan('Premium', 599, 30, '4K');

-- 12.4 wrong references are blocked by foreign key
-- CALL add_watch_history(999, 1, 10);   -- user 999 does not exist
-- DELETE FROM USERS WHERE user_id = 1;  -- this user has a subscription
