-- =====================================================================
-- M5 - Consultas con JOINs | RetailPro
-- Esquema supuesto (ajustar a tu script del Módulo 3):
--   regiones(id_region, region)
--   clientes(id_cliente, nombre, email, fecha_registro, segmento, id_region)
--   categorias(id_categoria, categoria)
--   productos(id_producto, nombre_producto, precio, id_categoria)
--   ventas(id_venta, fecha_venta, id_cliente, id_producto, cantidad, precio_unitario)
-- =====================================================================


-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: una fila por venta con cliente, producto, categoría y región.
-- Es la fuente de datos principal para Power BI (agrupa por región/categoría, filtra por segmento).
SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre              AS nombre_cliente,
    c.segmento,
    r.region,
    p.nombre_producto,
    cat.categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  p   ON v.id_producto  = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
INNER JOIN regiones   r   ON c.id_region    = r.id_region
ORDER BY v.fecha_venta;

-- Hallazgo: [N] ventas quedaron enriquecidas con cliente, producto, categoría y región.
-- [Comparar con COUNT(*) de ventas: si coinciden, ninguna venta se perdió en los INNER JOIN.]


-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo: [N] de [TOTAL] clientes registrados nunca compraron; [completar: cuándo se registraron].
-- CRM puede priorizarlos con una campaña de primera compra.


-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto los revise.
SELECT
    p.nombre_producto,
    cat.categoria,
    p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo: [N] productos del catálogo no tienen ninguna venta; [completar: categoría predominante].
-- Producto debería evaluar si conviene promocionarlos, reubicarlos o retirarlos del catálogo.


-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: total vendido por origen. La columna "canal" no existe en las tablas:
-- se crea como literal en cada SELECT. Criterio de separación: dos períodos (ajustar al tuyo).
SELECT canal, SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Primer semestre' AS canal
    FROM ventas
    WHERE fecha_venta >= '2025-01-01' AND fecha_venta < '2025-07-01'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Segundo semestre' AS canal
    FROM ventas
    WHERE fecha_venta >= '2025-07-01' AND fecha_venta < '2026-01-01'
) AS consolidado
GROUP BY canal;

-- Hallazgo: [el origen X] vende más que [Y] ($[monto] vs $[monto]).
-- [Completar con una lectura de negocio: ¿crece, cae, se concentra?]
