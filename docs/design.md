# Design

## Business rules

I created Prime Cut's database to ensure that all items supplied are halal and that there is evidence to support this.

- **Certificates.** All suppliers must hold a halal certificate. If it expires, no products from that supplier can be used until it is re-issued. A halal check is run before batches are scheduled.
- **More than one certificate.** A supplier can hold several, from different certifying bodies. Each one covers everything that supplier sells.
- **One supplier per ingredient.** This simplifies ordering, and makes it easy to see which certificates apply to which ingredients.
- **Fixed recipes.** Customers choose from a menu but can't alter recipes, so each recipe has set quantities and one price per serving.
- **Conversions to grams.** A cup of butter weighs far more than a cup of arugula, so conversions belong to an ingredient and a unit together. A composite foreign key stops recipes from using a unit without a conversion.
- **Events.** An event can have several batches over more than one day. A wedding might have appetizers delivered at 5pm and the main course at 7pm.
- **Batches.** A batch can hold several dishes, each with its own number of orders, because not every guest orders every dish.
- **Drivers.** Each batch has one driver, who can't take two batches in the same time slot on the same day.
- **Time slots.** Deliveries use a fixed list of slots, so the kitchen and drivers can plan around them.

## Notes on the diagram

- **Weak entity.** `convert_to_grams` is the only one. A conversion such as 1 cup = 227 g means nothing without its ingredient, so its key is the ingredient's ID plus the unit.
- **Relationships instead of entities.** I first thought `batch_dishes` was a weak entity. It has no partial key, only `batch_id` and `dish_id`, so it is a many-to-many relationship: the "includes" diamond, with `num_orders`. `dish_ingredients` is the "contains" diamond in the same way.
- **Certifying bodies.** `body_id` determines both the name and the country. A separate table avoids repeating them on every certificate.

## Functional dependencies

| Table | Dependencies |
| --- | --- |
| suppliers | supplier_id → supplier_name, phone, address |
| certifying_bodies | body_id → body_name, country<br>body_name → body_id, country |
| halal_certs | cert_id → supplier_id, body_id, cert_number, issue_date, expiry_date<br>(body_id, cert_number) → cert_id, supplier_id, issue_date, expiry_date |
| ingredients | ingredient_id → every other column<br>ingredient_name → every other column |
| convert_to_grams | (ingredient_id, unit) → grams_per_unit |
| dishes | dish_id → dish_name, cuisine, meal_type, price_per_serving<br>dish_name → dish_id, cuisine, meal_type, price_per_serving |
| dish_ingredients | (dish_id, ingredient_id) → quantity, unit |
| clients | client_id → client_name, client_type, contact_name, phone, email |
| events | event_id → client_id, event_type, event_date, venue_address, guest_count |
| drivers | driver_id → driver_name, phone |
| time_slots | slot_id → start_time, end_time<br>(start_time, end_time) → slot_id |
| deliver_batch | batch_id → event_id, batch_date, slot_id, driver_id<br>(driver_id, batch_date, slot_id) → batch_id, event_id |
| batch_dishes | (batch_id, dish_id) → num_orders |

These do **not** hold:

- unit ↛ grams_per_unit: a cup of butter is 227 g, but a cup of arugula is 20 g.
- supplier_id ↛ cert_id: a supplier can hold more than one certificate at a time.
- event_id ↛ batch_date: events can run more than one day.
- client_name ↛ client_id: two clients could have the same name.

## Reaching BCNF

In every dependency above, the left side is a key of its table, so every table is in BCNF.

The first version of `deliver_batch` was not. It was (batchID, batchDate, dishName, numOrdersForDish, driverName, timeSlot). With several dishes in a batch, the key would be (batchID, dishName), but batchID alone still determines the date, driver and time slot without being a superkey. Those values would be repeated for every dish, and if they ever disagreed, a batch could end up with more than one driver.

I split it into `deliver_batch` and `batch_dishes`. The split is lossless because the column they share, `batch_id`, is the key of `deliver_batch`. The driver's name and the time slot became references to their own tables. Otherwise the same problem would have moved into the new table, since a driver's name would determine their phone number, and a slot would determine its start and end times.
