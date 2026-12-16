USE Projeto_Ecommerce;

Show tables;

-- 1. INDICADORES GERAIS

SELECT
  ROUND(SUM(i.price), 2) AS gmv,
  COUNT(DISTINCT o.order_id) AS pedidos,
  COUNT(DISTINCT i.seller_id) AS lojas,
  COUNT(DISTINCT c.customer_unique_id) AS clientes,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');

-- 2. INDICADORES POR REGIAO 

SELECT
  CASE
    WHEN c.customer_state IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN c.customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN c.customer_state IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN c.customer_state IN ('PR','RS','SC') THEN 'Sul'
  END AS regiao,
  ROUND(SUM(i.price), 2) AS gmv,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY regiao
ORDER BY gmv DESC;

-- 3. Teste Status

SELECT order_status, COUNT(*) AS pedidos
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY pedidos DESC;

-- 4 EVOLUCAO MENSAL
SELECT
  DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS mes,
  ROUND(SUM(i.price), 2) AS gmv,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY mes
ORDER BY mes;

/* Remover Primeiro e Ultimo Mês com Apenas 1 Pedido 
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01' */
  
  -- Rank Lojas
  
SELECT
  i.seller_id AS loja,
  s.seller_state AS estado,
  ROUND(SUM(i.price), 2) AS gmv,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_sellers_dataset s ON i.seller_id = s.seller_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY i.seller_id, s.seller_state
HAVING COUNT(DISTINCT o.order_id) >= 30
ORDER BY gmv DESC
LIMIT 20;

	-- Ticket Por região: Preço do Item x Itens do Pedido
    
SELECT
  CASE
    WHEN c.customer_state IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN c.customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN c.customer_state IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN c.customer_state IN ('PR','RS','SC') THEN 'Sul'
  END AS regiao,
  COUNT(*) AS itens,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(SUM(i.price) / COUNT(*), 2) AS preco_medio_item,
  ROUND(COUNT(*) / COUNT(DISTINCT o.order_id), 2) AS itens_por_pedido,
  ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY regiao
ORDER BY ticket_medio DESC;  

-- 8. CLIENTES ATIVOS POR MES
SELECT
  DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS mes,
  COUNT(DISTINCT c.customer_unique_id) AS clientes_ativos,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT c.customer_unique_id), 2) AS pedidos_por_cliente
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY mes
ORDER BY mes;

-- 9. BASE DO DASHBOARD (mes x regiao x estado)
SELECT
  DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS mes,
  CASE
    WHEN c.customer_state IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN c.customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN c.customer_state IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN c.customer_state IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN c.customer_state IN ('PR','RS','SC') THEN 'Sul'
  END AS regiao,
  c.customer_state AS estado,
  ROUND(SUM(i.price), 2) AS gmv,
  COUNT(DISTINCT o.order_id) AS pedidos,
  COUNT(*) AS itens,
  COUNT(DISTINCT c.customer_unique_id) AS clientes
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i ON o.order_id = i.order_id
INNER JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY mes, regiao, estado
ORDER BY mes, estado;
