INSERT INTO shipping_zone (
    shipping_method,
    zone_name,
    description,
    postal_codes,
    base_cost,
    estimated_days
) VALUES
(
    'RETIRO_LLAVALLOL',
    'Retiro en Estación Llavallol',
    'Punto de retiro coordinado con el cliente.',
    '[]'::jsonb,
    0.00,
    'En el día (a coordinar por WhatsApp)'
),
(
    'ENVIO_GBA_ZONA_SUR',
    'Envío a domicilio - GBA Zona Sur',
    'Cobertura de localidades de la zona sur del Gran Buenos Aires.',
    '["1836", "1832", "1834", "1828", "1839", "1846", "1852", "1845", "1847", "1849", "1854", "1856", "1842", "1838", "1841", "1804", "1806", "1824", "1826", "1822", "1870", "1872", "1875", "1876", "1878", "1882", "1884", "1888"]'::jsonb,
    3000.00,
    '1 a 2 días hábiles'
),
(
    'ENVIO_GBA_GENERAL',
    'Envío a domicilio - CABA y GBA Norte/Oeste',
    'CABA y localidades seleccionadas de GBA Norte y Oeste.',
    (
        SELECT jsonb_agg(to_char(postal_code, 'FM0000') ORDER BY postal_code)
        FROM generate_series(1000, 1499) AS codes(postal_code)
    ) || '["1704", "1706", "1708", "1712", "1714", "1722", "1744", "1754", "1702", "1678", "1686", "1638", "1636", "1640", "1642", "1609", "1646", "1648", "1650", "1653", "1613", "1615", "1667", "1629", "1625"]'::jsonb,
    6000.00,
    '2 a 4 días hábiles'
),
(
    'ENVIO_CORREO_NACIONAL',
    'Envío Nacional por Correo',
    'Despacho a sucursal o domicilio en el resto del país.',
    '[]'::jsonb,
    10000.00,
    '3 a 7 días hábiles'
);
