USE Ventas_Tech_DB;
GO

-- ========================================================
-- Consulta 1: Resumen ejecutivo mensual
-- ========================================================
SELECT 
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta);

-- ========================================================
-- Consulta 2: Ranking de productos (Top 5)
-- ========================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- ========================================================
-- Consulta 3: Clientes recurrentes (más de 1 compra)
-- ========================================================
SELECT 
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- ========================================================
-- Consulta 4: Productos por encima o por debajo del promedio
-- ========================================================
WITH ventas_por_producto AS (
    SELECT 
        id_producto,
        SUM(cantidad * precio_unitario) AS facturacion_producto
    FROM ventas
    GROUP BY id_producto
)
SELECT 
    id_producto,
    facturacion_producto,
    CASE 
        WHEN facturacion_producto >= (SELECT AVG(facturacion_producto) FROM ventas_por_producto) 
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS clasificacion_promedio
FROM ventas_por_producto
ORDER BY facturacion_producto DESC;

-- ========================================================
-- Bloque de cierre: Hallazgos de negocio
-- ========================================================
-- 1. Todas las transacciones fueron del mes de marzo con un total facturado de 6444 pesos.
-- 2. El producto más vendido fue el 2 pero solo representa el 5.6% de los ingresos totales, de modo que es un producto de enganche (valdría la pensa descontinuarlo para refocalizar estrategia de negocio), la concentración de ingresoso la da el producto 1. 
-- 3. El cliente 1 tiene el mayor aporte a las compra del mes (40,96%) y dada su recurrencia equivalente a los demas clientes, le convierte en un potencial cliente premium que pudiera requerir tasas preferenciales. 
-- 4. Se evidencia asimetría en la distribución de la facturación, hay tendencia hacia la izquierda (asimetría negativa) impulsada por los articulos 1 y 3. 