# Phase 3 — Data Cleaning Map
### Supply Chain Data Analytics · DEPI Round 5 · WideWorldImporters
Input: Phase 2 profiling (10 axes) + `Phase 2 - Data Quality Issue Register.csv` (DQ-01 … DQ-21)
Analytical focus: inventory performance & service level

---

## 1. Four rules this whole phase obeys

1. **The source is never touched.** WideWorldImporters stays read-only. Everything happens in a
   staging copy inside our own database.
2. **Quarantine, do not delete.** A row that fails a rule is moved to a quarantine table with the
   reason written next to it. Nothing disappears silently.
3. **A value is only an error after a documented rule says so.** Business rules R01–R13 were tested
   in Phase 2, so each cleaning step below cites the DQ id and the rule it comes from.
4. **Outliers are investigation flags.** Heavy tails (quantity, price, cycle time) are banded and
   reported, never trimmed, never winsorised.

---

## 2. Layer map — where each kind of fix belongs

```
L0  RAW          WideWorldImporters (read-only source)
      |          plain SELECT, no transformation
L1  STAGING      11 spine tables copied as-is + format hygiene
      |          trim, blank->NULL, data types, column drops
L2  CLEANSED     rules applied, derived columns added
      |          as-of stock, realised lead time, derived undersupply
L3  QUARANTINE   rows excluded from L2 with a reason column
      |          un-invoiced orders, unreceived PO lines, zero-picked lines
L4  MART         Phase 5 analytical layer (fact + dimensions) — not this phase
```

Tables in scope (everything else is out, see DQ-17 / DQ-21):

| Layer | Tables |
|---|---|
| Demand | `Sales.Orders`, `Sales.OrderLines` |
| Fulfilment | `Sales.Invoices`, `Sales.InvoiceLines` |
| Inbound | `Purchasing.PurchaseOrders`, `Purchasing.PurchaseOrderLines` |
| Stock | `Warehouse.StockItems`, `Warehouse.StockItemHoldings`, `Warehouse.StockItemTransactions`, `Warehouse.StockItemStockGroups` |
| Parties | `Sales.Customers`, `Purchasing.Suppliers` |
| Support | `Application.People`, `Application.DeliveryMethods`, `Warehouse.StockGroups`, `Warehouse.PackageTypes`, `Application.TransactionTypes` |

---

## 3. Cleaning stages, in execution order

### Stage 1 — Scope and structure
| | |
|---|---|
| Fixes | Copy the 11 in-scope tables to staging. Exclude every `*_Archive` table and `Warehouse.ColdRoomTemperatures`. |
| Why | DQ-21 (3.65 M archived rows), DQ-17 (4-row and 2-row tables cannot be analysed) |
| Check | Staging table count = 11; no table name ends with `_Archive` |

### Stage 2 — Format hygiene
| | |
|---|---|
| Fixes | `LTRIM(RTRIM(col))` on the five padded name columns (compat 130 has no `TRIM`). Convert empty strings to `NULL` on `Suppliers.DeliveryAddressLine1`, `Customers.DeliveryRun`, `Customers.RunPosition`. |
| Why | DQ-14 (12 padded rows split joins and group keys), DQ-15 (606 rows hide "no value" as a blank) |
| Check | Re-run axis 2 → padded rows = 0, blank strings = 0 |

### Stage 3 — Column pruning and honest NULLs
| | |
|---|---|
| Fixes | Drop the 18 `NO_SIGNAL` columns from the model. Add a `NotApplicable` marker instead of treating `StockItemTransactions.CustomerID` / `SupplierID` NULLs as missing — a receipt has no customer by definition. |
| Why | DQ-16 (100 % empty columns are model noise); axis 2 section 5 (conditional NULLs are structural) |
| Check | Axis 2 register shows no `NO_SIGNAL` column left in staging |

### Stage 4 — Keys and uniqueness
| | |
|---|---|
| Fixes | Join on `OrderID` / `InvoiceID` / `PurchaseOrderID` only. Keep `CustomerPurchaseOrderNumber` as a descriptive attribute, never a key. Keep `Barcode` as optional text. Aggregate `Quantity` and `PickedQuantity` by `OrderID + StockItemID` before any fill-rate comparison. |
| Why | DQ-08 (10.24 % of orders reuse a customer reference), DQ-20 (barcode on 8 of 227 items); axis 3 (the same item can legitimately appear twice on one order) |
| Check | Axis 3 duplicate scan returns the same counts as Phase 2 — cleaning must not change them |

### Stage 5 — Referential integrity guards
| | |
|---|---|
| Fixes | Add an RI regression query covering the 30 identifier columns that have no declared foreign key. Filter every master join to the current version with `ValidTo > '2099-12-31'`. |
| Why | DQ-11 (30 unprotected identifiers), DQ-12 (39,954 open-ended master rows silently multiply fact rows) |
| Check | Orphan count = 0 on every child→parent pair, same as Phase 2 axis 4 |

### Stage 6 — Date window
| | |
|---|---|
| Fixes | Analysis window `2013-01-01 … 2016-04-30` for trend measures; May 2016 kept but flagged as a partial month. Orders and POs promised after `2016-05-31` (90 + 31 rows) are excluded from OTIF outcome maths, not counted as failures. |
| Why | DQ-13 (2.78 % of orders sit in the truncated final month; the outcome of those promises is unobservable) |
| Check | Axis 5 monthly volume matches Phase 2; the excluded promise count is 121 |

### Stage 7 — Business rules (the substantive cleaning)
| # | Fix | Why |
|---|---|---|
| 7a | Build an **as-of stock position** from `StockItemTransactions` (running sum by item, by date). Keep `QuantityOnHand` only as a current-state column, never joined to history. | DQ-01 / R08 — the snapshot disagrees with the ledger on 227 of 227 items |
| 7b | Measure lead time as **realised** `PO OrderDate → LastReceiptDate`; remove `LeadTimeDays` from all KPI logic and keep it as master-data noise. | DQ-02 / R10 — planned lead time contradicts the realised one on 8,358 of 8,358 receipts |
| 7c | Derive undersupply at line level: `Quantity - PickedQuantity` = `UnmetUnits`. Drop `IsUndersupplyBackordered` from the model. | DQ-04 / R09 — the flag is 1 on all 73,595 orders |
| 7d | Classify the 9 PO lines with `ReceivedOuters = 0` as **open supply**; exclude from received totals, show separately. | DQ-06 |
| 7e | Do not use `TotalDryItems` / `TotalChillerItems`; derive dry vs chiller volume from `StockItems.IsChillerStock` joined to the lines. | DQ-09 / R12 — fails on 70,385 of 70,510 invoices |
| 7f | Keep the 512 off-catalogue prices, add a `PriceDriftFlag`, and quantify the revenue effect. | DQ-10 / R11 — 0.22 % of lines, no deal explains them |
| Check | Identities R02, R03, R13 still return 0 violations after all of the above |

### Stage 8 — Quarantine and outlier handling
| # | Fix | Why |
|---|---|---|
| 8a | Move the 3,085 un-invoiced orders to `Quarantine.OpenDemand` with `Reason = 'Never invoiced / never picked'`, and report them as a separate unfulfilled-demand measure. | DQ-03 — 4.19 % of orders would otherwise inflate every denominator |
| 8b | Move the 3,147 zero-picked lines to `Quarantine.UnmetDemand` (360,276 units) with item, customer and date context. **These are the story, not dirt.** | DQ-05 — this is the service failure the dashboard exists to show |
| 8c | Band the order-to-invoice tail (`same day`, `<= 7`, `<= 30`, `<= 90`, `> 90`) and report median cycle time alongside the mean. | DQ-07 — 1,011 invoices up to 1,116 days make the mean meaningless |
| 8d | Leave quantity and price values untouched; segment KPIs by item group instead. | Axis 10 — heavy tails are a product-mix effect |
| Check | `L2 row count + L3 row count = L1 row count` on every table — nothing is lost |

### Stage 9 — Degenerate dimensions
| | |
|---|---|
| Fixes | Remove `DeliveryMethod`, `Country` and `Brand` as slicers. Filter supplier and stock-group scorecards to the 7 active suppliers and the 9 stocked groups. |
| Why | DQ-18 (Delivery Van = 100 %, United States = 100 %, Brand distinct = 1), DQ-19 (6 of 13 suppliers and 1 of 10 groups carry no activity) |
| Check | Axis 7 spread classes unchanged; no dimension with one populated level reaches the report |

---

## 4. What Phase 3 will **not** do

| Temptation | Why it is refused |
|---|---|
| Impute `PickedQuantity` for the 3,147 unpicked lines | It would erase the fill-rate failure the project measures |
| Delete the 3,085 un-invoiced orders | They are open demand, a business fact, not a defect |
| Winsorise or cap quantity / price | Axis 10 shows the tail is product mix, not error |
| "Correct" `LeadTimeDays` to the realised values | Master data is owned by the source; we document and avoid it |
| Fill `Comments`, `DeliveryInstructions`, `Brand`, `Barcode` | 100 % / near-100 % empty — dropping beats inventing |
| Use `TotalDryItems` / `TotalChillerItems` after rescaling | Semantics unknown (R12), a derived measure is safer |

---

## 5. Scripts to be produced

| Script | Layer | Does |
|---|---|---|
| `sql/Data Cleaning/01_Staging_Build.sql` | L1 | copy the 11 tables, apply stages 1–3 |
| `sql/Data Cleaning/02_Rule_Cleaning.sql` | L2 | stages 4–7, add derived columns |
| `sql/Data Cleaning/03_Quarantine.sql` | L3 | stage 8, with a `Reason` column per row |
| `sql/Data Cleaning/04_Cleaning_Tests.sql` | — | the check column above, one plain `SELECT` per test |
| `sql/Data Cleaning/05_Profiling_Regression.sql` | — | re-run the Phase 2 key counts and compare |

All in the same style as Phase 2: one plain `SELECT` per check, no temp tables, no dynamic SQL.

---

## 6. Definition of done for Phase 3

1. Every one of the 21 register issues has a decision: **fixed**, **quarantined**, **derived around**
   or **documented and excluded** — no `Open` rows left.
2. Row conservation holds on every table: L1 = L2 + L3.
3. The five identities that Phase 2 proved exact (R02, R03, R05, R06, R13) still return 0 violations.
4. The regression re-run of the ten profiling scripts changes only what the register said it would.
5. Fill rate, OTIF and coverage are computable from L2/L3 alone, with no reference to
   `QuantityOnHand`, `LeadTimeDays`, `IsUndersupplyBackordered` or `TotalDryItems`.
