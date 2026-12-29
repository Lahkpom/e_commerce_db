\set ON_ERROR_STOP on

CREATE EXTENSION IF NOT EXISTS pgcrypto;

\ir enums/enum_category.pgsql
\ir enums/enum_numeric_size.pgsql
\ir enums/enum_payment_method.pgsql
\ir enums/enum_payment_status.pgsql
\ir enums/enum_return_reason.pgsql
\ir enums/enum_return_resolution.pgsql
\ir enums/enum_return_status.pgsql
\ir enums/enum_row_status.pgsql
\ir enums/enum_sale_status.pgsql
\ir enums/enum_shipping_method.pgsql
\ir enums/enum_target_gender.pgsql
\ir enums/enum_user_role.pgsql
\ir enums/fiscal_receipt_type.pgsql
\ir enums/tax_id_type.pgsql

\ir functions/update_updated_at_column.pgsql

\ir tables/user/users.pgsql
\ir tables/user/users_jn.pgsql
\ir tables/user/user_session.pgsql
\ir tables/user/user_security_tokens.pgsql
\ir tables/user/user_login_log.pgsql
\ir tables/user/purge_expired_sessions_and_logs.pgsql

\ir tables/product/color.pgsql
\ir tables/product/product.pgsql
\ir tables/product/variant.pgsql
\ir tables/product/image.pgsql

\ir tables/sale/shipping_zone.pgsql
\ir tables/sale/sale.pgsql
\ir tables/sale/sale_jn.pgsql
\ir tables/sale/sale_item.pgsql
\ir tables/sale/cart_item.pgsql
\ir tables/sale/sale_return.pgsql
\ir tables/sale/sale_return_jn.pgsql
\ir tables/sale/sale_return_item.pgsql
\ir tables/sale/fiscal_receipt.pgsql

\ir views/public/product/v_public_product_catalog.pgsql
\ir views/public/variant/v_public_product_variants.pgsql
