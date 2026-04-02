📌 Project Description – Pharmacy Multi-Branch Inventory & Sales System
1️⃣ Project Overview

This project is a multi-branch pharmacy inventory and sales management system built using Flutter as a frontend and Supabase (PostgreSQL) as a backend.

Each pharmacy branch operates as an independent warehouse, with the ability to:

Sell products

Receive products

Return products

Transfer products between pharmacies

Perform stocktaking (manual counting with adjustment invoices)

The system is intentionally simple, fast to build, and practical, avoiding unnecessary enterprise complexity.

2️⃣ Core Principles

Each pharmacy has its own stock

All stock changes happen ONLY through invoices

Stocktaking does NOT change stock directly

Adjustments are applied using adjustment invoices

FEFO (First Expiry, First Out) is mandatory for selling products

One unified invoice system with different types

Clean UI focused on speed and usability

3️⃣ Database (Supabase – PostgreSQL)
pharmacy

Stores pharmacy branches.

id (uuid, PK)
name
address
phone
logo
created_at

products

Global product catalog shared across pharmacies.

id (uuid, PK)
product_name
company
sell_price
reorder_level
notes
created_at

product_batches

Tracks stock batches per pharmacy (expiry-based).

id (uuid, PK)
product_id (FK → products)
pharmacy_id (FK → pharmacy)
expiry_date
cost_price
quantity
created_at
isPaused

invoices

Unified invoice table for all stock movements.

id (uuid, PK)
pharmacy_id
type (in, out, transfer, return, adjustment)
from_pharmacy_id (nullable)
to_pharmacy_id (nullable)
total_amount
total_cost
profit
notes
created_at

invoice_items

Items inside each invoice.

id (uuid, PK)
invoice_id (FK → invoices)
product_id
batch_id
quantity
unit_price
line_total

stocktaking

Manual stock counting records.

id (uuid, PK)
pharmacy_id
product_id
system_quantity
actual_quantity
difference
notes
adjusted (boolean)
adjustment_invoice_id (nullable)
created_at

4️⃣ Business Logic Rules
Selling (Out Invoice)

Products are sold using FEFO

Oldest expiry batch is consumed first

Profit = sell_price – cost_price (per batch)

Purchase / Incoming (In Invoice)

Creates new batches

Increases stock

Cost price and expiry date are mandatory

Return

Treated exactly like an incoming invoice

Transfer

Stock decreases from source pharmacy

Stock increases at destination pharmacy

Uses two logical movements but one invoice record

Adjustment

Created only after stocktaking

Used to correct stock differences

Never manual quantity editing

5️⃣ UI / UX Structure
App Layout

Global side drawer menu available on all screens

Fixed AppBar title per screen

Floating Action Button for main actions

Home – Pharmacies

Grid view (2 cards per row)

Each card shows pharmacy name

Click → Pharmacy Details

Pharmacy Details

Buttons:

Products

Invoices

Stocktaking

Reports

Products Screen

Live search by product name

Filters:

Expiring Soon

Low Stock

Product card shows:

Name, company

Cost, sell price, profit

Total stock

Add / Edit product screens

Optional checkbox: “Add product to all pharmacies”

Invoices

Separated by type but unified logic:

Sales (Out)

Purchase (In)

Transfer

Return

Adjustment

Features:

Filters by:

Date range

Total amount

Invoice details screen

Fixed bottom summary:

Item count

Total cost

Total sell price

Total profit

Stocktaking

Manual quantity entry per product

Shows:

System quantity

Actual quantity

Difference

No stock change

Button to create adjustment invoice

Reports / Dashboard

Total stock value (cost & sell)

Expected profit

Total sales (with date filter)

Total profit (with date filter)

Products expiring soon

Low stock products

6️⃣ Flutter Architecture

State Management: Riverpod

Architecture: Feature-based (not heavy Clean Architecture)

UI is dumb

Business logic inside providers & services

Supabase used directly (no backend server)

7️⃣ Goals

Finish MVP as fast as possible

Stable stock calculations

Easy to extend later

Minimal complexity, maximum clarity

8️⃣ Constraints

No direct stock editing

No over-engineering

Focus on real pharmacy workflow

Performance friendly

🔥 Usage Tip

Use this description as:

AI system prompt

Project context in Cursor / IDE

Documentation base

Reference before writing any feature


