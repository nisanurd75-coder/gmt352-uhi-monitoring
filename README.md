# GMT 352 – Urban Heat Island & Campus Microclimate Monitoring

## Problem Definition & UN SDG Alignment
This project designs a geospatial engineering workflow to monitor urban heat island (UHI) intensity and microclimate risk across Hacettepe University Beytepe Campus and surrounding land-cover zones. It supports **UN SDG 11** (Target 11.6: urban environmental impact and resilience) and **UN SDG 13** (Target 13.1: climate resilience) through zone-level `uhi_delta_c` and `risk_level` indicators.

## Legal & Ethical Aspects
The workflow relies on non-personal open geospatial layers and spatially aggregated environmental records, minimizing direct re-identification risks under KVKK. Open-data license conditions are respected, and satellite/sensor resolution constraints are documented.

## Mini-World & Stakeholders
- **Mini-World:** Analysis polygons (`ZONE`) contain monitoring stations (`SENSOR_STATION`) that log time-series records (`OBSERVATION`), feeding periodic `HEAT_RISK_ASSESSMENT` outputs linked to `SDG_INDICATOR` metrics.
- **Stakeholders:** Campus administration (intervention priority), sustainability/environment unit (indicator tracking), researchers (spatial analysis), and students (open reporting).

## Remote Sensing & NDVI Map
- **Study Area:** Hacettepe University Beytepe Campus, Ankara
- **Data Source:** Copernicus Browser – Sentinel-2 L2A
- **Acquisition Date:** July 29, 2026 (`0%` cloud cover)
- **Format & Resolution:** 32-bit float GeoTIFF (`10 m/px`, `EPSG:32636` source / `EPSG:3857` project CRS)
- **Software:** QGIS (visualization, bilinear resampling, print layout)

![Hacettepe University Beytepe Campus – Sentinel-2 L2A NDVI Analysis](data/finalndvi.png)

## Repository Structure
- `data/`: Real-world spatial datasets and exported layers (`2026-07-29-00_00_2026-07-29-23_59_Sentinel-2_L2A_NDVI.tiff`, `finalndvi.png`)
- `diagrams/`: ER diagram and three supporting UML diagrams (Class, State Machine, Use Case)
- `sql/`: Schema definitions (`01_schema.sql`), seed data scripts (`seed_data.py`, `seed_data.sql`), and analytical queries (`03_queries.sql`)
- `report/`: Final report draft