<p align="center">
  <h1 align="center">Global Supply Chain Business Intelligence & Data Warehousing</h1>
</p>

An end-to-end Enterprise Business Intelligence (BI) solution that transforms raw transaction logs into an actionable, multidimensional analysis platform. This project implements a comprehensive layered architecture involving source data engineering, ETL pipelines, an Enterprise Data Warehouse (EDW) Snowflake schema, an OLAP multi-dimensional cube, and advanced interactive Power BI dashboards.

Check out for more details: <br>
📃 **<a href="./Case Study Document 1.pdf">Case Study Document 1</a>** <br>
📃 **<a href="./Case Study Document 2.pdf">Case Study Document 2</a>** <br>



## Project Architecture Overview

The system follows a classic Microsoft SQL Server BI Stack architecture:
1. **Data Sources**: Global heterogeneous sources (OLTP relational structures + Flat File extracts)
2. **Intermediate Stage**: Staging tables designed for non-breaking ingestion
3. **ETL Pipelines**: SQL Server Integration Services (SSIS) automated packages with complex sorting, merging, and SCD updates
4. **Data Warehouse (EDW)**: Formulated relational database under a Snowflake Schema variant architecture
5. **OLAP Layer**: SQL Server Analysis Services (SSAS) multi-dimensional analytics architecture including hierarchies, MDX scripts, and KPIs
6. **BI Presentation Layer**: Power BI dashboards and localized reporting frameworks connected securely via live query mechanisms

---
<p align="center">
  <h2 align="center">Project Steps</h2>
</p>


## 1. Dataset Selection and Source Ingestion
The foundation of this deployment leverages the **DataCo Supply Chain Dataset**, a comprehensive global OLTP dataset reflecting more than 3 years of retail sales logs across global operational limits (spanning from 2015.01.01 to 2018.01.31)

### Selection Justifications
* **Depth & Complexity**: Comprises 53 unique operational transactional attributes representing 180,519 detailed line-item records
* **Hierarchy Potential**: Embeds comprehensive business descriptors (`Category Name`, `Customer City`, `Department Name`) ideal for dimensional leveling
* **Temporal Framework**: Incorporates multi-state timestamps (`Order Date`, `Shipping Date`) facilitating Lifecycle Event Tracking and Accumulating Fact optimization

### Dataset Metrics At a Glance
* **Customers**: 20,652 unique clients across 563 global municipal distributions
* **Products**: 118 catalog items mapping through 51 unique classification categories and 11 corporate departments
* **Transactions**: 65,752 strategic parent orders containing 180,519 individual child item transactions

<table align="center">
  <tr>
    <td align="center">
      <img src="images/ER-Diagram.png" alt="Description">
      <br>
      <b>ER Diagram for source dataset</b>
    </td>
  </tr>
</table>

---

## 2. Source System Data Engineering & Normalization
To fully simulate modern enterprise operational landscapes, the unified spreadsheet master export was fragmented into heterogeneous data source structures mimicking separate administrative domains

### Fragmentation Tasks
1. **OLTP Relational Extraction**: Ingested and structured the core tables inside a source database named `DWBI_SourceDB` Data models were engineered into 7 distinct relational structures
   * `Customers`: Holds primary demographic and metadata scopes
   * `Departments`, `Categories`, `Products`: Normalized product structural hierarchy
   * `Orders` & `OrderItems`: Broken down parent-child transactional ledger tables containing specific measures
2. **Flat File Extraction**: Slipped address tracking metrics out of the core transactional layer by exporting the `CustomerAddresses` data into a standalone delimited text file (`Customer_Addresses.txt`). This simulates cross-department enterprise extraction pipelines

<table align="center">
  <tr>
    <td align="center">
      <img src="images/Object Explorer Database Architecture view.png" alt="Description">
      <br>
      <b>Database Architecture view</b>
    </td>
  </tr>
</table>

---

## 3. Solution Architecture Modeling
The processing pipeline establishes a decoupled, highly responsive architectural design to guarantee full data fidelity from source ingestion up to client-facing visualization grids

### Architectural Building Blocks
1. **Staging Database (`DWBI_StagingDB`)**: Ingests direct transactional copy targets without relational foreign constraints to allow rapid, non-blocking asynchronous operational dumping
2. **Warehouse Core (`DWBI_DW`)**: Operates on a customized star-pattern variant optimized for high-volume dimensional reporting queries
3. **Semantic Storage Model**: Implements analytical hyper-caches inside an SSAS OLAP Engine to drive lightning-fast corporate business metric calculation arrays

<table align="center">
  <tr>
    <td align="center">
      <img src="images/Overall System Architecture Flowchart.png" alt="Description">
      <br>
      <b>Overall System Architecture Flowchart</b>
    </td>
  </tr>
</table>

---

## 4. Enterprise Data Warehouse Design & Table Development
The analytical operational core database `DWBI_DW` runs a dimensional structure characterized by a **Snowflake Schema Relational Design** to guarantee zero descriptive redundancy across critical deep item chains

### Dimensional Framework Matrix
* **`DimDate`**: Pre-generated immutable master calendar dimension (spanning 2015 to 2030) resolving temporal metrics down to specific days, business week boundaries, fiscal quarters, and weekend indices
* **`DimCustomer` (Slowly Changing Dimension - SCD Type 2)**: Tracks absolute customer history over time. Embeds chronological tracking frames (`StartDate`, `EndDate`) to properly historicalize location changes or segment re-assignments
* **Product Snowflake Hierarchy**: To maintain relational accuracy, the category chain is structurally snowflaked into three strict cascading layers: `DimProduct` $\rightarrow$ `DimCategory` $\rightarrow$ `DimDepartment`
* **`FactSales`**: Constructed at line-item granularity (matching individual `OrderItemID` entries). It joins the dimension tables through surrogate keys and captures precise business metrics alongside inline shipping profiles and degenerate dimension vectors

<table align="center">
  <tr>
    <td align="center">
      <img src="images/Snowflake Schema Relational Model.jpg" alt="Description">
      <br>
      <b>Snowflake Schema Relational Model</b>
    </td>
  </tr>
</table>

---

## 5. ETL Integration Pipeline Development
Automated ETL processing architecture was designed using **SQL Server Integration Services (SSIS)** to manage high-speed structural loads following exact dimensional dependencies

### Pipeline Choreography
1. **Independent Dimension Ingestion**: Fires target lookups and loads fundamental parents like `DimDate` and `DimDepartment`
2. **Hierarchical Merges**: Employs `Merge Join` sorting operations within the Data Flow to reconstruct deep surrogate connections for `DimCategory` and `DimProduct`
3. **SCD Processing**: Routes the `Customer_Addresses.txt` flat file and staging stream into an **SCD Type 2 Transformation Block**, dynamically marking obsolete profiles and expanding active timeline rows
4. **Fact Pipeline Resolution**: Aggregates staging transaction fields, enforces variable type conversions, maps active operational records using multi-stage dimension index lookups, and streams entries into the final fact tables

<table align="center">
  <tr>
    <td align="center">
      <img src="images/Load_DW.dtsx Control Flow Diagram.png" alt="Description">
      <br>
      <b>Control Flow Diagram</b>
    </td>
  </tr>
</table>

---

## 6. Accumulating Lifecycle Fact Implementation
To calculate lifecycle performance metrics, an **Accumulating Fact Table Pattern** was integrated directly into `FactSales` to measure real-world warehouse logistics durations

### Lifecycle Pipeline Engineering
1. **Fact Extension**: Added specialized tracking dates (`accm_txn_create_time`, `accm_txn_complete_time`) and processing duration fields (`txn_process_time_hours`)
2. **Initial Entry Baseline**: During day-to-day data flow operations, order entries write standard runtime stamps to `accm_txn_create_time` while initializing downstream shipping targets as explicit database `NULL` values
3. **Simulated Processing Pipeline**: Engineered an isolated process package (`Update_FactSales_Completion.dtsx`) that monitors staging data completion inputs. It derives completion intervals by checking actual shipping dates, writes entries to `accm_txn_complete_time`, and computes localized processing runtimes in hours


---

## 7. Semantic Cube Development & MDX Inlining
Using **SQL Server Analysis Services (SSAS)**, a semantic calculation layer was built to map transactional relationships into an enterprise-ready multidimensional cube

### Analytical Framework Configurations
* **Dimension Attributes**: Business identifiers were explicitly assigned across dimensions while structural keys and administrative metadata were cleanly hidden from end-user discovery layers
* **Composite Hierarchy Maps**: Configured geographical tracking configurations (`Country` $\rightarrow$ `State` $\rightarrow$ `City`) using composite keys to cleanly handle overlapping regional state abbreviations across global boundaries
* **Key Performance Indicators (KPIs)**: Scaled multi-layered metrics using custom MDX logic arrays
  * **Sales Performance**: Analyzes absolute monetary intake trends against a corporate revenue benchmark ($500,000 baseline)
  * **Delivery Performance**: Evaluates logistics performance against strict operational constraints ($\le 3$ Days shipping limit)

<table align="center">
  <tr>
    <td align="center">
      <img src="images/SSAS Cube Unified Data Source View Layout.png" alt="Description">
      <br>
      <b>SSAS Cube Unified Data Source View Layout</b>
    </td>
  </tr>
</table>

---

## 8. Multi-Dimensional OLAP In-Memory Testing
The compiled analytical semantic layer was deployed to an enterprise SSAS instance and mapped directly into desktop workbook analytical engines to execute complex ad-hoc corporate analytical routines

### Validated Analytical Routines
* **Roll-Up & Drill-Down**: Tested time-intelligence groupings by fluidly expanding multi-tier date structures (Year $\rightarrow$ Month $\rightarrow$ Individual Day entries)
* **Slicing**: Segmented global operational performance states down to distinct customer demographic cohorts
* **Dicing**: Constructed high-density analytical matrix windows looking at explicit multi-dimensional points (e.g., tracking `Accessories` sales under the `Outdoors` department for the `Consumer` segment during selected fiscal months)
* **Pivot Translation**: Dynamically swapped structural row data into multi-column trends to instantly generate cross-tabulated views

<table align="center">
  <tr>
    <td align="center">
      <img src="images/Live Cube PivotTable Connection View.jpg" alt="Description">
      <br>
      <b>Live Cube PivotTable Connection View</b>
    </td>
  </tr>
</table>

---

## 9. Enterprise Interactive Reporting Dashboards
An executive visualization platform was engineered in **Power BI Desktop**, establishing a direct link to the underlying dimensional data models to create comprehensive operational control views

### Dashboard Component Highlights

### 1. Tabular Matrix Visual
* Displays operational line-item performance over time, mapping deep row groups (`Department Name` $\rightarrow$ `Category Name`) alongside time hierarchies
* Includes conditional indicators showcasing transaction count ratios, baseline metrics, and customized month-over-month trend evaluations

### 2. Cascading Dashboard
* Utilizes responsive slicers to control dashboard parameters across independent visual groupings
* Bridges key metrics across corporate channels: total sales tracking cards ($36.5M baseline), overall profit highlights ($3.93M net profit), horizontal performance bar charts, and historical trend line graphs
* Integrates automated reset bookmarks to instantly restore baseline visual filters across all reporting tiles

### 3. Chronological Line Explorer
* Provides hierarchical navigation capability through multi-tier date structures
* Allows stakeholders to drill from annual summary totals directly down into quarterly anomalies and localized weekly seasonal shifts

### 4. Semantic Contextual Drill-Through Engine
* Implements right-click data actions on summary line items, enabling users to jump directly to a dedicated granular focus panel
* **Localized Context Layout Elements**: Includes localized target gauges driven by dynamic DAX variables, order-to-shipping mode donut matrices, and dynamic map layers tracking sales distributions using geographical coordinates

<table align="center">
  <tr>
    <td align="center">
      <img src="images/PowerBI Model View.png" alt="Description">
      <br>
      <b>Power BI Model View</b>
    </td>
  </tr>
</table>


| ![Dashboard 1](images/PowerBI%20Dashboards.png) | ![Dashboard 2](images/PowerBI%20Dashboards2.png) |
| :---: | :---: |
| Master Dashboard | Drill through window |


## Business Intelligence Service Deployment
The finalized corporate dashboard models were published securely into corporate cloud analytical networks via the **Power BI Service** portal. This cloud workspace environment enables secure stakeholder collaboration, role-based security configurations, mobile app delivery, and automated processing schedules directly against live SQL Server data gateways



## Repository Structure & Deployment Manifest
```text
├── 01 Data Sources/
│   ├── Customer_Addresses.txt
│   ├── DataCoSupplyChainDataset.csv
│   └── SourceDB_TableDesign.xlsx
├── 02 SQL Scripts/
│   ├── DW_CreateTables.sql
│   ├── DW_PopulateDimDate.sql
│   ├── SourceDB_CreateTables.sql
│   └── SourceDB_PopulateTables.sql
├── 03 Stored Procedures/
│   ├── DimCategory Stored Procedure.sql
│   ├── DimDepartment Stored Procedure.sql
│   └── DimProduct Stored Procedure.sql
├── 04 DataWarehouse DB/
│   └── DWBI_DW.bak
├── 05 Supply Chain Data Warehousing/
├── 06 SupplyChain Analytics Cube/
├── 07 Excel Reports/
│   └── DWBI_OLAP Demonstration.xlsx
├── 08 PowerBI Reports/
│   └── Power BI Reports.pbix
├── 09 Project Deliverables/
│   ├── DW Architecture.drawio
│   ├── DW ER Diagram.drawio
│   └── Source ER Diagram.drawio
├── Case Study Document 1.pdf
├── Case Study Document 2.pdf
└── README.MD