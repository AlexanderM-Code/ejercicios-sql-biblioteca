-- Ejercicios SQL: base de datos biblioteca (BigQuery)

-- ============================================
-- NIVEL 1
-- ============================================

-- 1. Cinco filas de prestamos
SELECT prestamo_id, socio_id, libro_id, fecha_prestamo
FROM biblioteca.prestamos
LIMIT 5;

-- 2. Libros en el catalogo
SELECT COUNT(*) AS total_libros
FROM biblioteca.libros;

-- 3. Socios activos
-- Nota: si activo fuera texto, usar WHERE activo = 'true' o 'si'
SELECT COUNT(*) AS socios_activos
FROM biblioteca.socios
WHERE activo = TRUE;

-- ============================================
-- NIVEL 2
-- ============================================

-- 4. Dune: prestamos (filas) vs personas distintas
SELECT COUNT(*) AS prestamos,
       COUNT(DISTINCT p.socio_id) AS personas
FROM biblioteca.prestamos p
JOIN biblioteca.libros l ON p.libro_id = l.libro_id
WHERE l.titulo = 'Dune';

-- 5. Emma: misma consulta
SELECT COUNT(*) AS prestamos,
       COUNT(DISTINCT p.socio_id) AS personas
FROM biblioteca.prestamos p
JOIN biblioteca.libros l ON p.libro_id = l.libro_id
WHERE l.titulo = 'Emma';

-- 6. Filas totales y socios distintos
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT socio_id) AS socios_distintos
FROM biblioteca.prestamos;

-- ============================================
-- NIVEL 3
-- ============================================

-- 7. Los 5 libros mas prestados
-- Se agrupa por libro_id y titulo para no sumar libros distintos con el mismo titulo
SELECT l.libro_id, l.titulo, COUNT(*) AS prestamos
FROM biblioteca.prestamos p
JOIN biblioteca.libros l ON p.libro_id = l.libro_id
GROUP BY l.libro_id, l.titulo
ORDER BY prestamos DESC
LIMIT 5;

-- 8. Prestamos por categoria
SELECT l.categoria, COUNT(*) AS prestamos
FROM biblioteca.prestamos p
JOIN biblioteca.libros l ON p.libro_id = l.libro_id
GROUP BY l.categoria
ORDER BY prestamos DESC;

-- 9. Prestamos por mes (asume fecha_prestamo tipo DATE)
-- Se incluye el anio para no mezclar el mismo mes de anios distintos
SELECT EXTRACT(YEAR FROM fecha_prestamo) AS anio,
       EXTRACT(MONTH FROM fecha_prestamo) AS mes,
       COUNT(*) AS prestamos
FROM biblioteca.prestamos
GROUP BY anio, mes
ORDER BY anio, mes;

-- 10. Prestamos abiertos (sin fecha de devolucion)
SELECT COUNT(*) AS abiertos
FROM biblioteca.prestamos
WHERE fecha_devolucion IS NULL;

-- ============================================
-- NIVEL 4
-- ============================================

-- 11. prestamo_id repetidos en abril
SELECT prestamo_id, COUNT(*) AS veces
FROM biblioteca.prestamos_abril
GROUP BY prestamo_id
HAVING COUNT(*) > 1;

-- 12. Dune en abril: todas las filas vs sin repetir, y promedio mensual ene-mar
-- Nota: asume que la tabla prestamos contiene solo enero a marzo (3 meses)
SELECT
  (SELECT COUNT(*)
   FROM biblioteca.prestamos_abril a
   JOIN biblioteca.libros l ON a.libro_id = l.libro_id
   WHERE l.titulo = 'Dune') AS abril_todas_las_filas,
  (SELECT COUNT(DISTINCT a.prestamo_id)
   FROM biblioteca.prestamos_abril a
   JOIN biblioteca.libros l ON a.libro_id = l.libro_id
   WHERE l.titulo = 'Dune') AS abril_sin_repetir,
  (SELECT ROUND(COUNT(*) / 3, 1)
   FROM biblioteca.prestamos p
   JOIN biblioteca.libros l ON p.libro_id = l.libro_id
   WHERE l.titulo = 'Dune') AS promedio_mensual_ene_mar;

-- 13. Prestamos de abril por semana (fecha en texto dd/mm/aaaa)
-- SAFE.PARSE_DATE evita que una fecha mal formateada rompa toda la consulta
-- La primera semana puede empezar en marzo (lunes anterior al 1 de abril)
SELECT DATE_TRUNC(SAFE.PARSE_DATE('%d/%m/%Y', fecha_prestamo), WEEK(MONDAY)) AS semana,
       COUNT(DISTINCT prestamo_id) AS prestamos
FROM biblioteca.prestamos_abril
GROUP BY semana
ORDER BY semana;

-- 14. Libros que nunca se prestaron (ene-mar)
SELECT l.libro_id, l.titulo
FROM biblioteca.libros l
LEFT JOIN biblioteca.prestamos p ON l.libro_id = p.libro_id
WHERE p.libro_id IS NULL;

-- ============================================
-- DESAFIO FINAL
-- Cada consulta debe devolver 0 filas si todo esta bien
-- ============================================

-- 15a. Filas repetidas
SELECT prestamo_id, COUNT(*) AS veces
FROM biblioteca.prestamos_abril
GROUP BY prestamo_id
HAVING COUNT(*) > 1;

-- 15b. Fechas en otro formato (no se pueden convertir)
SELECT prestamo_id, fecha_prestamo
FROM biblioteca.prestamos_abril
WHERE SAFE.PARSE_DATE('%d/%m/%Y', fecha_prestamo) IS NULL;

-- 15c. Libros sin prestamo
-- Si devuelve filas, es un hallazgo: hay libros que nunca se prestaron
SELECT l.libro_id, l.titulo
FROM biblioteca.libros l
LEFT JOIN biblioteca.prestamos p ON l.libro_id = p.libro_id
WHERE p.libro_id IS NULL;
