# 05 Smart Supply Chain Analysis

**Nine products account for every unfilled unit. Which one should the warehouse team investigate first?**

Across 73,595 orders, the warehouse picked 96.13% of the units customers requested. That average hides a choice. Dispatch tape had the largest shortage by volume, while a red tape dispenser accounted for the most unfilled order value.

[Power BI report](power%20bi/supply%20chain.pbix) · [Arabic web dashboard](reports/Supply%20Chain%20Dashboard%20%28Web%29.html) · [Notebooks](EDA/notebooks) · [Training data](https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis/releases/tag/data-v1) · [الملخص بالعربية](EDA/EDA_SUMMARY.md)

![Wexline Power BI navigation with seven reporting areas](assets/power%20bi%20view4.png)

**Microsoft Wide World Importers** · Training data · 1 January 2013 – 31 May 2016  
**SQL Server** for warehousing · **Python and pandas** for analysis · **Power BI** for reporting

## Where the shortfall sits

Of 227 products, just nine had any unpicked demand. The same nine appeared on open purchase lines at the end of the extract. Comparing them product by product reveals a close match that the company-wide fill rate misses.

| Selected products | Unpicked units | Open purchase units | Unfilled order value |
|---|---:|---:|---:|
| #193 · Glass with care dispatch tape | 67,296 | 67,296 | 248,995.20 |
| #86 · White 5XL T-shirt | 45,204 | 45,216 | 813,672.00 |
| #204 · Red tape dispenser | 32,600 | 32,600 | 1,043,200.00 |
| **Total across all nine** | **360,276** | **360,278** | **5,372,935.20** |

[Compare all nine products](EDA/tables/05_open_purchase_lines_vs_misses.csv) · [Inspect the purchasing analysis](EDA/notebooks/05_replenishment_and_suppliers.ipynb)

![Unpicked customer units and outstanding supplier units by product](EDA/figures/05_shortfall_and_open_po.png)

**Why the totals differ by only two units.** Differences across products offset each other. Four products match exactly (#78, #80, #193 and #204). The nine open purchase lines were due on 20 June 2016, after the data ends. The figures cannot establish whether those receipts arrived, which customer orders they covered, or whether suppliers caused the shortfall.

**Recommended first action** · Check the next receipt and outstanding customer allocations for #204 and #193. Prioritize #204 for order value and #193 for unit volume. Review the other seven items before changing inventory policy across the catalog.

## How performance was measured

| Measure | Result | Calculation and evidence |
|---|---:|---|
| Unit fill rate | **96.13%** | [8,950,628 units picked ÷ 9,310,904 ordered](EDA/tables/01_monthly_demand.csv) |
| Fully picked orders | **95.81%** | [Orders with every line complete](EDA/notebooks/02_service_level.ipynb) ÷ 73,595 orders |
| On-time delivery | **93.65%** | [65,956 on-time invoices ÷ 70,426 confirmed deliveries](EDA/tables/02_invoice_delivery.csv). Excludes 84 without confirmation |
| Unfilled order value | **5.37M** | [Unpicked quantity × each line’s net order price](EDA/tables/02_unmet_by_item.csv). Later fulfillment could still recover this value |
| Purchasing concentration | **99.98%** | [Fabrikam and Litware](EDA/tables/05_supplier_spend.csv) combined share of net purchase order value across seven suppliers |

A partially picked order contributes to the unit fill rate but fails the complete-order test. Delivery timing uses a different population because only confirmed deliveries can be scored.

## Explore the report

Open the PBIX in Power BI Desktop or download the [Arabic dashboard](reports/Supply%20Chain%20Dashboard%20%28Web%29.html) using **Download raw file** and open the saved HTML in a browser.

| Power BI pages | Question to investigate |
|---|---|
| 01 · Executive Overview | Which service and financial measures deserve attention? |
| 02 · Services and Access / 03 · On-Time Delivery | Which products went unfilled, and how late were confirmed deliveries? |
| 04 · Sourcing & Suppliers | Where is purchasing concentrated, and which receipts are outstanding? |
| 05 · Inventory and Capital | Which products account for the most capital on the shelf? |
| 06 · Margin and Pricing / 07 · Money and Collection | Where do negative margins occur, and what remains to be collected? |

### التقارير العربية

من بين ٢٢٧ صنفًا، تركز العجز كله في ٩ أصناف. لو الأولوية لعدد الوحدات، ابدأ بمراجعة شريط التغليف رقم ١٩٣. ولو الأولوية لقيمة الطلبات، ابدأ بموزّع الشريط الأحمر رقم ٢٠٤. قيمة الطلبات غير المنفذة مش خسارة مؤكدة، لأن البيانات بتنتهي قبل موعد التوريد المتوقع.

[فحص البيانات](reports/Data%20Profiling/Phase%202%20-%20Data%20Profiling%20Report%20%28AR%29.pdf) · [تنظيف البيانات](reports/Data%20Cleaning/Phase%203%20-%20Data%20Cleaning%20Report%20%28AR%29.pdf) · [التحليل الاستكشافي](reports/Data%20Analysis/Phase%204%20-%20EDA%20Report%20%28AR%29.pdf) · [مؤشرات الأداء](reports/Data%20Analysis/Phase%205%20-%20KPI%20and%20Decision%20Metrics%20%28AR%29.pdf) · [كل التقارير](reports)

## From source to report

1. **Profile the source.** [Eleven SQL scripts](sql/Data%20Profiling) test completeness, keys, relationships, dates, business rules and anomalies. The [profiling results](reports/Data%20Profiling) preserve the checks.
2. **Build the warehouse.** [Extract scripts](sql/data%20warehouse/Extract) copy the source into Bronze. [Cleaning notebooks](sql/data%20warehouse/Transform/Data%20Cleaning) apply documented rules across 31 Silver tables. The [cleaning map](reports/Data%20Cleaning/Phase%203%20-%20Data%20Cleaning%20Map.md) explains how exceptions are handled.
3. **Separate the facts.** [18 Gold views](sql/data%20warehouse/Load/gold_layer.sql) keep orders, invoices, purchase lines and stock movements at their own level of detail. Comparing quantities by product after aggregation avoids multiplying rows when several purchases and sales share an item.
4. **Validate the findings.** The [seven EDA notebooks](EDA/README.md) independently read Bronze through [a shared Python module](EDA/eda_common.py) and apply cleaning rules in memory. Their [CSV tables](EDA/tables) and [charts](EDA/figures) are available without a database.

**Limits of the data** · Inventory is a closing snapshot. Movement totals do not reconcile to that balance, and 218 products exceed their recorded targets by more than 100 times. Historical stock levels and automated reorder recommendations would need better inputs. [See all measurement limits](EDA/tables/07_cannot_measure.csv).

## Reproduce the analysis

### Start with the final warehouse

The notebooks look for a folder named exactly `supply chain analysis`. Use the destination below when cloning.

```powershell
git clone https://github.com/Ahmed-Analyst25/05-Smart-Supply-Chain-Analysis.git "supply chain analysis"
cd "supply chain analysis"
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install pandas matplotlib sqlalchemy pyodbc jupyterlab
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

