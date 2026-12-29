WITH seed (
    return_marker,
    sale_key,
    return_reason,
    return_resolution,
    return_status,
    customer_notes
) AS (
    VALUES
        ('MOCK_SEED_RETURN_01', 'MOCK_SEED_SALE_04', 'ARREPENTIMIENTO_LEGAL', 'REEMBOLSO_DINERO', 'SOLICITADA', 'El cliente solicita ejercer el derecho de arrepentimiento dentro del plazo.'),
        ('MOCK_SEED_RETURN_02', 'MOCK_SEED_SALE_03', 'CAMBIO_TALLE', 'CAMBIO_PRODUCTO', 'EN_TRANSITO', 'El talle recibido no coincide con el calce esperado; el paquete fue despachado.'),
        ('MOCK_SEED_RETURN_03', 'MOCK_SEED_SALE_08', 'DEFECTO_FABRICACION', 'CREDITO_TIENDA', 'RECIBIDO_EN_CONTROL', 'Se reporta una falla de pegado y el artículo está en revisión.'),
        ('MOCK_SEED_RETURN_04', 'MOCK_SEED_SALE_09', 'ARREPENTIMIENTO_LEGAL', 'REEMBOLSO_DINERO', 'APROBADA', 'Devolución recibida y aprobada para reintegro.'),
        ('MOCK_SEED_RETURN_05', 'MOCK_SEED_SALE_07', 'DEFECTO_FABRICACION', 'CREDITO_TIENDA', 'RECHAZADA', 'La inspección no encontró una falla de fabricación; se observó desgaste por uso.'),
        ('MOCK_SEED_RETURN_06', 'MOCK_SEED_SALE_02', 'CAMBIO_TALLE', 'CAMBIO_PRODUCTO', 'CANCELADA', 'El cliente canceló la solicitud antes de despachar el artículo.')
)
INSERT INTO sale_return (
    sale_id,
    return_reason,
    return_resolution,
    return_status,
    shipping_covered_by_store,
    return_shipping_guide,
    refund_amount,
    customer_notes,
    inspection_notes,
    inspection_evidence_path,
    inspected_by,
    inspected_at,
    closed_at
)
SELECT
    s.sale_id,
    seed.return_reason::enum_return_reason,
    seed.return_resolution::enum_return_resolution,
    seed.return_status::enum_return_status,
    seed.return_reason = 'ARREPENTIMIENTO_LEGAL',
    CASE
        WHEN seed.return_status IN ('EN_TRANSITO', 'RECIBIDO_EN_CONTROL', 'APROBADA', 'RECHAZADA')
        THEN 'MOCK-RETURN-GUIDE-' || RIGHT(seed.return_marker, 2)
        ELSE NULL
    END,
    CASE WHEN seed.return_status = 'APROBADA' THEN s.sale_total ELSE 0.00 END,
    seed.return_marker || ': ' || seed.customer_notes,
    CASE
        WHEN seed.return_status = 'APROBADA' THEN 'Producto recibido en condiciones aptas.'
        WHEN seed.return_status = 'RECHAZADA' THEN 'Se constató desgaste por uso y no una falla de fabricación.'
        WHEN seed.return_status = 'RECIBIDO_EN_CONTROL' THEN 'Recepción confirmada; inspección pendiente.'
        ELSE NULL
    END,
    CASE
        WHEN seed.return_status = 'RECHAZADA' THEN 'mock/returns/evidence/return-05.jpg'
        ELSE NULL
    END,
    CASE
        WHEN seed.return_status IN ('RECIBIDO_EN_CONTROL', 'APROBADA', 'RECHAZADA')
        THEN operator.user_id
        ELSE NULL
    END,
    CASE
        WHEN seed.return_status IN ('RECIBIDO_EN_CONTROL', 'APROBADA', 'RECHAZADA')
        THEN NOW() - INTERVAL '1 day'
        ELSE NULL
    END,
    CASE
        WHEN seed.return_status IN ('APROBADA', 'RECHAZADA', 'CANCELADA')
        THEN NOW()
        ELSE NULL
    END
FROM seed
JOIN sale s ON s.internal_notes = seed.sale_key
CROSS JOIN users operator
WHERE operator.user_email = 'operador@example.com';

INSERT INTO sale_return_item (
    return_id,
    sale_item_id,
    quantity,
    restock_approved,
    rejection_reason
)
SELECT
    r.return_id,
    si.sale_item_id,
    1,
    CASE
        WHEN r.return_status = 'APROBADA' THEN TRUE
        WHEN r.return_status = 'RECHAZADA' THEN FALSE
        ELSE NULL
    END,
    CASE
        WHEN r.return_status = 'RECHAZADA' THEN 'Desgaste visible por uso.'
        ELSE NULL
    END
FROM sale_return r
JOIN sale_item si ON si.sale_id = r.sale_id
WHERE r.customer_notes LIKE 'MOCK_SEED_RETURN_%:%';
