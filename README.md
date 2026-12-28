# Smart Supply Chain Analysis

<div align="center">
  <img src="supply-hero.gif" width="100%" alt="Wexline Supply Chain Intelligence: conceptual warehouse schematic with 96.13% unit fill, 360,276 unpicked units and 9 of 227 items with misses."/>
</div>

<p align="center">
  <b>End-to-end analytics case study</b> · Ahmed Saleh<br/>
  Microsoft Wide World Importers sample data · Jan 2013 – May 2016
</p>

<p align="center">
  <a href="power%20bi/supply%20chain.pbix"><b>Power BI report</b></a> &nbsp; / &nbsp;
  <a href="reports/Supply%20Chain%20Dashboard%20%28Web%29.html"><b>Arabic dashboard</b></a> &nbsp; / &nbsp;
  <a href="EDA/notebooks"><b>Python notebooks</b></a> &nbsp; / &nbsp;
  <a href="https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/tag/data-v1"><b>Data release</b></a>
</p>

<p align="center">
  <img alt="SQL Server" src="https://img.shields.io/badge/SQL%20Server-Warehouse-1F7066?style=flat-square"/>
  <img alt="Python" src="https://img.shields.io/badge/Python-Pandas%20%26%20EDA-1F7066?style=flat-square"/>
  <img alt="Power BI" src="https://img.shields.io/badge/Power%20BI-Dashboards-F2C811?style=flat-square"/>
  <img alt="Wide World Importers" src="https://img.shields.io/badge/WWI-Sample%20Data-151C20?style=flat-square"/>
</p>

---

## Executive brief

**Business question:** Where should a distribution business focus its next investigation to improve fulfillment, protect order value and understand its inventory position?

This project takes transactional data through profiling, a layered SQL Server warehouse, independent exploratory analysis in Python, and Power BI reporting. It turns service-level metrics into product-specific decisions while separating measured facts from assumptions.

| Scope | Scale | Finding |
| :--- | :--- | :--- |
| Demand | **73,595** orders · **231,412** order lines | 9.31M requested units |
| Service | **96.13%** unit fill · **93.65%** on-time delivery | 360,276 units unpicked |
| Concentration | **227** stock items · **9** with unpicked units | 100% of the shortfall concentrated in 3.96% of items |
| Engineering | **31** Silver tables · **18** Gold views | Seven independent EDA notebooks |

**Read the case:** [Diagnostic](#01--the-9-product-shortfall) · [KPIs](#02--service-and-financial-kpis) · [Architecture](#03--data-engineering-journey) · [Reports](#04--report-experience) · [Reproduction](#05--reproduce-the-analysis)

## 01 / The 9-product shortfall

The company-wide fill rate hides two different priorities: the largest shortage by units and the largest exposure by unfilled order value. Ranking the exact same nine products by either measure changes which one should be investigated first.

<img src="supply-diagnostic.gif" alt="Two ranked views of the nine affected products: unpicked units and unfilled order value, alongside open purchase lines. All figures follow published EDA aggregates." width="100%"/>

The animation compares verified published EDA aggregates. It is an explanatory visual, not a live dashboard. Unfilled order value is potential exposure, not confirmed lost revenue.

### The shortfall, item by item

Of 227 products, just nine (3.96% of the catalog) had any unpicked demand. All 360,276 unpicked units are concentrated in those nine. The same nine appeared on open purchase lines at the end of the extract. Comparing them product by product reveals a close match that the company-wide fill rate misses.

| Selected products | Unpicked units | Open purchase units | Unfilled order value |
|---|---:|---:|---:|
| #193 · Glass with care dispatch tape | 67,296 | 67,296 | 248,995.20 |
| #86 · White 5XL T-shirt | 45,204 | 45,216 | 813,672.00 |
| #204 · Red tape dispenser | 32,600 | 32,600 | 1,043,200.00 |
| **Total across all nine** | **360,276** | **360,278** | **5,372,935.20** |

[Compare all nine products](EDA/tables/05_open_purchase_lines_vs_misses.csv) · [Inspect the purchasing analysis](EDA/notebooks/05_replenishment_and_suppliers.ipynb)

![Unpicked customer units and outstanding supplier units by product](EDA/figures/05_shortfall_and_open_po.png)

**Why the totals differ by only two units.** Differences across products offset each other. Four products match exactly (#78, #80, #193 and #204). The nine open purchase lines were due on 20 June 2016, after the data ends. The figures cannot establish whether those receipts arrived, which customer orders they covered, or whether suppliers caused the shortfall.

### Decision priorities

| Priority | Evidence | Next check |
| :--- | :--- | :--- |
| **Volume · #193** | 67,296 unpicked units (18.68% of the nine-item shortfall) | Verify the next receipt and units allocated to outstanding orders. |
| **Order value · #204** | 1,043,200.00 unfilled order value (19.42% of the nine-item total) | Check the receipt and customer allocations before classifying the value as lost. |
| **Policy** | Net outstanding supplier quantity differs by only two units, but individual gaps differ. | Review the other seven items before changing inventory policy across the catalog. |

The supplier lines were not due until after the extract. These are recommended checks, not verified replenishment or evidence of causal supplier failure.

## 02 / Service and financial KPIs

| Measure | Result | Calculation and evidence |
|---|---:|---|
| Unit fill rate | **96.13%** | [8,950,628 units picked ÷ 9,310,904 ordered](EDA/tables/01_monthly_demand.csv) |
| Fully picked orders | **95.81%** | [Orders with every line complete](EDA/notebooks/02_service_level.ipynb) ÷ 73,595 orders |
| On-time delivery | **93.65%** | [65,956 on-time invoices ÷ 70,426 confirmed deliveries](EDA/tables/02_invoice_delivery.csv). Excludes 84 without confirmation |
| Unfilled order value | **5.37M** | [Unpicked quantity × each line’s net order price](EDA/tables/02_unmet_by_item.csv). Later fulfillment could still recover this value |
| Purchasing concentration | **99.98%** | [Fabrikam and Litware](EDA/tables/05_supplier_spend.csv) combined share of net purchase order value across seven suppliers |

A partially picked order contributes to the unit fill rate but fails the complete-order test. Delivery timing uses a different population because only confirmed deliveries can be scored.

### Evidence gallery

| Service level | Sourcing concentration |
| :--- | :--- |
| [![Monthly unit fill rate](EDA/figures/02_fill_rate_by_month.png)](EDA/figures/02_fill_rate_by_month.png) | [![Supplier purchasing concentration](EDA/figures/05_supplier_concentration.png)](EDA/figures/05_supplier_concentration.png) |
| [Underlying service evidence](EDA/tables/02_fill_rate_by_month.csv) | [Underlying supplier spend](EDA/tables/05_supplier_spend.csv) |

[All published headline metrics](EDA/tables/07_headline_metrics.csv) · [All EDA figures](EDA/figures)

## 03 / Data engineering journey

<img src="supply-pipeline.gif" width="100%" alt="Animated architecture of the warehouse model and independent Bronze-based Python validation path."/>

1. **Profile the source.** [Eleven SQL scripts](sql/Data%20Profiling) test completeness, keys, relationships, dates, business rules and anomalies. The [profiling results](reports/Data%20Profiling) preserve the checks.
2. **Build the warehouse.** [Extract scripts](sql/data%20warehouse/Extract) copy the source into Bronze. [Cleaning notebooks](sql/data%20warehouse/Transform/Data%20Cleaning) apply documented rules across 31 Silver tables. The [cleaning map](reports/Data%20Cleaning/Phase%203%20-%20Data%20Cleaning%20Map.md) explains how exceptions are handled.
3. **Separate the facts.** [18 Gold views](sql/data%20warehouse/Load/gold_layer.sql) keep orders, invoices, purchase lines and stock movements at their own level of detail. Comparing quantities by product after aggregation avoids multiplying rows when several purchases and sales share an item.
4. **Validate the findings.** The [seven EDA notebooks](EDA/README.md) independently read Bronze through [a shared Python module](EDA/eda_common.py) and apply cleaning rules in memory. Their [CSV tables](EDA/tables) and [charts](EDA/figures) are available without a database.
5. **Communicate decisions.** The Power BI report and Arabic HTML/PDF reports present the operational and financial questions.

The flow below separates the warehouse modeling path from the independent validation path. The EDA notebooks do not depend on a prior Gold notebook run.

```mermaid
flowchart LR
    A["Wide World Importers"] --> P["SQL profiling"]
    P --> B["Bronze"]
    B --> S["Silver: 31 tables"]
    S --> G["Gold: 18 grain-aware views"]
    G --> R["Power BI"]
    B --> V["Read-only Python EDA"]
    V --> E["CSV and chart evidence"]
```

### Seven analytical notebooks

| Notebook | Business question | Evidence |
| :--- | :--- | :--- |
| [01 Demand & seasonality](EDA/notebooks/01_demand_and_seasonality.ipynb) | When does demand occur? | [Monthly demand](EDA/tables/01_monthly_demand.csv) |
| [02 Service level](EDA/notebooks/02_service_level.ipynb) | Did the customer get what they ordered? | [Unmet demand by item](EDA/tables/02_unmet_by_item.csv) |
| [03 Stock position](EDA/notebooks/03_stock_position.ipynb) | Where is inventory value concentrated? | [ABC analysis](EDA/tables/03_abc_table.csv) |
| [04 Movement & coverage](EDA/notebooks/04_movement_and_coverage.ipynb) | What can movements explain about coverage? | [Movement by month](EDA/tables/04_movement_by_month.csv) |
| [05 Replenishment & suppliers](EDA/notebooks/05_replenishment_and_suppliers.ipynb) | How does outstanding supply compare with unmet demand? | [Open purchase lines vs misses](EDA/tables/05_open_purchase_lines_vs_misses.csv) |
| [06 Customers & concentration](EDA/notebooks/06_customers_and_concentration.ipynb) | How do segment behavior and concentration differ? | [Segment behavior](EDA/tables/06_segment_behaviour.csv) |
| [07 Relationships & findings](EDA/notebooks/07_relationships_and_findings.ipynb) | Are cross-table joins valid, and which measures are supported? | [Measurement limits](EDA/tables/07_cannot_measure.csv) |

### Measurement guardrails

- Inventory is a closing snapshot, not a historical stock balance. Movement totals do not reconcile to that balance, and 218 products exceed their recorded targets by more than 100 times.
- Historic stock levels and automated reorder recommendations would need better inputs.
- Delivery timing excludes invoices with no confirmed delivery.
- Final purchase lines were due outside the extract; unfilled order value is not confirmed lost revenue.

[See all measurement limits](EDA/tables/07_cannot_measure.csv).

## 04 / Report experience

<img src="assets/power%20bi%20view4.png" alt="Wexline report navigation artwork showing seven reporting areas" width="100%"/>

The original Wexline navigation artwork shows the report layout, not a rendered dashboard with live values.

Open the PBIX in Power BI Desktop or download the [Arabic dashboard](reports/Supply%20Chain%20Dashboard%20%28Web%29.html) using **Download raw file** and open the saved HTML in a browser.

| Power BI pages | Question to investigate |
|---|---|
| 01 · Executive Overview | Which service and financial measures deserve attention? |
| 02 · Services and Access / 03 · On-Time Delivery | Which products went unfilled, and how late were confirmed deliveries? |
| 04 · Sourcing & Suppliers | Where is purchasing concentrated, and which receipts are outstanding? |
| 05 · Inventory and Capital | Which products account for the most capital on the shelf? |
| 06 · Margin and Pricing / 07 · Money and Collection | Where do negative margins occur, and what remains to be collected? |

### التقارير العربية

[الملخص التنفيذي بالعربية](EDA/EDA_SUMMARY.md)

من بين ٢٢٧ صنفًا، تركز العجز كله في ٩ أصناف. لو الأولوية لعدد الوحدات، ابدأ بمراجعة شريط التغليف رقم ١٩٣. ولو الأولوية لقيمة الطلبات، ابدأ بموزّع الشريط الأحمر رقم ٢٠٤. قيمة الطلبات غير المنفذة مش خسارة مؤكدة، لأن البيانات بتنتهي قبل موعد التوريد المتوقع.

[فحص البيانات](reports/Data%20Profiling/Phase%202%20-%20Data%20Profiling%20Report%20%28AR%29.pdf) · [تنظيف البيانات](reports/Data%20Cleaning/Phase%203%20-%20Data%20Cleaning%20Report%20%28AR%29.pdf) · [التحليل الاستكشافي](reports/Data%20Analysis/Phase%204%20-%20EDA%20Report%20%28AR%29.pdf) · [مؤشرات الأداء](reports/Data%20Analysis/Phase%205%20-%20KPI%20and%20Decision%20Metrics%20%28AR%29.pdf) · [كل التقارير](reports)

## 05 / Reproduce the analysis

### Start with the final warehouse

The notebooks look for a folder named exactly `supply chain analysis`. Use the destination below when cloning.

```powershell
git clone https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis.git "supply chain analysis"
cd "supply chain analysis"
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install pandas matplotlib seaborn sqlalchemy pyodbc jupyterlab
```

1. Download [SupplyChainWarehouse](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/download/data-v1/SupplyChainWarehouse). The file is a SQL Server backup without an extension. Add `.bak` locally if needed.
2. In SQL Server Management Studio, restore the backup as `SupplyChainWarehouse` on a compatible development instance. Use a fresh instance to avoid replacing an existing database.
3. Install Microsoft ODBC Driver 18 for SQL Server. The [connection module](source/OOB/database_connection.py) uses Windows authentication on `localhost\SQLEXPRESS`. Adjust the instance name there if needed.
4. Run `.\.venv\Scripts\python.exe -m jupyter lab` and open [02_service_level.ipynb](EDA/notebooks/02_service_level.ipynb). Run all cells, then compare the output with the [published metrics](EDA/tables/07_headline_metrics.csv).

### Check the totals in SQL Server

```sql
SELECT COUNT(DISTINCT OrderID) AS Orders,
       COUNT(*) AS OrderLines,
       SUM(Quantity) AS Ordered,
       SUM(PickedQuantity) AS Picked,
       SUM(Quantity - PickedQuantity) AS Unpicked
FROM SupplyChainWarehouse.bronze.OrderLines;
```

Expected result across the supplied extract is **73,595 orders · 231,412 lines · 9,310,904 ordered · 8,950,628 picked · 360,276 unpicked**.

### Rebuild from the raw sample

> [!WARNING]
> The database creation script drops an existing `SupplyChainWarehouse` and disconnects active sessions. Run it only on a disposable development instance. Skip it if you restored the final warehouse.

Restore [WideWorldImporters-Full.bak](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/download/data-v1/WideWorldImporters-Full.bak) as `WideWorldImporters`. In [Extract](sql/data%20warehouse/Extract), run `create_schemas_and_database.sql`, `ddl_bronze_layer.sql`, `ddl_silver_layer.sql` and `loading_data_to_bronze.sql` in order. Follow the cleaning map and transformation notebooks, then run [gold_layer.sql](sql/data%20warehouse/Load/gold_layer.sql). The [cleaned backup](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/download/data-v1/supply-chain-cleaned-data) provides an intermediate checkpoint.

[All three backups](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/tag/data-v1) · [SHA-256 checksums](data/SHA256SUMS.txt) · [Microsoft sample database project](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/wide-world-importers)


## 06 / Project resources

| Area | Open |
| :--- | :--- |
| Raw and warehouse backups | [Training data release](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/tag/data-v1) · [SHA-256 checksums](data/SHA256SUMS.txt) |
| SQL profiling | [11 profiling scripts](sql/Data%20Profiling) · [Profiling documentation](reports/Data%20Profiling) |
| Warehouse | [Extract](sql/data%20warehouse/Extract) · [Cleaning notebooks](sql/data%20warehouse/Transform/Data%20Cleaning) · [Gold SQL](sql/data%20warehouse/Load/gold_layer.sql) |
| Exploratory analysis | [EDA guide](EDA/README.md) · [Notebooks](EDA/notebooks) · [Tables](EDA/tables) · [Figures](EDA/figures) |
| Modeling rationale | [Data model build](reports/Data%20Model%20Build%20-%20Steps%20and%20Rationale%20%28AR%29.html) · [Galaxy schema](reports/Galaxy%20Schema%20Model%20-%20Power%20BI%20%28AR%29.html) |
| Reporting | [Editable PBIX](power%20bi/supply%20chain.pbix) · [Arabic web dashboard](reports/Supply%20Chain%20Dashboard%20%28Web%29.html) · [Reports](reports) |
| Case study narrative | [Full project report](reports/Full%20Project%20Report%20%28AR%29.html) · [Business problems and dashboard plan](reports/Business%20Problems%20and%20Dashboard%20Plan%20%28AR%29.html) |
| Documentation animations | [Hero](supply-hero.gif) · [Diagnostic](supply-diagnostic.gif) · [Data journey](supply-pipeline.gif) |

---

<div align="center">

**AHMED SALEH / DATA ANALYTICS PORTFOLIO**

SQL Server · Python · Power BI · Supply Chain Analytics

[GitHub profile](https://github.com/Ahmed-Analyst25)

</div>
