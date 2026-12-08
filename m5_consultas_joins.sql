USE Ventas_Tech_DB;
GO

-- ========================================================
-- Consulta 1: (INNER JOIN)
-- Propósito: consolidar transacciones con atributos descriptivos de cliente y producto.
-- ========================================================
SELECT 
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria;

-- Hallazgo: el 55.8% de los ingresos totales se atribuye a laptos de la categoría Computación. Siendo el elemento de mayor valor. El mouse es un accesorio que no aporta significativamente a los ingresos se sugiere anclarlo a otro accesorio de manera que en conjunto se garantice la compra

-- ========================================================
-- Consulta 2: (LEFT JOIN)
-- Propósito: identificar clientes registrados sin compras para acciones de activación de CRM.
-- ========================================================
SELECT 
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo: no hay clientes inactivos, por tanto todos los clientes de la tabla tienen una compra identificada en la tabla de ventas
-- ========================================================
-- Consulta 3: (LEFT JOIN)
-- Propósito: detectar inventario sin rotación comercial en el período analizado.
-- ========================================================
SELECT 
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo:todos los productos registrados en la tabla de productos tienen asociada una o más venas en la tabla de ventas, es decir, no hay stock sin movimiento.  


-- ========================================================
-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: unificar ventas simulando dos canales comerciales (Online vs Presencial) y totalizar ingresos.
-- ========================================================
SELECT 
    canal,
    COUNT(*) AS cantidad_operaciones,
    SUM(total) AS total_facturado
FROM (
    SELECT 
        id_venta,
        fecha_venta,
        (cantidad * precio_unitario) AS total,
        'Online' AS canal
    FROM ventas
    WHERE id_venta % 2 = 0

    UNION ALL

    SELECT 
        id_venta,
        fecha_venta,
        (cantidad * precio_unitario) AS total,
        'Presencial' AS canal
    FROM ventas
    WHERE id_venta % 2 <> 0
) AS consolidado_canales
GROUP BY canal;

-- Hallazgo: el uso de canales digitales y presenciales se da de manera igualitaria 50% de operaciones en cada una, sin embargo, los canales presenciales aportan el 70,7% de los totales facturados haciendole el canal más efectivo de captación. Se debe fortalecer la estrategia para incrementar ingresos a través de la internet. 