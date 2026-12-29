INSERT INTO color (color_name, color_desc, color_code) VALUES
    ('Negro', 'black', '#000000'),
    ('Rosa', 'pink', '#FFC0CB'),
    ('Beige', 'beige', '#F5F5DC'),
    ('Blanco', 'white', '#FFFFFF'),
    ('Fuxia', 'fuchsia', '#FF00FF'),
    ('Marrón', 'brown', '#A52A2A'),
    ('Camel', 'camel', '#C19A6B'),
    ('Azul', 'blue', '#0000FF'),
    ('Suela', 'saddlebrown', '#8B4513'),
    ('Verde', 'green', '#008000'),
    ('Amarillo', 'yellow', '#FFFF00'),
    ('Naranja', 'orange', '#FFA500'),
    ('Violeta', 'violet', '#EE82EE'),
    ('Lila', 'lilac', '#C8A2C8'),
    ('Gris', 'gray', '#808080'),
    ('Rojo', 'red', '#FF0000'),
    ('Celeste', 'light blue', '#87CEEB'),
    ('Verde Oliva', 'olive', '#808000');

INSERT INTO product (
    product_category,
    target_gender,
    product_name,
    product_short_desc,
    product_long_desc,
    row_status
) VALUES
    ('CALZADO', 'NINIAS', 'Zapatilla infantil Rosa', 'Zapatilla liviana para niñas.', 'Calzado infantil cómodo para uso diario.', 'ACTIVE'),
    ('CALZADO', 'NINIOS', 'Zapatilla infantil Azul', 'Zapatilla resistente para niños.', 'Calzado infantil con suela flexible y ajuste con cordones.', 'ACTIVE'),
    ('CALZADO', 'HOMBRES', 'Bota urbana Hombre', 'Bota urbana de uso diario.', 'Bota de cuero sintético con suela antideslizante.', 'ACTIVE'),
    ('CALZADO', 'MUJERES', 'Zapatilla urbana Mujer', 'Zapatilla urbana cómoda.', 'Zapatilla de perfil clásico para combinar todos los días.', 'ACTIVE'),
    ('CALZADO', 'UNISEX', 'Zapatilla clásica Unisex', 'Modelo clásico para toda la familia.', 'Zapatilla versátil con capellada textil y suela de goma.', 'ACTIVE'),
    ('CALZADO', 'MUJERES', 'Sandalia de temporada Mujer', 'Sandalia cómoda de temporada.', 'Sandalia de calce simple con plantilla acolchada.', 'INACTIVE'),
    ('CALZADO', 'NINIOS', 'Modelo discontinuado Demo', 'Producto discontinuado para pruebas.', 'Producto de ejemplo con baja lógica definitiva.', 'DELETED');

INSERT INTO variant (
    product_id,
    color_id,
    variant_size,
    variant_desc,
    variant_sku,
    variant_price,
    variant_stock
)
SELECT
    p.product_id,
    c.color_id,
    seed.variant_size,
    seed.variant_desc,
    seed.variant_sku,
    seed.variant_price,
    seed.variant_stock
FROM (
    VALUES
        ('Zapatilla infantil Rosa', 'Negro', 'T_18'::enum_numeric_size, 'Infantil negro talle 18', 'MOCK-INF-NEG-18', 18000.00, 0),
        ('Zapatilla infantil Rosa', 'Rosa', 'T_19', 'Infantil rosa talle 19', 'MOCK-INF-ROS-19', 18500.00, 2),
        ('Zapatilla infantil Rosa', 'Beige', 'T_20', 'Infantil beige talle 20', 'MOCK-INF-BEI-20', 19000.00, 75),
        ('Zapatilla infantil Rosa', 'Blanco', 'T_21', 'Infantil blanco talle 21', 'MOCK-INF-BLA-21', 19500.00, 1),
        ('Zapatilla infantil Azul', 'Negro', 'T_22', 'Infantil negro talle 22', 'MOCK-INF-NEG-22', 20000.00, 0),
        ('Zapatilla infantil Azul', 'Azul', 'T_23', 'Infantil azul talle 23', 'MOCK-INF-AZU-23', 20500.00, 42),
        ('Zapatilla infantil Azul', 'Rojo', 'T_24', 'Infantil rojo talle 24', 'MOCK-INF-ROJ-24', 21000.00, 3),
        ('Zapatilla infantil Rosa', 'Verde', 'T_25', 'Infantil verde talle 25', 'MOCK-INF-VER-25', 21500.00, 0),
        ('Zapatilla infantil Azul', 'Camel', 'T_26', 'Infantil camel talle 26', 'MOCK-INF-CAM-26', 22000.00, 96),
        ('Zapatilla urbana Mujer', 'Negro', 'T_35', 'Urbana mujer negra talle 35', 'MOCK-MUJ-NEG-35', 45000.00, 30),
        ('Zapatilla urbana Mujer', 'Blanco', 'T_36', 'Urbana mujer blanca talle 36', 'MOCK-MUJ-BLA-36', 45500.00, 1),
        ('Zapatilla urbana Mujer', 'Beige', 'T_37', 'Urbana mujer beige talle 37', 'MOCK-MUJ-BEI-37', 46000.00, 0),
        ('Zapatilla urbana Mujer', 'Celeste', 'T_38', 'Urbana mujer celeste talle 38', 'MOCK-MUJ-CEL-38', 46500.00, 18),
        ('Bota urbana Hombre', 'Negro', 'T_39', 'Bota hombre negra talle 39', 'MOCK-HOM-NEG-39', 52000.00, 4),
        ('Bota urbana Hombre', 'Marrón', 'T_40', 'Bota hombre marrón talle 40', 'MOCK-HOM-MAR-40', 53000.00, 65),
        ('Bota urbana Hombre', 'Suela', 'T_41', 'Bota hombre suela talle 41', 'MOCK-HOM-SUE-41', 54000.00, 0),
        ('Bota urbana Hombre', 'Gris', 'T_42', 'Bota hombre gris talle 42', 'MOCK-HOM-GRI-42', 55000.00, 11),
        ('Zapatilla clásica Unisex', 'Negro', 'T_35_36', 'Clásica unisex negro talle 35/36', 'MOCK-UNI-NEG-3536', 39000.00, 100),
        ('Zapatilla clásica Unisex', 'Blanco', 'T_37_38', 'Clásica unisex blanco talle 37/38', 'MOCK-UNI-BLA-3738', 39500.00, 0),
        ('Zapatilla clásica Unisex', 'Verde', 'T_39_40', 'Clásica unisex verde talle 39/40', 'MOCK-UNI-VER-3940', 40000.00, 2),
        ('Zapatilla clásica Unisex', 'Lila', 'T_41_42', 'Clásica unisex lila talle 41/42', 'MOCK-UNI-LIL-4142', 40500.00, 31),
        ('Bota urbana Hombre', 'Camel', 'T_43_44', 'Bota hombre camel talle 43/44', 'MOCK-HOM-CAM-4344', 57000.00, 0),
        ('Bota urbana Hombre', 'Marrón', 'T_45_46', 'Bota hombre marrón talle 45/46', 'MOCK-HOM-MAR-4546', 58000.00, 8)
) AS seed(product_name, color_name, variant_size, variant_desc, variant_sku, variant_price, variant_stock)
JOIN product p ON p.product_name = seed.product_name
JOIN color c ON c.color_name = seed.color_name;

INSERT INTO image (product_id, color_id, image_url, is_primary)
SELECT p.product_id, c.color_id, seed.image_url, seed.is_primary
FROM (
    VALUES
        ('Zapatilla urbana Mujer', 'Negro', 'https://images.example.com/mock/zapatilla-urbana-mujer-negra-frente.jpg', TRUE),
        ('Zapatilla urbana Mujer', 'Negro', 'https://images.example.com/mock/zapatilla-urbana-mujer-negra-lateral.jpg', FALSE),
        ('Bota urbana Hombre', 'Marrón', 'https://images.example.com/mock/bota-urbana-hombre-marron-frente.jpg', TRUE),
        ('Zapatilla infantil Rosa', 'Rosa', 'https://images.example.com/mock/zapatilla-infantil-rosa-frente.jpg', TRUE),
        ('Zapatilla clásica Unisex', 'Blanco', 'https://images.example.com/mock/zapatilla-clasica-unisex-blanca-frente.jpg', TRUE)
) AS seed(product_name, color_name, image_url, is_primary)
JOIN product p ON p.product_name = seed.product_name
JOIN color c ON c.color_name = seed.color_name;
