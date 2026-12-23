# Prime Cut Halal Steakhouse database

A MySQL database for a halal catering business: suppliers and their halal certificates, ingredients, recipes, events and deliveries. Its main job is to show that every ingredient in every dish comes from a supplier with a valid certificate.

13 tables, all in BCNF.

![ER diagram of the database](docs/er-diagram.png)

## What it answers

**Can this menu be served on this date?** Before a batch is scheduled, the first query checks every ingredient of every planned dish. The lamb supplier's certificate ran out on November 30, so on December 19 the lamb chops are blocked:

| dish_name           | total_ingredients | uncertified_ingredients | halal_status |
| ------------------- | ----------------: | ----------------------: | ------------ |
| Lamb Chops          |                 7 |                       1 | BLOCKED      |
| Garlic Herb Chicken |                 7 |                       0 | OK           |
| Wagyu Sliders       |                 5 |                       0 | OK           |

**What needs to be ordered, and from whom?** The second query adds up every recipe across a day's deliveries, turns cups, spoons and ounces into grams and pounds, and flags suppliers without a valid certificate. Three of its 13 rows:

| supplier_name         | ingredient_name         | total_grams | total_lbs | cert_status   |
| --------------------- | ----------------------- | ----------: | --------: | ------------- |
| Al-Noor Poultry       | Chicken thigh, boneless |      7938.0 |     17.50 | CERT OK       |
| Green Valley Lamb Co. | Lamb rack               |     10206.0 |     22.50 | NO VALID CERT |
| Hudson Dairy & Bakery | Kataifi dough           |      4536.0 |     10.00 | CERT OK       |

## Rules the database enforces

- A driver can't have two deliveries in the same time slot on the same day.
- A recipe can only use a unit that has a conversion to grams for that ingredient. A cup of butter is 227 g, but a cup of arugula is 20 g.
- A certificate can't expire before it was issued, and its number is unique within its certifying body.

Expired certificates are caught by the halal check query, not by a constraint, so the query has to be run before scheduling.

The reasoning behind the tables is in [docs/design.md](docs/design.md).

## Run it

You need MySQL 8. In the `mysql` client, from this folder:

```sql
CREATE DATABASE prime_cut;
USE prime_cut;
SOURCE schema.sql;
SOURCE data.sql;
SOURCE queries.sql;
```

`schema.sql` drops and recreates the tables, so running it again starts over.

The people, companies, certificates and orders in the sample data are made up. The certifying bodies are used only as example names.
