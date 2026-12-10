WITH
online_store AS (
    SELECT
        shop_code,
        brand_online_shop_code AS external_shop_code,
        channel_code,
        shop_name
    FROM id_store_db.sto_online_shop
),
base_order AS (
    SELECT
        order_code,
        delivery_code,
        shop_code,
        order_create_time
    FROM id_order_db.t_fulfill_delivery_order fdo
	WHERE fdo.CREATE_TIME >= CURDATE() - INTERVAL 1 DAY
	  AND fdo.CREATE_TIME < CURDATE()
),
base_return AS (
    SELECT r.*
    FROM id_order_db.t_fulfill_return r
    INNER JOIN (
        SELECT DISTINCT delivery_code
        FROM base_order
    ) b ON r.delivery_code = b.delivery_code
),
return_product AS (
    SELECT rp.*
    FROM id_order_db.t_fulfill_return_product rp
    INNER JOIN (
        SELECT DISTINCT fulfill_return_code
        FROM base_return
    ) r ON rp.fulfill_return_code = r.fulfill_return_code
),
product_ref AS (
    SELECT p.*
    FROM id_pim_db.t_pim_product p
    INNER JOIN (
        SELECT DISTINCT product_code
        FROM return_product
    ) rp ON p.product_code = rp.product_code
),
store_ref AS (
    SELECT s.*
    FROM id_store_db.sto_store s
    INNER JOIN (
        SELECT DISTINCT in_node_code
        FROM base_return
    ) r ON s.store_code = r.in_node_code
)
SELECT
    fr.external_order_code AS channel_order_no,
    fr.delivery_code AS delivery_order_no,
    fr.fulfill_return_code AS return_no,
    os.external_shop_code AS external_online_store_code,
    os.shop_name AS online_store_name,
    CASE
        WHEN fr.channel_code = 'Mapemall' THEN 'MAPCLUB'
        WHEN os.shop_name = 'Lacoste.com' THEN 'Lacoste.com'
        WHEN os.shop_name = 'sephora.co.id' THEN 'sephora.co.id'
        WHEN os.shop_name = 'id.tumi.com' THEN 'id.tumi.com'
        ELSE fr.channel_code
    END AS channel,
    CASE
        WHEN fr.return_mode = '11' THEN 'Return'
        WHEN fr.return_mode = '41' THEN 'Fail to Fulfill'
    END AS `type`,
    frp.reason_desc AS return_reason,
    CASE
        WHEN fr.status = '11' THEN 'Submitted'
        WHEN fr.status = '21' THEN 'Waiting Inbound'
        WHEN fr.status = '31' THEN 'Canceled'
        WHEN fr.status = '41' THEN 'QC Completed'
        WHEN fr.status = '51' THEN 'Completed'
    END AS return_status,
    ds.external_code AS return_store_code,
    ds.store_name AS return_store_name,
    CAST(fdo.order_create_time AS DATE) AS order_create_date,
    CAST(fr.create_time AS DATE) AS return_create_date,
    fr.create_time,
    fr.actual_in_time AS inbound_time,
    fr.company_code AS logistic_code,
    fr.express_code AS tracking_no,
    dp.product_name,
    frp.brand_sku_code AS return_external_sku_code,
    COUNT(frp.`count`) AS return_qty,
    frp.sale_price,
    frp.sell_price,
    SUM(frp.amount) AS amount,
    fr.freight
FROM base_return fr
LEFT JOIN base_order fdo
    ON fr.delivery_code = fdo.delivery_code
INNER JOIN online_store os
    ON fdo.shop_code = os.shop_code
LEFT JOIN return_product frp
    ON fr.fulfill_return_code = frp.fulfill_return_code
LEFT JOIN store_ref ds
    ON fr.in_node_code = ds.store_code
LEFT JOIN product_ref dp
    ON frp.product_code = dp.product_code
GROUP BY
    1,2,3,4,5,6,7,8,9,10,11,12,
    13,14,15,16,17,18,19,21,22,24
ORDER BY 14, 2
limit 5;
