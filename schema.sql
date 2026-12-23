-- Prime Cut Halal Steakhouse: tables (MySQL 8)

-- Drop tables child-first so foreign keys never block a rerun
DROP TABLE IF EXISTS batch_dishes;
DROP TABLE IF EXISTS deliver_batch;
DROP TABLE IF EXISTS time_slots;
DROP TABLE IF EXISTS drivers;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS dish_ingredients;
DROP TABLE IF EXISTS dishes;
DROP TABLE IF EXISTS convert_to_grams;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS halal_certs;
DROP TABLE IF EXISTS certifying_bodies;
DROP TABLE IF EXISTS suppliers;


-- SUPPLIERS AND HALAL CERTIFICATION

CREATE TABLE suppliers (
    supplier_id    INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name  VARCHAR(100) NOT NULL,
    phone          VARCHAR(20),
    address        VARCHAR(200)
);

-- Certifying bodies get their own table so the body's name and
-- country aren't repeated on every cert (body_id -> body_name, country)
CREATE TABLE certifying_bodies (
    body_id    INT AUTO_INCREMENT PRIMARY KEY,
    body_name  VARCHAR(100) NOT NULL UNIQUE,
    country    VARCHAR(60)
);

-- BUSINESS RULE: a supplier can hold more than one cert at a time
-- (one-to-many from suppliers), and one cert covers everything
-- that supplier sells, so certs link to the supplier, not to items.
CREATE TABLE halal_certs (
    cert_id      INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id  INT NOT NULL,
    body_id      INT NOT NULL,
    cert_number  VARCHAR(50) NOT NULL,
    issue_date   DATE NOT NULL,
    expiry_date  DATE NOT NULL,   -- inclusive: cert still counts ON this date

    -- A cert number is unique within its certifying body
    CONSTRAINT uq_body_cert_number UNIQUE (body_id, cert_number),

    -- A cert can't expire before it was issued
    CONSTRAINT chk_cert_dates CHECK (expiry_date >= issue_date),

    CONSTRAINT fk_cert_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers (supplier_id),
    CONSTRAINT fk_cert_body FOREIGN KEY (body_id)
        REFERENCES certifying_bodies (body_id)
);

-- BUSINESS RULE: expired certs block NEW batches.
-- This is NOT enforced with a trigger. Instead, the halal check query
-- (complex query #1) is run before any batch is scheduled, and a batch
-- is only scheduled if every dish comes back OK. Past batches are
-- never re-flagged.


-- -------------------------------------------------------------
-- INGREDIENTS AND UNIT CONVERSION
-- -------------------------------------------------------------

-- Nutrition values are per 100 grams of the ingredient
-- BUSINESS RULE: each ingredient comes from exactly one supplier,
-- so supplier_id lives directly on the ingredient.
CREATE TABLE ingredients (
    ingredient_id    INT AUTO_INCREMENT PRIMARY KEY,
    ingredient_name  VARCHAR(100) NOT NULL UNIQUE,
    supplier_id      INT NOT NULL,
    calories         DECIMAL(7,2) NOT NULL,
    cholesterol_mg   DECIMAL(7,2) NOT NULL,
    sodium_mg        DECIMAL(7,2) NOT NULL,
    protein_g        DECIMAL(6,2) NOT NULL,
    carbs_g          DECIMAL(6,2) NOT NULL,
    contains_dairy   BOOLEAN NOT NULL DEFAULT FALSE,
    contains_gluten  BOOLEAN NOT NULL DEFAULT FALSE,
    contains_eggs    BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT chk_nutrition_nonneg CHECK (
        calories >= 0 AND cholesterol_mg >= 0 AND sodium_mg >= 0
        AND protein_g >= 0 AND carbs_g >= 0
    ),

    CONSTRAINT fk_ingredient_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers (supplier_id)
);

-- Weak entity of ingredients.
-- BUSINESS RULE: grams per unit depends on the ingredient AND the unit,
-- because a cup of rice and a cup of butter weigh different amounts.
-- That's why the key is (ingredient_id, unit) and not just unit.
CREATE TABLE convert_to_grams (
    ingredient_id   INT NOT NULL,
    unit            VARCHAR(10) NOT NULL,
    grams_per_unit  DECIMAL(8,2) NOT NULL,

    PRIMARY KEY (ingredient_id, unit),

    -- Only the units our kitchen uses
    CONSTRAINT chk_unit CHECK (unit IN ('oz', 'lb', 'cup', 'tbsp', 'tsp', 'piece')),
    CONSTRAINT chk_grams_positive CHECK (grams_per_unit > 0),

    -- Weak entity: if the ingredient goes, its conversions go with it
    CONSTRAINT fk_conv_ingredient FOREIGN KEY (ingredient_id)
        REFERENCES ingredients (ingredient_id) ON DELETE CASCADE
);


-- -------------------------------------------------------------
-- DISHES AND RECIPES
-- -------------------------------------------------------------

CREATE TABLE dishes (
    dish_id            INT AUTO_INCREMENT PRIMARY KEY,
    dish_name          VARCHAR(100) NOT NULL UNIQUE,
    cuisine            VARCHAR(50) NOT NULL,
    meal_type          VARCHAR(10) NOT NULL,
    price_per_serving  DECIMAL(7,2) NOT NULL,   -- BUSINESS RULE: priced per serving

    CONSTRAINT chk_meal_type CHECK (meal_type IN ('starter', 'entree', 'dessert')),
    CONSTRAINT chk_price_positive CHECK (price_per_serving > 0)
);

-- BUSINESS RULE: recipes are fixed, no customizing per client,
-- so each (dish, ingredient) pair has exactly one quantity and unit.
CREATE TABLE dish_ingredients (
    dish_id        INT NOT NULL,
    ingredient_id  INT NOT NULL,
    quantity       DECIMAL(8,2) NOT NULL,
    unit           VARCHAR(10) NOT NULL,

    PRIMARY KEY (dish_id, ingredient_id),

    CONSTRAINT chk_quantity_positive CHECK (quantity > 0),

    CONSTRAINT fk_di_dish FOREIGN KEY (dish_id)
        REFERENCES dishes (dish_id) ON DELETE CASCADE,
    CONSTRAINT fk_di_ingredient FOREIGN KEY (ingredient_id)
        REFERENCES ingredients (ingredient_id),

    -- A recipe can only use a unit that has a conversion defined
    -- for that ingredient, so every recipe can be converted to grams
    CONSTRAINT fk_di_conversion FOREIGN KEY (ingredient_id, unit)
        REFERENCES convert_to_grams (ingredient_id, unit)
);


-- -------------------------------------------------------------
-- CLIENTS AND EVENTS
-- -------------------------------------------------------------

-- BUSINESS RULE: one table for both people and companies
CREATE TABLE clients (
    client_id     INT AUTO_INCREMENT PRIMARY KEY,
    client_name   VARCHAR(100) NOT NULL,
    client_type   VARCHAR(10) NOT NULL,
    contact_name  VARCHAR(100) NOT NULL,
    phone         VARCHAR(20),
    email         VARCHAR(100),

    CONSTRAINT chk_client_type CHECK (client_type IN ('person', 'company'))
);

-- event_date is the date the event starts. Events can run more
-- than one day, so batches can go out on a different date.
CREATE TABLE events (
    event_id       INT AUTO_INCREMENT PRIMARY KEY,
    client_id      INT NOT NULL,
    event_type     VARCHAR(10) NOT NULL,
    event_date     DATE NOT NULL,
    venue_address  VARCHAR(200) NOT NULL,
    guest_count    INT NOT NULL,

    CONSTRAINT chk_event_type CHECK (event_type IN ('wedding', 'corporate')),
    CONSTRAINT chk_guest_count CHECK (guest_count > 0),

    CONSTRAINT fk_event_client FOREIGN KEY (client_id)
        REFERENCES clients (client_id)
);


-- -------------------------------------------------------------
-- DELIVERY: DRIVERS, TIME SLOTS, BATCHES
-- -------------------------------------------------------------

CREATE TABLE drivers (
    driver_id    INT AUTO_INCREMENT PRIMARY KEY,
    driver_name  VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)
);

-- BUSINESS RULE: a fixed set of delivery time slots defined by the owner
CREATE TABLE time_slots (
    slot_id     INT AUTO_INCREMENT PRIMARY KEY,
    start_time  TIME NOT NULL,
    end_time    TIME NOT NULL,

    CONSTRAINT uq_slot_times UNIQUE (start_time, end_time),
    CONSTRAINT chk_slot_order CHECK (end_time > start_time)
);

-- One batch = one delivery for one event (cooked and delivered on batch_date).
-- dishName from the spec was moved out to batch_dishes (BCNF decomposition).
-- BUSINESS RULE: one event can have many batches (apps at 5, entrees at 7).
-- BUSINESS RULE: exactly one driver per batch.
CREATE TABLE deliver_batch (
    batch_id    INT AUTO_INCREMENT PRIMARY KEY,
    event_id    INT NOT NULL,
    batch_date  DATE NOT NULL,
    slot_id     INT NOT NULL,
    driver_id   INT NOT NULL,

    -- BUSINESS RULE: a driver can't take two batches in the
    -- same time slot on the same day
    CONSTRAINT uq_driver_date_slot UNIQUE (driver_id, batch_date, slot_id),

    CONSTRAINT fk_batch_event FOREIGN KEY (event_id)
        REFERENCES events (event_id),
    CONSTRAINT fk_batch_slot FOREIGN KEY (slot_id)
        REFERENCES time_slots (slot_id),
    CONSTRAINT fk_batch_driver FOREIGN KEY (driver_id)
        REFERENCES drivers (driver_id)
);

-- M:N relationship between deliver_batch and dishes (the "includes" diamond).
-- BUSINESS RULE: a batch can carry multiple dishes, and each dish
-- has its own order count (not everyone orders the ribeye).
-- No cap against guest_count, since a guest can order an app and an entree.
CREATE TABLE batch_dishes (
    batch_id    INT NOT NULL,
    dish_id     INT NOT NULL,
    num_orders  INT NOT NULL,

    PRIMARY KEY (batch_id, dish_id),

    CONSTRAINT chk_num_orders CHECK (num_orders > 0),

    -- If the batch is deleted, its dish lines go too
    CONSTRAINT fk_bd_batch FOREIGN KEY (batch_id)
        REFERENCES deliver_batch (batch_id) ON DELETE CASCADE,
    CONSTRAINT fk_bd_dish FOREIGN KEY (dish_id)
        REFERENCES dishes (dish_id)
);
