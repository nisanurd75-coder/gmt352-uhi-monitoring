CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS zone (
    zone_id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    geom GEOMETRY(MultiPolygon, 4326) NOT NULL,
    land_cover_class VARCHAR(60) NOT NULL,
    impervious_ratio NUMERIC(4, 3) NOT NULL CHECK (impervious_ratio BETWEEN 0 AND 1)
);

CREATE TABLE IF NOT EXISTS sensor_station (
    station_id SERIAL PRIMARY KEY,
    zone_id INTEGER NOT NULL REFERENCES zone(zone_id) ON DELETE CASCADE,
    geom GEOMETRY(Point, 4326) NOT NULL,
    source_type VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Active', 'Maintenance', 'Offline'))
);

CREATE TABLE IF NOT EXISTS observation (
    obs_id SERIAL PRIMARY KEY,
    station_id INTEGER NOT NULL REFERENCES sensor_station(station_id) ON DELETE CASCADE,
    recorded_at TIMESTAMP NOT NULL,
    temp_c NUMERIC(5, 2) NOT NULL,
    humidity_pct NUMERIC(5, 2) NOT NULL CHECK (humidity_pct BETWEEN 0 AND 100),
    lst_c NUMERIC(5, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS stakeholder (
    stakeholder_id SERIAL PRIMARY KEY,
    role_name VARCHAR(80) NOT NULL,
    organization VARCHAR(120) NOT NULL,
    access_scope VARCHAR(60) NOT NULL
);

CREATE TABLE IF NOT EXISTS heat_risk_assessment (
    assessment_id SERIAL PRIMARY KEY,
    zone_id INTEGER NOT NULL REFERENCES zone(zone_id) ON DELETE CASCADE,
    stakeholder_id INTEGER NOT NULL REFERENCES stakeholder(stakeholder_id),
    period_start DATE NOT NULL,
    uhi_delta_c NUMERIC(5, 2) NOT NULL,
    risk_level VARCHAR(20) NOT NULL CHECK (risk_level IN ('Low', 'Moderate', 'High', 'Critical'))
);

CREATE TABLE IF NOT EXISTS sdg_indicator (
    indicator_id SERIAL PRIMARY KEY,
    sdg_code VARCHAR(10) NOT NULL,
    target_code VARCHAR(20) NOT NULL,
    metric_name VARCHAR(160) NOT NULL,
    unit VARCHAR(40) NOT NULL
);

CREATE TABLE IF NOT EXISTS indicator_mapping (
    assessment_id INTEGER NOT NULL REFERENCES heat_risk_assessment(assessment_id) ON DELETE CASCADE,
    indicator_id INTEGER NOT NULL REFERENCES sdg_indicator(indicator_id) ON DELETE CASCADE,
    PRIMARY KEY (assessment_id, indicator_id)
);

CREATE INDEX IF NOT EXISTS idx_zone_geom ON zone USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_station_geom ON sensor_station USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_obs_station_time ON observation (station_id, recorded_at);