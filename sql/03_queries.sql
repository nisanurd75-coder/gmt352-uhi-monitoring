-- 1. Bölge bazlı ortalama sıcaklık (temp_c), LST ve ısı adası farkı (UHI delta)
SELECT
    z.zone_id,
    z.name,
    z.land_cover_class,
    ROUND(AVG(o.temp_c)::numeric, 2) AS avg_temp_c,
    ROUND(AVG(o.lst_c)::numeric, 2) AS avg_lst_c,
    ROUND(AVG(h.uhi_delta_c)::numeric, 2) AS avg_uhi_delta_c
FROM zone z
LEFT JOIN sensor_station s ON s.zone_id = z.zone_id
LEFT JOIN observation o ON o.station_id = s.station_id
LEFT JOIN heat_risk_assessment h ON h.zone_id = z.zone_id
GROUP BY z.zone_id, z.name, z.land_cover_class
ORDER BY avg_uhi_delta_c DESC NULLS LAST;

-- 2. Yüksek ve kritik ısı riski taşıyan bölgeler (SDG 11 & 13 eşleşmeli)
SELECT
    z.name AS zone_name,
    h.period_start,
    h.uhi_delta_c,
    h.risk_level,
    i.sdg_code,
    i.target_code,
    i.metric_name
FROM heat_risk_assessment h
JOIN zone z ON z.zone_id = h.zone_id
JOIN indicator_mapping im ON im.assessment_id = h.assessment_id
JOIN sdg_indicator i ON i.indicator_id = im.indicator_id
WHERE h.risk_level IN ('High', 'Critical')
ORDER BY h.uhi_delta_c DESC;

-- 3. Sensör istasyonu durum özeti ve aktif/bakım/çevrimdışı sayıları
SELECT
    status,
    source_type,
    COUNT(*) AS station_count
FROM sensor_station
GROUP BY status, source_type
ORDER BY status, station_count DESC;

-- 4. Arazi örtüsü sınıfına göre geçirimsizlik oranı ve gözlem sayısı
SELECT
    z.land_cover_class,
    COUNT(DISTINCT z.zone_id) AS zone_count,
    ROUND(AVG(z.impervious_ratio)::numeric, 3) AS avg_impervious_ratio,
    COUNT(o.obs_id) AS observation_count
FROM zone z
LEFT JOIN sensor_station s ON s.zone_id = z.zone_id
LEFT JOIN observation o ON o.station_id = s.station_id
GROUP BY z.land_cover_class
ORDER BY avg_impervious_ratio DESC;

-- 5. Paydaş rolüne göre yapılan ısı riski değerlendirme sayıları
SELECT
    st.role_name,
    st.organization,
    COUNT(h.assessment_id) AS assessment_count,
    ROUND(AVG(h.uhi_delta_c)::numeric, 2) AS avg_delta_c
FROM stakeholder st
LEFT JOIN heat_risk_assessment h ON h.stakeholder_id = st.stakeholder_id
GROUP BY st.role_name, st.organization
ORDER BY assessment_count DESC;

-- =====================================================================
-- Ref: Akoglu & Acet (2023) - Green vs. Impervious Zone LST & UHI Delta
-- Compares mean LST and UHI delta across land_cover_class categories
-- =====================================================================
SELECT
    z.land_cover_class,
    COUNT(DISTINCT z.zone_id) AS zone_count,
    ROUND(AVG(z.impervious_ratio)::numeric, 2) AS avg_impervious_ratio,
    ROUND(AVG(o.lst_c)::numeric, 2) AS avg_lst_c,
    ROUND(AVG(o.temp_c)::numeric, 2) AS avg_temp_c,
    ROUND(AVG(h.uhi_delta_c)::numeric, 2) AS avg_uhi_delta_c
FROM zone z
LEFT JOIN sensor_station s ON s.zone_id = z.zone_id
LEFT JOIN observation o ON o.station_id = s.station_id
LEFT JOIN heat_risk_assessment h ON h.zone_id = z.zone_id
GROUP BY z.land_cover_class
ORDER BY avg_lst_c DESC NULLS LAST;

-- =====================================================================
-- Ref: Akoglu & Acet (2023) - 50 m Park Buffer Cooling Effect (PostGIS)
-- Finds stations within 50 m of green/park zones (uses geography for meters)
-- =====================================================================
SELECT
    park.name AS park_zone,
    s.station_id,
    ROUND(ST_Distance(park.geom::geography, s.geom::geography)::numeric, 1) AS dist_to_park_m,
    ROUND(AVG(o.lst_c)::numeric, 2) AS avg_lst_c
FROM zone park
JOIN sensor_station s
  ON ST_DWithin(park.geom::geography, s.geom::geography, 50)
JOIN observation o
  ON o.station_id = s.station_id
WHERE park.land_cover_class ILIKE '%park%'
   OR park.land_cover_class ILIKE '%green%'
   OR park.land_cover_class ILIKE '%forest%'
GROUP BY park.name, s.station_id, park.geom, s.geom
ORDER BY dist_to_park_m ASC;