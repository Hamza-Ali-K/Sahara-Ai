-- Sahaara AI - Authentication & Medicine module (MySQL 8.x)
CREATE DATABASE IF NOT EXISTS sahaara_ai CHARACTER SET utf8mb4;
USE sahaara_ai;

CREATE TABLE IF NOT EXISTS users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100)  NOT NULL,
  email         VARCHAR(150)  NOT NULL UNIQUE,
  password_hash VARCHAR(255)  NOT NULL,
  created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS medicines (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT          NOT NULL,
  name       VARCHAR(120) NOT NULL,
  dosage     VARCHAR(60)  NOT NULL,
  type       ENUM('tablet','capsule','syrup','bottle') NOT NULL DEFAULT 'tablet',
  meal       ENUM('anytime','beforeMeal','afterMeal')  NOT NULL DEFAULT 'anytime',
  hour       TINYINT UNSIGNED NOT NULL,
  minute     TINYINT UNSIGNED NOT NULL,
  notes      VARCHAR(255) NOT NULL DEFAULT '',
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_med_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT uq_med UNIQUE (user_id, name, hour, minute)
);

-- One row per day a dose was taken (gives dose history).
CREATE TABLE IF NOT EXISTS dose_logs (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  medicine_id INT       NOT NULL,
  taken_on    DATE      NOT NULL,
  taken_at    DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_med FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
  CONSTRAINT uq_log UNIQUE (medicine_id, taken_on)
);
