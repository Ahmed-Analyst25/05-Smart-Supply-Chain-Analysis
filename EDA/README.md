# EDA — Exploratory Data Analysis

Analytical focus of the project: **stock performance and service level**.
Everything in this folder reads the cleaned warehouse (`SupplyChainWarehouse.dbo.bronze`)
through one shared module, so no notebook can depend on another notebook having run.

## Layout

```
EDA/
  eda_common.py     the only data layer: loads bronze, adds derived columns, styles the charts
  notebooks/        01 … 07, the analysis itself
  figures/          every PNG a notebook saved
  tables/           every CSV a notebook saved (the aggregates behind the figures)
```

## Running it

1. SQL Server instance `SQLEXPRESS` reachable with Windows authentication.
2. Open any notebook and run its cells top to bottom (Anaconda Python; pandas, matplotlib, seaborn).
3. Each notebook starts with the same setup cell, which walks up to the project root, imports
   `eda_common` and calls `eda.load()`. That single call rebuilds every frame and reprints the
   Phase 3 closure identities — the self-check that the data has not moved.

A full load takes roughly 25 seconds; a notebook takes about the same again.

Notebooks ship with **no stored outputs**. Run them to see the numbers; the printed evidence is
what the findings cells quote.

## Notebook map

| # | Notebook | Question | Key outputs |
|---|----------|----------|-------------|
| 01 | `01_demand_and_seasonality` | When does demand arrive and how much of it is still open? | `01_monthly_demand`, `01_weekday_profile`, `01_backorder_by_month` |
| 02 | `02_service_level` | Does the customer get what they ordered, when promised? | `02_fill_rate_by_month`, `02_late_days`, `02_unmet_by_item`, `02_service_by_category` |
| 03 | `03_stock_position` | What is on the shelf, at what value, and against which limits? | `03_abc_value`, `03_units_vs_value`, `03_threshold_gap`, `03_value_by_group` |
| 04 | `04_movement_and_coverage` | Does the movement ledger explain the position? | `04_movement_by_month`, `04_cover_days`, `04_movement_concentration` |
| 05 | `05_replenishment_and_suppliers` | Can the business re-supply itself, and from whom? | `05_bought_vs_sold`, `05_inbound_vs_promise`, `05_supplier_concentration`, `05_shortfall_and_open_po` |
| 06 | `06_customers_and_concentration` | Who pays the bills and does the segment change anything? | `06_revenue_pareto`, `06_segment_share`, `06_order_value`, `06_loss_by_item` |
| 07 | `07_relationships_and_findings` | Are the joins safe, and what does the combined picture say? | `07_service_vs_size`, `07_picker_workload`, `07_headline_metrics.csv`, `07_cannot_measure.csv` |

## Rules this folder follows

- **Read-only.** Bronze is never written back to; derived columns are added in memory.
- **Explicit selection.** Every cell selects the bronze columns it needs by name, so a cell cannot
  silently inherit a change from another notebook.
- **Exclusion over assumption.** A delivery with no confirmation, or a receipt with no date, is
  excluded and counted in the open, never treated as on time.
- **Defects are reported, not used.** Where a column cannot support a metric (reorder levels, the
  movement clock), the notebook proves it cannot and stops there.
- **Window.** 2013-01-01 to 2016-05-31. Every month in it is complete; the last month is
  outcome-censored because the extract stops there.

`EDA_SUMMARY.md` (Arabic) carries the findings in the form they will be presented.
