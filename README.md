# SAP Procurement Intelligence & Vendor Performance Analytics

An enterprise-oriented SAP ABAP on S/4HANA portfolio project focused on procurement reporting, vendor spend visibility, and modern S/4HANA data modeling practices.

---

## 🎯 Project Vision & Business Problem

Procurement teams require real-time visibility into purchasing documents, supplier transactions, order quantities, and net order values. Relying on raw table lookups (`SE16N`) or fragmented reports makes it difficult to aggregate vendor spend, audit zero-value line items, and support timely purchasing decisions.

This solution demonstrates an end-to-end progression from **Classical ALV Reporting** to **Object-Oriented ALV (`CL_SALV_TABLE`)** and **ABAP Core Data Services (CDS) View Entities** on SAP S/4HANA—reflecting how SAP technical consultants modernize legacy reporting into Clean Core, code-to-data architectures.

---

## 💡 Key Implemented Features

* **Multi-Criteria Selection Screen:** Flexible filtering by Purchasing Document (`EBELN`), Company Code (`BUKRS`), and Supplier (`LIFNR`) using `SELECT-OPTIONS` and modern Open SQL host variables (`@`).
* **Relational Database Retrieval:** Optimized `INNER JOIN` between Purchasing Document Header (`EKKO`) and Item (`EKPO`) tables, retrieving only required fields rather than `SELECT *`.
* **Classical ALV Grid (`REUSE_ALV_GRID_DISPLAY`):** Legacy-compatible interactive reporting featuring a custom `SLIS` field catalog, configured column widths (`OUTPUTLEN`), sorting, and dynamic aggregations.
* **Object-Oriented ALV (`CL_SALV_TABLE`):** Modernized, Fiori-styled ALV implementation using `CL_SALV_TABLE=>FACTORY( )`, standard toolbar functions, optimized column layouts, and automated totals for `Net Price` and `Net Order Value`.
* **S/4HANA Data Modeling (ABAP CDS View Entity):** Database-level `define view entity` (`ZI_PROCUREMENT_PO`) built in Eclipse ADT, pushing join execution down to SAP HANA with semantic currency (`@Semantics.amount.currencyCode`) and unit of measure (`@Semantics.quantity.unitOfMeasure`) annotations.
* **Data Integrity & QA Validation:** Cross-verified report outputs against source `EKPO` records via `SE16N`, validating edge cases such as zero-quantity and zero-net-value line items.

---

## 🛠️ Technology Stack

* **Platform:** SAP S/4HANA (ABAP 7.5+)
* **Development Environments:** Eclipse ABAP Development Tools (ADT), SAP GUI (`SE38`, `SE80`, `SE16N`)
* **Reporting Frameworks:** Object-Oriented ALV (`CL_SALV_TABLE`), Classical ALV (`REUSE_ALV_GRID_DISPLAY`)
* **Data Modeling & Querying:** ABAP CDS View Entities, Modern Open SQL, ABAP Dictionary (`EKKO`, `EKPO`)
* **Version Control:** Git & GitHub

---

## 🏗️ Architecture & Evolution

1. **Phase 1 — Classical Procedural Reporting (`ZMM_PROCUREMENT_ALV`):** Built baseline `EKKO`–`EKPO` `INNER JOIN` with `SELECT-OPTIONS` and `REUSE_ALV_GRID_DISPLAY` using a custom field catalog to support legacy ECC-style reporting requirements.
2. **Phase 2 — Object-Oriented Refactoring (`ZMM_PROCUREMENT_OO_ALV`):** Refactored presentation logic to `CL_SALV_TABLE` to eliminate manual field catalog boilerplate, enable full Fiori-theme ALV toolbar capabilities, and enforce clean separation of data retrieval and UI rendering.
3. **Phase 3 — Code-to-Data Modernization (`ZI_PROCUREMENT_PO`):** Modeled the procurement dataset as an ABAP CDS View Entity in Eclipse ADT with camelCase field aliases and semantic annotations, preparing the data model for OData exposure and SAP Fiori consumption.

---

## 📂 Repository Structure

```text
├── docs/                  # Business Requirements (BRD), Technical Design (TDD), & Test Cases
├── screenshots/           # Execution outputs for Classical ALV, OO SALV, & CDS Data Preview
└── src/
    ├── ZMM_PROCUREMENT_ALV.abap      # Classical ALV report (REUSE_ALV_GRID_DISPLAY)
    ├── ZMM_PROCUREMENT_OO_ALV.abap   # Modern Object-Oriented ALV report (CL_SALV_TABLE)
    └── ZI_PROCUREMENT_PO.ddls        # ABAP CDS View Entity (Eclipse ADT)
```

---

## ✅ Completed Milestones

* [x] Business Requirements Document (BRD) & Technical Design Document (TDD)
* [x] `EKKO`–`EKPO` `INNER JOIN` with modern Open SQL syntax and `SELECT-OPTIONS`
* [x] Classical ALV implementation with custom field catalog, sorting, and aggregations
* [x] Database-level validation via `SE16N` (including zero-value item verification)
* [x] Object-Oriented ALV (`CL_SALV_TABLE`) refactoring with Fiori styling and automated totals
* [x] ABAP CDS View Entity (`ZI_PROCUREMENT_PO`) activation and Data Preview in Eclipse ADT

---

## 🚀 Future Roadmap

* **OData Service & Fiori Elements:** Expose `ZI_PROCUREMENT_PO` via SAP Gateway / RAP (`@OData.publish` or Service Binding) to build a Fiori List Report application.
* **Vendor Performance KPIs:** Extend the CDS model with calculated fields for delivery variance and open order tracking.
