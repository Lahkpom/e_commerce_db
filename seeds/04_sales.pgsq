WITH seed (
    sale_key,
    customer_email,
    sale_status,
    payment_method,
    payment_status,
    fiscal_rejection,
    shipping_method
) AS (
    VALUES
        ('MOCK_SEED_SALE_01', 'cliente.activo@example.com', 'PENDIENTE', 'MERCADO_PAGO', 'PENDIENTE', FALSE, 'ENVIO_GBA_ZONA_SUR'),
        ('MOCK_SEED_SALE_02', 'cliente.activo@example.com', 'PREPARACION', 'TRANSFERENCIA', 'APROBADO', FALSE, 'RETIRO_LLAVALLOL'),
        ('MOCK_SEED_SALE_03', 'cliente.inactivo@example.com', 'ENVIADO', 'EFECTIVO', 'APROBADO', FALSE, 'ENVIO_GBA_GENERAL'),
        ('MOCK_SEED_SALE_04', 'cliente.activo@example.com', 'ENTREGADO', 'MERCADO_PAGO', 'APROBADO', FALSE, 'ENVIO_CORREO_NACIONAL'),
        ('MOCK_SEED_SALE_05', 'cliente.activo@example.com', 'CANCELADO', 'TRANSFERENCIA', 'RECHAZADO', FALSE, 'ENVIO_GBA_ZONA_SUR'),
        ('MOCK_SEED_SALE_06', 'cliente.inactivo@example.com', 'REEMBOLSADO', 'MERCADO_PAGO', 'REEMBOLSADO', FALSE, 'ENVIO_GBA_GENERAL'),
        ('MOCK_SEED_SALE_07', 'cliente.activo@example.com', 'AUDITORIA', 'TRANSFERENCIA', 'APROBADO', TRUE, 'RETIRO_LLAVALLOL'),
        ('MOCK_SEED_SALE_08', 'cliente.activo@example.com', 'RECLAMO_ABIERTO', 'EFECTIVO', 'REEMBOLSO_PENDIENTE', FALSE, 'ENVIO_GBA_ZONA_SUR'),
        ('MOCK_SEED_SALE_09', 'cliente.inactivo@example.com', 'CERRADO_CON_DEVOLUCION', 'MERCADO_PAGO', 'REEMBOLSADO', FALSE, 'ENVIO_CORREO_NACIONAL')
)
INSERT INTO sale (
    user_id,
    customer_name,
    customer_email,
    customer_phone,
    customer_tax_id_type,
    customer_tax_id_number,
    shipping_method,
    shipping_province,
    shipping_locality,
    shipping_postal_code,
    shipping_address,
    sale_quantity,
    sale_subtotal,
    sale_discount_amount,
    shipping_cost,
    sale_total,
    sale_shipped_at,
    sale_delivered_at,
    sale_status,
    payment_method,
    payment_status,
    fiscal_rejection,
    internal_notes,
    mp_payment_id,
    mp_preference_id,
    mp_merchant_order_id
)
SELECT
    u.user_id,
    CASE WHEN seed.customer_email = 'cliente.inactivo@example.com' THEN 'Cliente Inactivo Demo' ELSE 'Cliente Activo Demo' END,
    seed.customer_email,
    '+54 11 4000-2001',
    'DNI',
    CASE WHEN seed.customer_email = 'cliente.inactivo@example.com' THEN '32987654' ELSE '32123456' END,
    seed.shipping_method::enum_shipping_method,
    CASE WHEN seed.shipping_method = 'RETIRO_LLAVALLOL' THEN NULL ELSE 'Buenos Aires' END,
    CASE WHEN seed.shipping_method = 'RETIRO_LLAVALLOL' THEN NULL ELSE 'Llavallol' END,
    CASE
        WHEN seed.shipping_method = 'ENVIO_GBA_ZONA_SUR' THEN '1836'
        WHEN seed.shipping_method = 'ENVIO_GBA_GENERAL' THEN '1001'
        WHEN seed.shipping_method = 'ENVIO_CORREO_NACIONAL' THEN '5000'
        ELSE NULL
    END,
    CASE WHEN seed.shipping_method = 'RETIRO_LLAVALLOL' THEN NULL ELSE 'Calle Demo 123' END,
    1,
    45000.00,
    0.00,
    CASE seed.shipping_method
        WHEN 'RETIRO_LLAVALLOL' THEN 0.00
        WHEN 'ENVIO_GBA_ZONA_SUR' THEN 3000.00
        WHEN 'ENVIO_GBA_GENERAL' THEN 6000.00
        ELSE 10000.00
    END,
    45000.00 + CASE seed.shipping_method
        WHEN 'RETIRO_LLAVALLOL' THEN 0.00
        WHEN 'ENVIO_GBA_ZONA_SUR' THEN 3000.00
        WHEN 'ENVIO_GBA_GENERAL' THEN 6000.00
        ELSE 10000.00
    END,
    CASE
        WHEN seed.sale_status IN ('ENVIADO', 'ENTREGADO', 'REEMBOLSADO', 'RECLAMO_ABIERTO', 'CERRADO_CON_DEVOLUCION')
        THEN NOW() - INTERVAL '3 days'
        ELSE NULL
    END,
    CASE
        WHEN seed.sale_status IN ('ENTREGADO', 'REEMBOLSADO', 'RECLAMO_ABIERTO', 'CERRADO_CON_DEVOLUCION')
        THEN NOW() - INTERVAL '1 day'
        ELSE NULL
    END,
    seed.sale_status::enum_sale_status,
    seed.payment_method::enum_payment_method,
    seed.payment_status::enum_payment_status,
    seed.fiscal_rejection,
    seed.sale_key,
    CASE WHEN seed.payment_method = 'MERCADO_PAGO' THEN 'MOCK-PAY-' || RIGHT(seed.sale_key, 2) ELSE NULL END,
    CASE WHEN seed.payment_method = 'MERCADO_PAGO' THEN 'MOCK-PREF-' || RIGHT(seed.sale_key, 2) ELSE NULL END,
    CASE WHEN seed.payment_method = 'MERCADO_PAGO' THEN 'MOCK-ORDER-' || RIGHT(seed.sale_key, 2) ELSE NULL END
FROM seed
JOIN users u ON u.user_email = seed.customer_email;

INSERT INTO sale_item (
    sale_id,
    variant_id,
    product_name,
    product_desc,
    variant_desc,
    variant_sku,
    variant_size,
    color_name,
    image_url,
    unit_price,
    quantity,
    subtotal
)
SELECT
    s.sale_id,
    v.variant_id,
    p.product_name,
    p.product_short_desc,
    v.variant_desc,
    v.variant_sku,
    v.variant_size,
    c.color_name,
    COALESCE(i.image_url, 'https://images.example.com/mock/zapatilla-urbana-mujer-negra-frente.jpg'),
    v.variant_price,
    1,
    v.variant_price
FROM sale s
JOIN variant v ON v.variant_sku = 'MOCK-MUJ-NEG-35'
JOIN product p ON p.product_id = v.product_id
JOIN color c ON c.color_id = v.color_id
LEFT JOIN image i ON i.product_id = p.product_id AND i.color_id = c.color_id AND i.is_primary = TRUE
WHERE s.internal_notes LIKE 'MOCK_SEED_SALE_%';
