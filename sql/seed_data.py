import random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(352)

BASE_LON, BASE_LAT = 32.734, 39.866
ZONES = [
    ("Beytepe Central Plaza", "Impervious Urban", 0.84),
    ("Engineering Faculty Block", "Built-Up", 0.78),
    ("KYK Dormitory Area", "Mixed Urban", 0.69),
    ("Beytepe Forest Edge", "Forest Canopy", 0.12),
    ("Botanical & Meadow Corridor", "Vegetation", 0.18),
    ("Sports & Parking Basin", "Asphalt/Hardscape", 0.88),
]
STAKEHOLDERS = [
    ("Sustainability Coordinator", "Hacettepe Green Campus", "read_write"),
    ("GIS Analyst", "GMT 352 Lab", "read_write"),
    ("Campus Facilities Director", "Beytepe Directorate", "approve"),
    ("Urban Climate Researcher", "GeoSpatial Group", "read"),
]
SDG_INDICATORS = [
    ("SDG 11", "11.6.2", "Annual mean fine particulate & thermal stress exposure", "C_delta"),
    ("SDG 11", "11.7.1", "Heat-resilient green/open space accessibility", "pct"),
    ("SDG 13", "13.1.1", "Extreme heat resilience & early-warning coverage", "index"),
    ("SDG 13", "13.2.1", "Campus climate adaptation monitoring integration", "score"),
]

def zone_wkt(idx: int) -> str:
    dlon = (idx % 3) * 0.004
    dlat = (idx // 3) * 0.003
    x0, y0 = BASE_LON + dlon, BASE_LAT + dlat
    x1, y1 = x0 + 0.003, y0 + 0.0022
    return f"SRID=4326;MULTIPOLYGON((({x0:.4f} {y0:.4f},{x1:.4f} {y0:.4f},{x1:.4f} {y1:.4f},{x0:.4f} {y1:.4f},{x0:.4f} {y0:.4f})))"

def sql_str(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"

lines = ["BEGIN;", ""]

for i in range(1, 205):
    base_name, lc, imp = ZONES[(i - 1) % len(ZONES)]
    name = f"{base_name} Sector {i:03d}"
    imp_val = max(0.02, min(0.98, round(imp + random.uniform(-0.05, 0.05), 3)))
    lines.append(
        f"INSERT INTO zone (zone_id, name, geom, land_cover_class, impervious_ratio) "
        f"VALUES ({i}, {sql_str(name)}, ST_GeomFromEWKT({sql_str(zone_wkt(i))}), {sql_str(lc)}, {imp_val});"
    )

for i in range(1, 205):
    role, org, scope = STAKEHOLDERS[(i - 1) % len(STAKEHOLDERS)]
    lines.append(
        f"INSERT INTO stakeholder (stakeholder_id, role_name, organization, access_scope) "
        f"VALUES ({i}, {sql_str(f'{role} #{i}')}, {sql_str(org)}, {sql_str(scope)});"
    )

for i in range(1, 205):
    sdg, target, metric, unit = SDG_INDICATORS[(i - 1) % len(SDG_INDICATORS)]
    lines.append(
        f"INSERT INTO sdg_indicator (indicator_id, sdg_code, target_code, metric_name, unit) "
        f"VALUES ({i}, {sql_str(sdg)}, {sql_str(target)}, {sql_str(f'{metric} (v{i})')}, {sql_str(unit)});"
    )

statuses = ["Active", "Active", "Active", "Maintenance", "Offline"]
sources = ["IoT_Logger", "AWS_Station", "Landsat_LST_Ref", "Mobile_Transect"]
for i in range(1, 241):
    zone_id = ((i - 1) % 204) + 1
    lon = BASE_LON + random.uniform(-0.004, 0.011)
    lat = BASE_LAT + random.uniform(-0.003, 0.009)
    src = sources[i % len(sources)]
    st = statuses[i % len(statuses)]
    wkt = f"SRID=4326;POINT({lon:.5f} {lat:.5f})"
    lines.append(
        f"INSERT INTO sensor_station (station_id, zone_id, geom, source_type, status) "
        f"VALUES ({i}, {zone_id}, ST_GeomFromEWKT({sql_str(wkt)}), {sql_str(src)}, {sql_str(st)});"
    )

start_dt = datetime(2026, 6, 1, 0, 0, 0)
for i in range(1, 601):
    station_id = ((i - 1) % 240) + 1
    ts = (start_dt + timedelta(hours=i * 3)).strftime("%Y-%m-%d %H:%M:%S")
    temp_c = round(random.uniform(18.0, 39.5), 2)
    hum = round(random.uniform(22.0, 78.0), 2)
    lst_c = round(temp_c + random.uniform(1.2, 8.5), 2)
    lines.append(
        f"INSERT INTO observation (obs_id, station_id, recorded_at, temp_c, humidity_pct, lst_c) "
        f"VALUES ({i}, {station_id}, TIMESTAMP {sql_str(ts)}, {temp_c}, {hum}, {lst_c});"
    )

risk_levels = ["Low", "Moderate", "High", "Critical"]
for i in range(1, 241):
    zone_id = ((i - 1) % 204) + 1
    stakeholder_id = ((i - 1) % 204) + 1
    period_start = (datetime(2026, 6, 1) + timedelta(days=(i % 90))).strftime("%Y-%m-%d")
    delta = round(random.uniform(0.5, 6.8), 2)
    risk = risk_levels[0] if delta < 2.0 else risk_levels[1] if delta < 3.5 else risk_levels[2] if delta < 5.2 else risk_levels[3]
    lines.append(
        f"INSERT INTO heat_risk_assessment (assessment_id, zone_id, stakeholder_id, period_start, uhi_delta_c, risk_level) "
        f"VALUES ({i}, {zone_id}, {stakeholder_id}, DATE {sql_str(period_start)}, {delta}, {sql_str(risk)});"
    )

for i in range(1, 241):
    assessment_id = i
    indicator_id = ((i - 1) % 204) + 1
    lines.append(
        f"INSERT INTO indicator_mapping (assessment_id, indicator_id) VALUES ({assessment_id}, {indicator_id});"
    )

lines.extend([
    "",
    "SELECT setval('zone_zone_id_seq', 204);",
    "SELECT setval('stakeholder_stakeholder_id_seq', 204);",
    "SELECT setval('sdg_indicator_indicator_id_seq', 204);",
    "SELECT setval('sensor_station_station_id_seq', 240);",
    "SELECT setval('observation_obs_id_seq', 600);",
    "SELECT setval('heat_risk_assessment_assessment_id_seq', 240);",
    "COMMIT;",
])

out_path = Path("sql/seed_data.sql")
out_path.write_text("\n".join(lines), encoding="utf-8")
print(f"Wrote {out_path} with {len(lines)} lines.")
