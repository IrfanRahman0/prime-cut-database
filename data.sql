-- Prime Cut Halal Steakhouse: sample data
-- -------------------------------------------------------------
-- SUPPLIERS
-- -------------------------------------------------------------
INSERT INTO suppliers (supplier_id, supplier_name, phone, address) VALUES
(1, 'Crescent Halal Meats',     '718-555-0141', '58-12 Grand Ave, Maspeth, NY'),
(2, 'Green Valley Lamb Co.',    '845-555-0177', '310 Route 17K, Montgomery, NY'),
(3, 'Al-Noor Poultry',          '718-555-0123', '1420 Atlantic Ave, Brooklyn, NY'),
(4, 'Hudson Dairy & Bakery',    '201-555-0190', '77 River Rd, Edgewater, NJ'),
(5, 'Empire Produce & Pantry',  '718-555-0168', 'Hunts Point Market, Bronx, NY');


-- -------------------------------------------------------------
-- CERTIFYING BODIES
-- -------------------------------------------------------------
INSERT INTO certifying_bodies (body_id, body_name, country) VALUES
(1, 'Islamic Food and Nutrition Council of America', 'USA'),
(2, 'American Halal Foundation',                     'USA'),
(3, 'Halal Monitoring Committee',                    'United Kingdom');


-- -------------------------------------------------------------
-- HALAL CERTS
-- Supplier 1 has 3 certs: one old expired one, plus two active at
--   the same time (shows a supplier can hold multiple certs).
-- Supplier 2 (lamb) cert EXPIRED on 2026-11-30, so lamb chops
--   gets BLOCKED for any batch after that date.
-- -------------------------------------------------------------
INSERT INTO halal_certs (cert_id, supplier_id, body_id, cert_number, issue_date, expiry_date) VALUES
(1, 1, 1, 'IFANCA-24-08812', '2024-01-01', '2025-12-31'),  -- expired, old
(2, 1, 1, 'IFANCA-26-10457', '2026-01-01', '2027-12-31'),  -- active
(3, 1, 3, 'HMC-26-55021',    '2026-06-01', '2027-05-31'),  -- active (second at same time)
(4, 2, 2, 'AHF-25-30219',    '2025-12-01', '2026-11-30'),  -- EXPIRED lamb supplier
(5, 3, 3, 'HMC-26-55388',    '2026-03-01', '2027-02-28'),
(6, 4, 1, 'IFANCA-26-10982', '2026-02-15', '2027-02-14'),
(7, 5, 2, 'AHF-25-29874',    '2025-07-01', '2027-06-30');


-- -------------------------------------------------------------
-- INGREDIENTS (nutrition per 100 g)
-- Columns: calories, cholesterol_mg, sodium_mg, protein_g, carbs_g,
--          contains_dairy, contains_gluten, contains_eggs
-- -------------------------------------------------------------
INSERT INTO ingredients
(ingredient_id, ingredient_name, supplier_id,
 calories, cholesterol_mg, sodium_mg, protein_g, carbs_g,
 contains_dairy, contains_gluten, contains_eggs) VALUES
-- Crescent Halal Meats
( 1, 'Ground wagyu beef',            1, 254,  71,    66, 17.2,   0.0, FALSE, FALSE, FALSE),
( 2, 'Beef tenderloin',              1, 210,  64,    53, 20.0,   0.0, FALSE, FALSE, FALSE),
( 3, 'Ribeye steak',                 1, 274,  68,    52, 18.0,   0.0, FALSE, FALSE, FALSE),
-- Green Valley Lamb Co.
( 4, 'Lamb rack',                    2, 340,  72,    65, 15.6,   0.0, FALSE, FALSE, FALSE),
-- Al-Noor Poultry
( 5, 'Chicken thigh, boneless',      3, 121,  98,    95, 19.7,   0.0, FALSE, FALSE, FALSE),
-- Hudson Dairy & Bakery
( 6, 'Brioche slider bun',           4, 330,  60,   430,  9.0,  50.0, TRUE,  TRUE,  TRUE),
( 7, 'Unsalted butter',              4, 717, 215,    11,  0.9,   0.1, TRUE,  FALSE, FALSE),
( 8, 'Mozzarella cheese',            4, 299,  79,   627, 22.2,   2.2, TRUE,  FALSE, FALSE),
( 9, 'Kataifi dough',                4, 299,   0,   483,  7.1,  52.6, FALSE, TRUE,  FALSE),
(10, 'Parmesan cheese, grated',      4, 392,  68,  1529, 35.8,   3.2, TRUE,  FALSE, FALSE),
(11, 'Cheddar cheese',               4, 403, 105,   621, 24.9,   1.3, TRUE,  FALSE, FALSE),
-- Empire Produce & Pantry
(12, 'Granulated sugar',             5, 387,   0,     1,  0.0, 100.0, FALSE, FALSE, FALSE),
(13, 'Pistachios, shelled',          5, 560,   0,     1, 20.2,  27.2, FALSE, FALSE, FALSE),
(14, 'Extra virgin olive oil',       5, 884,   0,     2,  0.0,   0.0, FALSE, FALSE, FALSE),
(15, 'Garlic',                       5, 149,   0,    17,  6.4,  33.1, FALSE, FALSE, FALSE),
(16, 'Fresh rosemary',               5, 131,   0,    26,  3.3,  20.7, FALSE, FALSE, FALSE),
(17, 'Arugula',                      5,  25,   0,    27,  2.6,   3.7, FALSE, FALSE, FALSE),
(18, 'Lemon juice',                  5,  22,   0,     1,  0.4,   6.9, FALSE, FALSE, FALSE),
(19, 'Kosher salt',                  5,   0,   0, 38758,  0.0,   0.0, FALSE, FALSE, FALSE),
(20, 'Black pepper, ground',         5, 251,   0,    20, 10.4,  64.0, FALSE, FALSE, FALSE);


-- -------------------------------------------------------------
-- CONVERT_TO_GRAMS
-- Notice "cup" is different for every ingredient:
--   butter 227 g, sugar 200 g, parmesan 100 g, arugula 20 g.
-- That's why grams depends on (ingredient, unit), not unit alone.
-- -------------------------------------------------------------
INSERT INTO convert_to_grams (ingredient_id, unit, grams_per_unit) VALUES
( 1, 'oz',     28.35),
( 1, 'lb',    453.59),
( 2, 'oz',     28.35),
( 3, 'oz',     28.35),
( 3, 'lb',    453.59),
( 4, 'oz',     28.35),
( 4, 'lb',    453.59),
( 5, 'oz',     28.35),
( 5, 'lb',    453.59),
( 6, 'piece',  30.00),
( 7, 'tbsp',   14.20),
( 7, 'cup',   227.00),
( 8, 'oz',     28.35),
( 8, 'cup',   112.00),
( 9, 'oz',     28.35),
(10, 'tbsp',    5.00),
(10, 'cup',   100.00),
(11, 'oz',     28.35),
(11, 'piece',  21.00),
(12, 'tbsp',   12.50),
(12, 'cup',   200.00),
(13, 'tbsp',    8.00),
(13, 'cup',   123.00),
(14, 'tbsp',   13.50),
(14, 'cup',   216.00),
(15, 'piece',   3.00),
(15, 'tsp',     2.80),
(16, 'tsp',     0.60),
(16, 'tbsp',    1.70),
(17, 'cup',    20.00),
(18, 'tsp',     5.10),
(18, 'tbsp',   15.25),
(19, 'tsp',     4.80),
(19, 'tbsp',   14.40),
(20, 'tsp',     2.30);


-- -------------------------------------------------------------
-- DISHES
-- Lamb chops is dish 3 so the halal check on (1, 3, 5) shows
-- one BLOCKED dish between two OK ones.
-- -------------------------------------------------------------
INSERT INTO dishes (dish_id, dish_name, cuisine, meal_type, price_per_serving) VALUES
(1, 'Wagyu Sliders',        'American',       'starter', 16.00),
(2, 'Beef Carpaccio',       'Italian',        'starter', 18.00),
(3, 'Lamb Chops',           'Middle Eastern', 'entree',  42.00),
(4, 'Ribeye Steak',         'American',       'entree',  48.00),
(5, 'Garlic Herb Chicken',  'Mediterranean',  'entree',  28.00),
(6, 'Kunafa',               'Middle Eastern', 'dessert', 12.00);


-- -------------------------------------------------------------
-- DISH_INGREDIENTS (amounts per one serving)
-- -------------------------------------------------------------
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity, unit) VALUES
-- Wagyu Sliders (2 sliders per serving)
(1,  1, 4.00,  'oz'),
(1,  6, 2.00,  'piece'),
(1, 11, 2.00,  'piece'),
(1, 19, 0.25,  'tsp'),
(1, 20, 0.125, 'tsp'),
-- Beef Carpaccio
(2,  2, 3.00,  'oz'),
(2, 17, 0.50,  'cup'),
(2, 10, 2.00,  'tbsp'),
(2, 14, 1.00,  'tbsp'),
(2, 18, 1.00,  'tsp'),
(2, 19, 0.25,  'tsp'),
(2, 20, 0.125, 'tsp'),
-- Lamb Chops
(3,  4, 8.00,  'oz'),
(3, 14, 1.00,  'tbsp'),
(3, 15, 2.00,  'piece'),
(3, 16, 1.00,  'tsp'),
(3, 18, 1.00,  'tbsp'),
(3, 19, 0.50,  'tsp'),
(3, 20, 0.25,  'tsp'),
-- Ribeye Steak (12 oz cut)
(4,  3, 0.75,  'lb'),
(4,  7, 1.00,  'tbsp'),
(4, 15, 2.00,  'piece'),
(4, 16, 1.00,  'tsp'),
(4, 19, 0.50,  'tsp'),
(4, 20, 0.25,  'tsp'),
-- Garlic Herb Chicken
(5,  5, 8.00,  'oz'),
(5, 14, 1.00,  'tbsp'),
(5, 15, 3.00,  'piece'),
(5, 16, 1.00,  'tsp'),
(5, 18, 1.00,  'tbsp'),
(5, 19, 0.50,  'tsp'),
(5, 20, 0.25,  'tsp'),
-- Kunafa
(6,  9, 2.00,  'oz'),
(6,  7, 2.00,  'tbsp'),
(6,  8, 1.50,  'oz'),
(6, 12, 0.25,  'cup'),
(6, 13, 1.00,  'tbsp');


-- -------------------------------------------------------------
-- CLIENTS
-- -------------------------------------------------------------
INSERT INTO clients (client_id, client_name, client_type, contact_name, phone, email) VALUES
(1, 'Ahmed & Sara Khan',          'person',  'Sara Khan',  '347-555-0112', 'sara.khan@example.com'),
(2, 'Meridian Capital Partners',  'company', 'Dana Ortiz', '212-555-0186', 'dortiz@example.com');


-- -------------------------------------------------------------
-- EVENTS
-- Wedding starts Friday 10/16 and runs into Saturday 10/17.
-- -------------------------------------------------------------
INSERT INTO events (event_id, client_id, event_type, event_date, venue_address, guest_count) VALUES
(1, 1, 'wedding',   '2026-10-16', 'Crystal Pavilion Banquet Hall, 41-20 Main St, Flushing, NY', 220),
(2, 2, 'corporate', '2026-11-10', '1250 Broadway, Floor 18, New York, NY',                       60);


-- -------------------------------------------------------------
-- DRIVERS AND TIME SLOTS
-- -------------------------------------------------------------
INSERT INTO drivers (driver_id, driver_name, phone) VALUES
(1, 'Omar Haddad',   '718-555-0131'),
(2, 'Luis Ramirez',  '718-555-0154'),
(3, 'Kevin Chen',    '718-555-0179');

INSERT INTO time_slots (slot_id, start_time, end_time) VALUES
(1, '11:00:00', '13:00:00'),
(2, '13:00:00', '15:00:00'),
(3, '17:00:00', '19:00:00'),
(4, '19:00:00', '21:00:00');


-- -------------------------------------------------------------
-- DELIVER_BATCH
-- Wedding: apps at 5pm and entrees/dessert at 7pm, on BOTH days.
-- Omar has slot 3 on Friday and Saturday, which is allowed since
-- the no-double-booking rule is per day.
-- All lamb was served before the lamb cert expired on 11/30.
-- -------------------------------------------------------------
INSERT INTO deliver_batch (batch_id, event_id, batch_date, slot_id, driver_id) VALUES
(1, 1, '2026-10-16', 3, 1),   -- wedding day 1, starters
(2, 1, '2026-10-16', 4, 2),   -- wedding day 1, entrees + dessert
(3, 1, '2026-10-17', 3, 1),   -- wedding day 2, starters
(4, 1, '2026-10-17', 4, 3),   -- wedding day 2, entrees + dessert
(5, 2, '2026-11-10', 1, 2);   -- corporate lunch, everything at once


-- -------------------------------------------------------------
-- BATCH_DISHES
-- Order counts differ per dish, and totals can exceed guest_count
-- since guests can order a starter AND an entree.
-- -------------------------------------------------------------
INSERT INTO batch_dishes (batch_id, dish_id, num_orders) VALUES
-- Batch 1: wedding Fri starters
(1, 1, 120),
(1, 2,  80),
-- Batch 2: wedding Fri entrees + dessert
(2, 4,  90),
(2, 3,  70),
(2, 5,  60),
(2, 6, 200),
-- Batch 3: wedding Sat starters
(3, 1, 150),
(3, 2,  70),
-- Batch 4: wedding Sat entrees + dessert
(4, 4, 100),
(4, 3,  80),
(4, 5,  40),
(4, 6, 210),
-- Batch 5: corporate lunch
(5, 1,  40),
(5, 4,  25),
(5, 5,  35),
(5, 6,  55);
-- -------------------------------------------------------------
-- DEMO: batch that breaks the halal rule ON PURPOSE
-- The lamb supplier's cert expired 2026-11-30, but MySQL still
-- accepts this batch, because the rule is enforced by the halal
-- check query, not by a constraint. The purchase order query
-- for 2026-12-19 flags Green Valley Lamb Co. as NO VALID CERT.
-- -------------------------------------------------------------
INSERT INTO events (event_id, client_id, event_type, event_date, venue_address, guest_count) VALUES
(3, 2, 'corporate', '2026-12-19', '1250 Broadway, Floor 18, New York, NY', 80);

INSERT INTO deliver_batch (batch_id, event_id, batch_date, slot_id, driver_id) VALUES
(6, 3, '2026-12-19', 3, 3);   -- Kevin, 5-7pm

INSERT INTO batch_dishes (batch_id, dish_id, num_orders) VALUES
(6, 3, 45),   -- Lamb Chops (blocked supplier)
(6, 5, 35),   -- Garlic Herb Chicken
(6, 6, 80);   -- Kunafa
