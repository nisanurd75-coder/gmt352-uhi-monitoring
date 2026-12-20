# GMT 352 – Urban Heat Island & Campus Microclimate Monitoring

## Problem Definition & UN SDG Alignment
This project designs a geospatial engineering workflow to monitor urban heat island (UHI) intensity and microclimate risk across Hacettepe University Beytepe Campus and surrounding land-cover zones. It supports **UN SDG 11** (Target 11.6: urban environmental impact and resilience) and **UN SDG 13** (Target 13.1: climate resilience) through zone-level `uhi_delta_c` and `risk_level` indicators.

## Legal & Ethical Aspects
The workflow relies on non-personal open geospatial layers and spatially aggregated environmental records, minimizing direct re-identification risks under KVKK. Open-data license conditions are respected, and satellite/sensor resolution constraints are documented.

## Mini-World & Stakeholders
- **Mini-World:** Analysis polygons (`ZONE`) contain monitoring stations (`SENSOR_STATION`) that log time-series records (`OBSERVATION`), feeding periodic `HEAT_RISK_ASSESSMENT` outputs linked to `SDG_INDICATOR` metrics.
- **Stakeholders:** Campus administration (intervention priority), sustainability/environment unit (indicator tracking), researchers (spatial analysis), and students (open reporting).

## Repository Structure
- `data/`: Real-world spatial datasets and exported layers
- `diagrams/`: ER diagram and three supporting UML diagrams
- `sql/`: Schema definitions, seed data scripts, and analytical queries
- `report/`: Final report draft (max 10 pages)