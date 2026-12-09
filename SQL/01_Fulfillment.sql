with
online_store AS (
    SELECT
        shop_code,
        brand_online_shop_code AS external_shop_code,
        channel_code,
        shop_name
    FROM id_store_db.sto_online_shop
    WHERE shop_name IN (
			'LAZADA Lacoste', 'LAZADA MANGO', 'LAZADA ETUDE', 'LAZADA BOOTS', 'Lazada Kipling', 'LAZADA Travelogue', 'LAZADA Pepe Jeans', 'LAZADA Marks Spencer', 
		 'Lacoste.com', 'sephora.co.id', 'id.tumi.com', 'Aloyoga.co.id',
		 'SHOPEE MANGO', 'SHOPEE TYPO OFFICIAL SHOP', 'SHOPEE ETUDE', 'SHOPEE TRIUMPH OFFICAL STORE', 'SHOPEE COTTON ON OFFICIAL SHOP', 'SHOPEE MARKS & SPENCER', 'SHOPEE TOMMY HILFIGER', 'SHOPEE ANELLO', 'SHOPEE RUBI', 'SHOPEE TRAVELOGUE', 'SHOPEE KIPLING', 'SHOPEE CALVIN KLEIN', 'SHOPEE BOOTS', 'SHOPEE BENSHERMAN', 
		 'TOKOPEDIA COTTON ON', 'TOKOPEDIA BEN SHERMAN', 'TOKOPEDIA MARKS & SPENCER', 'TOKOPEDIA MAPFASHIONBAZAAR', 'TOKOPEDIA TYPO', 'TOKOPEDIA ETUDE', 'TOKOPEDIA CALVIN KLEIN', 'TOKOPEDIA TOMMY HILFIGER', 'TOKOPEDIA KIPLING [Inactive]', 'TOKOPEDIA BOOTS', 'TOKOPEDIA ANELLO', 'TOKOPEDIA MANGO', 
		 'ZALORA COTTON ON', 'ZALORA SWATCH', 'ZALORA ETUDE', 'ZALORA BEN SHERMAN', 'ZALORA SWAROVSKI', 'ZALORA LACOSTE', "ZALORA BRIC'S", 'ZALORA TRUE RELIGION', 'ZALORA MARKS & SPENCER', 'ZALORA LACOSTE SG', 'ZALORA MAP FASHION [Inactive]', 'ZALORA BCBG MAXAZRIA', 'ZALORA CALVIN KLEIN', 'ZALORA COTTON ON (Inactive)', 'ZALORA KIPLING', 'ZALORA TED BAKER', 'ZALORA LACOSTE MY', 'ZALORA PANDORA', 'ZALORA MAP FASHION', 'ZALORA BOOTS', 'ZALORA TRAVELOGUE', 'ZALORA ANELLO', 'ZALORA TOMMY HILFIGER ', 'ZALORA FOREVER NEW', 'ZALORA GANT',
		 'BLIBLI ANELLO', 'BLIBLI BEN SHERMAN', 'BLIBLI BOOTS', 'BLIBLI ETUDE', 'BLIBLI KIPLING', 'BLIBLI MANGO', 'BLIBLI Marks & Spencer Men', 'BLIBLI Marks & Spencer Women', 'BLIBLI TL',
		 'ANELLO', 'BCBG MAXAZRIA', 'BEN SHERMAN', 'BENETTON', 'BOOTS', 'BRICS', 'CALVIN KLEIN', 'CATH KIDSTON', 'COTTON ON', 'DOROTHY PERKINS', 'ETUDE', 'FLIK FLAK', 'FOREVER NEW', 'INNISFREE', 'KIPLING', 'LACOSTE', 'LANEIGE', 'MANGO', 'MARKS & SPENCER', 'MARKS & SPENCER inactive', 'PANDORA', 'PEPE JEANS', 'RUBI', 'SULWHASOO', 'SWAROVSKI', 'SWATCH', 'TED BAKER', 'TOMMY HILFIGER', 'TOPMAN', 'TOPSHOP', 'TOPSHOP TOPMAN', 'TRAVELOGUE', 'TRIUMPH', 'TRUE RELIGION', 'TUMI', 'TYPO', 'GANT',
		 'TIKTOK BOOTS', 'TIKTOK ETUDE',
		 'Sephora Endless Aisle', 'Boots Endless Aisle', 'Marks & Spencer Endless Aisle', 'Mango Endless Aisle', 'Tumi Endless Aisle', 'True Religion Endless Aisle', 'Travelogue Endless Aisle', 'Tommy Hilfiger Endless Aisle', 'Ted Baker Endless Aisle', 'Swatch Endless Aisle', 'SWAROVSKI Endless Aisle', 'Pandora Endless Aisle', 'MAP Fashion Bazaar Endless Aisle', 'Lacoste Endless Aisle', 'Kipling Endless Aisle', 'Forever New Endless Aisle', 'Flik Flak Endless Aisle', 'Cath Kidston Endless Aisle', 'Calvin Klein Endless Aisle', 'Brics Endless Aisle', 'Ben Sherman Endless Aisle', 'Anello Endless Aisle', 'Typo Endless Aisle', 'Rubi Endless Aisle', 'Cotton On Endless Aisle'
    )
),
base_order AS (
    SELECT fdo.*
    FROM id_order_db.t_fulfill_delivery_order fdo
	WHERE fdo.CREATE_TIME >= CURDATE() - INTERVAL 1 DAY
	  AND fdo.CREATE_TIME < CURDATE()
      AND fdo.status <> '22'
      AND fdo.pay_time IS NOT NULL
),
order_receive AS (
    SELECT r.*
    FROM id_order_db.t_order_receive r
    INNER JOIN (
        SELECT DISTINCT order_code
        FROM base_order
    ) b ON r.order_code = b.order_code
),
delivery_item AS (
    SELECT i.*
    FROM id_order_db.t_fulfill_delivery_order_item i
    INNER JOIN (
        SELECT DISTINCT delivery_code
        FROM base_order
    ) b ON i.delivery_code = b.delivery_code
),
order_express AS (
    SELECT e.*
    FROM id_order_db.t_order_express e
    INNER JOIN (
        SELECT DISTINCT order_code, delivery_code
        FROM base_order
    ) b
       ON e.order_code = b.order_code
      AND e.sub_order_code = b.delivery_code
),
order_payment AS (
    SELECT p.*
    FROM id_order_db.t_order_payment p
    INNER JOIN (
        SELECT DISTINCT order_code
        FROM base_order
    ) b ON p.order_code = b.order_code
),
product_ref AS (
    SELECT p.*
    FROM id_pim_db.t_pim_product p
    INNER JOIN (
        SELECT DISTINCT product_code
        FROM delivery_item
    ) i ON p.product_code = i.product_code
),
store_ref AS (
    SELECT s.*
    FROM id_store_db.sto_store s
    INNER JOIN (
        SELECT DISTINCT route_node_code
        FROM base_order
    ) b ON s.store_code = b.route_node_code
)
SELECT
    fdo.order_code AS order_no,
    fdo.delivery_code AS delivery_order_no,
    fdo.external_order_code AS channel_order_no,
    fdo.node_doc_no AS wms_order_no,
--     CASE
--         WHEN fdo.delivery_code =
--              LAG(fdo.delivery_code) OVER (
--                  ORDER BY fdo.pay_time, fdo.delivery_code
--              )
--         THEN 0
--         ELSE 1
--     END AS do_count,
    CASE
        WHEN fdo.delivery_order_type = '1'
        THEN 'Sales Order'
    END AS do_type,
    CASE
        WHEN fdo.status = '11' THEN 'Waiting to Route'
        WHEN fdo.status = '12' THEN 'Routing'
        WHEN fdo.status = '13' THEN 'Routing failed'
        WHEN fdo.status = '14' THEN 'Sending to WMS'
        WHEN fdo.status = '15' THEN 'Sent to WMS'
        WHEN fdo.status = '16' THEN 'Order Picking'
        WHEN fdo.status = '17' THEN 'Ready to Ship'
        WHEN fdo.status = '18' THEN 'Shipped'
        WHEN fdo.status = '19' THEN 'Picking failed'
        WHEN fdo.status = '20' THEN 'Canceled'
        WHEN fdo.status = '21' THEN 'Delivery failed'
        WHEN fdo.status = '22' THEN 'Voided'
        WHEN fdo.status = '23' THEN 'Completed'
    END AS status,
    ds.external_code AS external_store_code,
    ds.store_name,
    os.external_shop_code AS external_online_store_code,
    os.shop_name AS online_store_name,
    CASE
        WHEN fdo.channel_code = 'Mapemall' THEN 'MAPCLUB'
        WHEN os.shop_name = 'Lacoste.com' THEN 'Lacoste.com'
        WHEN os.shop_name = 'sephora.co.id' THEN 'sephora.co.id'
        WHEN os.shop_name = 'id.tumi.com' THEN 'id.tumi.com'
        ELSE fdo.channel_code
    END AS channel,
    CASE
        WHEN fdo.is_cod = '1' THEN 'yes'
        WHEN fdo.is_cod = '0' THEN 'no'
    END AS is_cod,
    CAST(fdo.order_create_time AS DATE) AS create_date,
    fdo.order_create_time AS create_time,
    fdo.pay_time AS payment_time,
    oe.create_time AS ready_to_ship_time,
    fdo.receive_outbound_time AS ship_time,
    fdo.finished_time AS complete_time,
    orcv.country_name AS country,
    orcv.province_name AS province,
    orcv.city_name AS city,
    orcv.district_name AS district,
    orcv.zip_code AS post_code,
    fdo.error_message,
    fdo.remark_tenant AS seller_notes,
    fdo.remark_buyer AS buyer_notes,
    fdoi.cancel_reason_desc AS cancel_reason,
    fdo.cancel_remark AS cancel_reason_note,
    oe.company_name AS logistic_code,
    oe.express_code AS tracking_no,
    fdoi.delivery_item_code AS do_item_code,
    fdoi.external_order_item_code AS channel_item_code,
    dp.product_name,
    fdoi.product_code,
    fdoi.bar_code AS barcode,
    fdoi.sku_code,
    fdoi.brand_sku_code AS external_sku_code,
    fdoi.`count` AS quantity,
    fdoi.sale_price,
    fdoi.sell_price,
    fdoi.amount,
    CASE
        WHEN fdoi.sell_price <> 0
        THEN ROUND(
            (fdoi.sale_price - fdoi.sell_price) /
            fdoi.sale_price, 2
        )
    END AS discount,
--     CASE
--         WHEN fdo.delivery_code =
--              LAG(fdo.delivery_code) OVER (
--                  ORDER BY fdo.pay_time, fdo.delivery_code
--              )
--         THEN 0
--         ELSE fdo.freight
--     END AS shipping_fee,
    op.pay_ment_type AS payment_type,
    op.pay_channel AS payment_channel
FROM base_order fdo
INNER JOIN online_store os
    ON fdo.shop_code = os.shop_code
LEFT JOIN order_receive orcv
    ON fdo.order_code = orcv.order_code
LEFT JOIN delivery_item fdoi
    ON fdo.delivery_code = fdoi.delivery_code
LEFT JOIN product_ref dp
    ON fdoi.product_code = dp.product_code
LEFT JOIN store_ref ds
    ON fdo.route_node_code = ds.store_code
LEFT JOIN order_express oe
    ON fdo.order_code = oe.order_code
   AND fdo.delivery_code = oe.sub_order_code
LEFT JOIN order_payment op
    ON fdo.order_code = op.order_code
ORDER BY 13, 2 ASC, 5 desc;