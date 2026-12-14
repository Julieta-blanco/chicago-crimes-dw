USE chicago_crimes_dw;

-- 1. Crímenes por tipo de delito, mes y año
SELECT
    td.primary_type,
    t.anio,
    t.mes,
    COUNT(fc.id_crimen) AS cantidad_crimenes
FROM fact_crimenes fc
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
GROUP BY td.primary_type, t.anio, t.mes
ORDER BY t.anio, t.mes, cantidad_crimenes DESC;

-- 2. Evolución mensual y anual del total de crímenes
SELECT
    t.anio,
    t.mes,
    COUNT(fc.id_crimen) AS total_crimenes
FROM fact_crimenes fc
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
GROUP BY t.anio, t.mes
ORDER BY t.anio, t.mes;

-- 3. Distritos y barrios (community areas) con más incidentes
SELECT
    g.district,
    g.community_area_nombre,
    COUNT(fc.id_crimen) AS total_incidentes
FROM fact_crimenes fc
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
GROUP BY g.district, g.community_area_nombre
ORDER BY total_incidentes DESC;

-- 4. Tasa de arresto por tipo de delito y distrito
SELECT
    td.primary_type,
    g.district,
    COUNT(fc.id_crimen) AS total_crimenes,
    SUM(fc.arrest) AS total_arrestos,
    ROUND((SUM(fc.arrest) * 100.0) / COUNT(fc.id_crimen), 2) AS tasa_arresto_porcentaje
FROM fact_crimenes fc
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
GROUP BY td.primary_type, g.district
ORDER BY td.primary_type, g.district;

-- 5. Delitos más frecuentes según tipo y categoría de ubicación
SELECT
    td.primary_type,
    u.categoria_ubicacion,
    u.location_description,
    COUNT(fc.id_crimen) AS cantidad_crimenes
FROM fact_crimenes fc
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
JOIN dim_ubicacion u ON fc.id_ubicacion = u.id_ubicacion
GROUP BY td.primary_type, u.categoria_ubicacion, u.location_description
ORDER BY td.primary_type, cantidad_crimenes DESC;

-- 6. Porcentaje de crímenes domésticos por barrio
SELECT
    g.community_area_nombre,
    COUNT(fc.id_crimen) AS total_crimenes,
    SUM(fc.domestic) AS crimenes_domesticos,
    ROUND((SUM(fc.domestic) * 100.0) / COUNT(fc.id_crimen), 2) AS porcentaje_domestico
FROM fact_crimenes fc
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
GROUP BY g.community_area_nombre
ORDER BY porcentaje_domestico DESC;

-- 7. Delitos más frecuentes por día de la semana y franja horaria
SELECT
    t.dia_semana,
    t.hora,
    td.primary_type,
    COUNT(fc.id_crimen) AS cantidad
FROM fact_crimenes fc
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
GROUP BY t.dia_semana, t.hora, td.primary_type
ORDER BY cantidad DESC;

-- 8. Comunidades con mayor cantidad de crímenes graves (FBI Index)
SELECT
    g.community_area_nombre,
    COUNT(fc.id_crimen) AS crimenes_graves
FROM fact_crimenes fc
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
WHERE td.tipo_fbi = 'Index'
GROUP BY g.community_area_nombre
ORDER BY crimenes_graves DESC;

-- 9. Evolución anual de la tasa de arrestos por distrito
SELECT
    g.district,
    t.anio,
    COUNT(fc.id_crimen) AS total_crimenes,
    SUM(fc.arrest) AS total_arrestos,
    ROUND((SUM(fc.arrest) * 100.0) / COUNT(fc.id_crimen), 2) AS tasa_arresto_porcentaje
FROM fact_crimenes fc
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
GROUP BY g.district, t.anio
ORDER BY g.district, t.anio;

-- 10. Tipos de delito con mayor y menor tasa de arresto (mínimo 50 incidentes)
SELECT
    td.primary_type,
    COUNT(fc.id_crimen) AS total_crimenes,
    SUM(fc.arrest) AS total_arrestos,
    ROUND((SUM(fc.arrest) * 100.0) / COUNT(fc.id_crimen), 2) AS tasa_arresto_porcentaje
FROM fact_crimenes fc
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
GROUP BY td.primary_type
HAVING COUNT(fc.id_crimen) > 50
ORDER BY tasa_arresto_porcentaje DESC;

-- 11. Delitos registrados en fechas festivas
SELECT
    t.mes,
    t.dia,
    td.primary_type,
    COUNT(fc.id_crimen) AS cantidad
FROM fact_crimenes fc
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
WHERE (t.mes = 12 AND t.dia = 25)
   OR (t.mes = 7 AND t.dia = 4)
   OR (t.mes = 9 AND t.dia = 11)
   OR (t.mes = 12 AND t.dia = 31)
   OR (t.mes = 10 AND t.dia = 31)
GROUP BY t.mes, t.dia, td.primary_type
ORDER BY t.mes, t.dia, cantidad DESC;

-- 12. Comparación entre meses fríos (Enero-Febrero) y cálidos (Julio-Agosto)
SELECT
    CASE
        WHEN t.mes IN (1, 2) THEN 'Frío (Enero-Febrero)'
        WHEN t.mes IN (7, 8) THEN 'Cálido (Julio-Agosto)'
    END AS temporada,
    td.primary_type,
    COUNT(fc.id_crimen) AS cantidad
FROM fact_crimenes fc
JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
JOIN dim_tipo_delito td ON fc.id_tipo_delito = td.id_tipo_delito
WHERE t.mes IN (1, 2, 7, 8)
GROUP BY temporada, td.primary_type
ORDER BY temporada, cantidad DESC;

-- 13. Volumen total de crímenes vs. tasa de arresto por distrito
SELECT
    g.district,
    COUNT(fc.id_crimen) AS volumen_crimenes,
    ROUND((SUM(fc.arrest) * 100.0) / COUNT(fc.id_crimen), 2) AS tasa_arresto_porcentaje
FROM fact_crimenes fc
JOIN dim_geografia g ON fc.id_geografia = g.id_geografia
GROUP BY g.district
ORDER BY volumen_crimenes DESC;

-- 14. Incidentes domésticos y tasa de arresto según categoría de ubicación
SELECT
    u.categoria_ubicacion,
    COUNT(fc.id_crimen) AS total_domesticos,
    SUM(fc.arrest) AS arrestos,
    ROUND((SUM(fc.arrest) * 100.0) / COUNT(fc.id_crimen), 2) AS tasa_arresto
FROM fact_crimenes fc
JOIN dim_ubicacion u ON fc.id_ubicacion = u.id_ubicacion
WHERE fc.domestic = 1
GROUP BY u.categoria_ubicacion
ORDER BY total_domesticos DESC;

-- 15. Incidentes domésticos por día de la semana (fines de semana vs. días hábiles)
SELECT
    t.dia_semana_num,
    t.dia_semana,
    COUNT(fc.id_crimen) AS total_casos_domesticos
FROM fact_crimenes fc
INNER JOIN dim_tiempo t ON fc.id_tiempo = t.id_tiempo
WHERE fc.domestic = 1
GROUP BY t.dia_semana_num, t.dia_semana
ORDER BY t.dia_semana_num;