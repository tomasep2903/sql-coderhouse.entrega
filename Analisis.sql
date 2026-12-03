
-- 1. LIMPIEZA Y VALIDACIÓN PREVIA AL ANÁLISIS


-- Auditamos pedidos sin fecha para dimensionar registros incompletos antes de
-- agrupar por mes y evitar conteos o imputaciones erróneas.
SELECT
    pedido_id,
    cliente_id,
    producto_id,
    fecha_pedido
FROM pedidos
WHERE fecha_pedido IS NULL;

-- Medimos cuántos pedidos tienen nulos en precio o fecha para dimensionar
-- el impacto de los faltantes antes de calcular métricas de negocio.
SELECT
    COUNT(*) FILTER (WHERE precio_unitario IS NULL) AS pedidos_sin_precio_unitario,
    COUNT(*) FILTER (WHERE fecha_pedido IS NULL)    AS pedidos_sin_fecha
FROM pedidos;



-- 2. TOP 5 CLIENTES POR GASTO TOTAL (GROUP BY + SUM)

-- Detectamos los 5 clientes de mayor gasto acumulado para enfocar programas
-- de fidelización y evaluar si el ingreso depende de pocos compradores.
-- Usamos COALESCE en precio_unitario para rescatar el precio de lista cuando falta
-- y excluimos cancelados para medir facturación real.
SELECT
    c.cliente_id,
    c.nombre,
    COALESCE(c.ciudad, 'Sin informar') AS ciudad,
    COUNT(p.pedido_id) AS cantidad_pedidos,
    SUM(p.cantidad * COALESCE(p.precio_unitario, pr.precio_lista)) AS gasto_total
FROM pedidos p
JOIN clientes c ON p.cliente_id = c.cliente_id
JOIN productos pr ON p.producto_id = pr.producto_id
WHERE p.estado <> 'cancelado'
GROUP BY c.cliente_id, c.nombre, c.ciudad
ORDER BY gasto_total DESC
LIMIT 5;



-- 3. VENTAS TOTALES POR MES (FUNCIONES DE FECHA + COALESCE)

-- Agrupamos por mes usando COALESCE(p.fecha_pedido, c.fecha_registro) para no
-- descartar pedidos sin fecha de compra cargada y ver la evolución mensual.
SELECT
    DATE_TRUNC('month', COALESCE(p.fecha_pedido, c.fecha_registro))::DATE AS mes,
    COUNT(p.pedido_id) AS total_pedidos,
    SUM(p.cantidad * COALESCE(p.precio_unitario, pr.precio_lista)) AS ventas_totales
FROM pedidos p
JOIN productos pr ON p.producto_id = pr.producto_id
JOIN clientes c ON p.cliente_id = c.cliente_id
WHERE p.estado <> 'cancelado'
GROUP BY DATE_TRUNC('month', COALESCE(p.fecha_pedido, c.fecha_registro))
ORDER BY mes;



-- 4. 3 PRODUCTOS MENOS VENDIDOS

-- Identificamos los 3 productos con menor volumen de unidades para revisar
-- rotación de stock, ajustar precios o replantear su presencia en la carta.
SELECT
    pr.producto_id,
    pr.nombre,
    pr.categoria,
    COALESCE(SUM(p.cantidad) FILTER (WHERE p.estado <> 'cancelado'), 0) AS unidades_vendidas,
    COALESCE(SUM(p.cantidad * COALESCE(p.precio_unitario, pr.precio_lista))
        FILTER (WHERE p.estado <> 'cancelado'), 0.00) AS facturacion_generada
FROM productos pr
LEFT JOIN pedidos p ON pr.producto_id = p.producto_id
GROUP BY pr.producto_id, pr.nombre, pr.categoria
ORDER BY unidades_vendidas ASC, pr.producto_id ASC
LIMIT 3;



-- 5. RANKING DE PEDIDOS POR CATEGORÍA CON RANK() (WINDOW FUNCTION)

-- Rankeamos cada pedido dentro de su categoría según su monto para detectar
-- tickets altos por rubro y ver qué productos traccionan cada categoría.
SELECT
    pr.categoria,
    p.pedido_id,
    c.nombre AS cliente,
    pr.nombre AS producto,
    p.cantidad * COALESCE(p.precio_unitario, pr.precio_lista) AS monto_pedido,
    RANK() OVER (
        PARTITION BY pr.categoria
        ORDER BY p.cantidad * COALESCE(p.precio_unitario, pr.precio_lista) DESC
    ) AS ranking_en_categoria
FROM pedidos p
JOIN productos pr ON p.producto_id = pr.producto_id
JOIN clientes c ON p.cliente_id = c.cliente_id
WHERE p.estado <> 'cancelado'
ORDER BY pr.categoria, ranking_en_categoria, p.pedido_id;