WITH seed (
    sale_key,
    return_marker,
    receipt_type,
    afip_cbte_tipo,
    receipt_number,
    cae,
    pdf_storage_path
) AS (
    VALUES
        ('MOCK_SEED_SALE_04', NULL, 'FACTURA_C', 11, 900001, '00000000000001', 'mock/2026/factura-c-000900001.pdf'),
        ('MOCK_SEED_SALE_04', NULL, 'NOTA_DEBITO_C', 12, 900002, '00000000000002', 'mock/2026/nota-debito-c-000900002.pdf'),
        ('MOCK_SEED_SALE_09', 'MOCK_SEED_RETURN_04', 'NOTA_CREDITO_C', 13, 900003, '00000000000003', 'mock/2026/nota-credito-c-000900003.pdf')
)
INSERT INTO fiscal_receipt (
    sale_id,
    return_id,
    receipt_type,
    afip_cbte_tipo,
    point_of_sale,
    receipt_number,
    cae,
    cae_due_date,
    issue_date,
    doc_type,
    doc_number,
    customer_name,
    total_amount,
    net_amount,
    qr_payload,
    pdf_storage_path,
    created_by
)
SELECT
    s.sale_id,
    r.return_id,
    seed.receipt_type::fiscal_receipt_type,
    seed.afip_cbte_tipo,
    1,
    seed.receipt_number,
    seed.cae,
    DATE '2027-01-08',
    DATE '2026-12-29',
    96,
    CASE WHEN s.customer_email = 'cliente.inactivo@example.com' THEN '32987654' ELSE '32123456' END,
    s.customer_name,
    s.sale_total,
    s.sale_total,
    'https://example.com/mock/arca/qr/' || seed.receipt_number::text,
    seed.pdf_storage_path,
    operator.user_id
FROM seed
JOIN sale s ON s.internal_notes = seed.sale_key
LEFT JOIN sale_return r ON r.customer_notes LIKE seed.return_marker || ':%'
JOIN users operator ON operator.user_email = 'operador@example.com';
