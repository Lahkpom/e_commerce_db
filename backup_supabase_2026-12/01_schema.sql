--
-- PostgreSQL database dump
--

\restrict 9hIbzYJzqjBL0zIqSJdoxRnafplc2eX6o1nlvYOxWQ0hvWv7afQkNSTTmQNKpfE

-- Dumped from database version 17.11
-- Dumped by pg_dump version 18.6 (Ubuntu 18.6-0ubuntu0.26.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: enum_category; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_category AS ENUM (
    'CALZADO'
);


--
-- Name: enum_numeric_size; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_numeric_size AS ENUM (
    'T_18',
    'T_19',
    'T_20',
    'T_21',
    'T_22',
    'T_23',
    'T_24',
    'T_25',
    'T_26',
    'T_35',
    'T_36',
    'T_37',
    'T_38',
    'T_39',
    'T_40',
    'T_41',
    'T_42',
    'T_35_36',
    'T_37_38',
    'T_39_40',
    'T_41_42',
    'T_43_44',
    'T_45_46'
);


--
-- Name: enum_payment_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_payment_method AS ENUM (
    'MERCADO_PAGO',
    'TRANSFERENCIA',
    'EFECTIVO'
);


--
-- Name: enum_payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_payment_status AS ENUM (
    'PENDIENTE',
    'APROBADO',
    'RECHAZADO',
    'REEMBOLSO_PENDIENTE',
    'REEMBOLSADO'
);


--
-- Name: enum_return_reason; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_return_reason AS ENUM (
    'ARREPENTIMIENTO_LEGAL',
    'CAMBIO_TALLE',
    'DEFECTO_FABRICACION'
);


--
-- Name: enum_return_resolution; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_return_resolution AS ENUM (
    'REEMBOLSO_DINERO',
    'CAMBIO_PRODUCTO',
    'CREDITO_TIENDA'
);


--
-- Name: enum_return_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_return_status AS ENUM (
    'SOLICITADA',
    'EN_TRANSITO',
    'RECIBIDO_EN_CONTROL',
    'APROBADA',
    'RECHAZADA',
    'CANCELADA'
);


--
-- Name: enum_row_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_row_status AS ENUM (
    'ACTIVE',
    'INACTIVE',
    'DELETED'
);


--
-- Name: enum_sale_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_sale_status AS ENUM (
    'PENDIENTE',
    'PREPARACION',
    'ENVIADO',
    'ENTREGADO',
    'CANCELADO',
    'REEMBOLSADO',
    'AUDITORIA',
    'RECLAMO_ABIERTO',
    'CERRADO_CON_DEVOLUCION'
);


--
-- Name: enum_shipping_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_shipping_method AS ENUM (
    'RETIRO_LLAVALLOL',
    'ENVIO_GBA_ZONA_SUR',
    'ENVIO_GBA_GENERAL',
    'ENVIO_CORREO_NACIONAL'
);


--
-- Name: enum_target_gender; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_target_gender AS ENUM (
    'NINIAS',
    'NINIOS',
    'HOMBRES',
    'MUJERES',
    'UNISEX'
);


--
-- Name: enum_user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.enum_user_role AS ENUM (
    'ADMIN',
    'OPERATOR',
    'WHOLESALER',
    'CUSTOMER'
);


--
-- Name: TYPE enum_user_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TYPE public.enum_user_role IS 'Roles de usuario para control de acceso al sistema:
- ADMIN: Administrador con acceso total al sistema. Puede gestionar todos los aspectos del ecommerce y crear operadores.
- OPERATOR: Operador que puede gestionar productos, ventas y crear usuarios mayoristas. Solo puede ser creado por administradores.
- WHOLESALER: Cliente mayorista con descuentos especiales. Solo puede ser creado por operadores.
- CUSTOMER: Cliente regular que puede comprar productos y ver su historial de compras.';


--
-- Name: fiscal_receipt_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.fiscal_receipt_type AS ENUM (
    'FACTURA_C',
    'NOTA_DEBITO_C',
    'NOTA_CREDITO_C'
);


--
-- Name: tax_id_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.tax_id_type AS ENUM (
    'DNI',
    'CUIL',
    'CUIT',
    'PASAPORTE'
);


--
-- Name: purge_expired_sessions_and_logs(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.purge_expired_sessions_and_logs(p_session_days integer DEFAULT 30, p_log_days integer DEFAULT 90) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
BEGIN
    -- Borrar sesiones revocadas o vencidas hace más de X días
    DELETE FROM user_session
    WHERE (is_revoked = TRUE OR expires_at < NOW())
        AND created_at < NOW() - (p_session_days || ' days')::INTERVAL;

    -- Borrar logs de inicio de sesión antiguos
    DELETE FROM user_login_log
    WHERE created_at < NOW() - (p_log_days || ' days')::INTERVAL;
END;
$$;


--
-- Name: trg_fn_audit_sale(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_audit_sale() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
DECLARE
    v_changed_by VARCHAR(255);
BEGIN
    v_changed_by := NULLIF(current_setting('app.current_user', true), '');
    IF v_changed_by IS NULL THEN
        v_changed_by := SESSION_USER;
    END IF;

    INSERT INTO sale_jn (
        jn_operation,
        jn_timestamp,
        jn_changed_by,
        sale_id,
        user_id,
        tracking_token,
        customer_name,
        customer_email,
        customer_phone,
        customer_tax_id_type,
        customer_tax_id_number,
        customer_notes,
        shipping_method,
        shipping_province,
        shipping_locality,
        shipping_postal_code,
        shipping_address,
        internal_notes,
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
        mp_payment_id,
        mp_preference_id,
        mp_merchant_order_id,
        created_at,
        updated_at,
        updated_by
    ) VALUES (
        TG_OP,
        NOW(),
        v_changed_by,
        OLD.sale_id,
        OLD.user_id,
        OLD.tracking_token,
        OLD.customer_name,
        OLD.customer_email,
        OLD.customer_phone,
        OLD.customer_tax_id_type,
        OLD.customer_tax_id_number,
        OLD.customer_notes,
        OLD.shipping_method,
        OLD.shipping_province,
        OLD.shipping_locality,
        OLD.shipping_postal_code,
        OLD.shipping_address,
        OLD.internal_notes,
        OLD.sale_quantity,
        OLD.sale_subtotal,
        OLD.sale_discount_amount,
        OLD.shipping_cost,
        OLD.sale_total,
        OLD.sale_shipped_at,
        OLD.sale_delivered_at,
        OLD.sale_status,
        OLD.payment_method,
        OLD.payment_status,
        OLD.fiscal_rejection,
        OLD.mp_payment_id,
        OLD.mp_preference_id,
        OLD.mp_merchant_order_id,
        OLD.created_at,
        OLD.updated_at,
        OLD.updated_by
    );

    IF      TG_OP = 'UPDATE' THEN RETURN NEW;
    ELSIF   TG_OP = 'DELETE' THEN RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: trg_fn_audit_sale_return(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_audit_sale_return() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
DECLARE
    v_changed_by VARCHAR(255);
BEGIN
    -- Intenta capturar el usuario de la aplicación inyectado en el contexto transaccional
    v_changed_by := NULLIF(current_setting('app.current_user', true), '');
    IF v_changed_by IS NULL THEN
        v_changed_by := SESSION_USER;
    END IF;

    INSERT INTO sale_return_jn (
        jn_operation,
        jn_timestamp,
        jn_changed_by,
        return_id,
        sale_id,
        tracking_token,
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
        created_at,
        updated_at,
        closed_at
    ) VALUES (
        TG_OP,
        NOW(),
        v_changed_by,
        OLD.return_id,
        OLD.sale_id,
        OLD.tracking_token,
        OLD.return_reason,
        OLD.return_resolution,
        OLD.return_status,
        OLD.shipping_covered_by_store,
        OLD.return_shipping_guide,
        OLD.refund_amount,
        OLD.customer_notes,
        OLD.inspection_notes,
        OLD.inspection_evidence_path,
        OLD.inspected_by,
        OLD.inspected_at,
        OLD.created_at,
        OLD.updated_at,
        OLD.closed_at
    );

    IF TG_OP = 'UPDATE' THEN
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: trg_fn_audit_users(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_audit_users() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
DECLARE
    v_changed_by VARCHAR(255);
BEGIN
    v_changed_by := NULLIF(current_setting('app.current_user', true), '');
    IF v_changed_by IS NULL THEN
        v_changed_by := SESSION_USER;
    END IF;

    INSERT INTO users_jn (
        jn_operation, 
        jn_timestamp,
        jn_changed_by,
        user_id, 
        user_role, 
        user_password, 
        user_name, 
        user_email,
        user_phone, 
        company_name,
        tax_id_type,
        tax_id_number,
        is_email_verified, 
        failed_login_attempts,
        locked_until, 
        last_login_at, 
        password_expires_at,
        must_change_password,
        row_status,
        created_at, 
        updated_at
    ) VALUES (
        TG_OP, 
        NOW(),
        v_changed_by,
        OLD.user_id, 
        OLD.user_role, 
        OLD.user_password, 
        OLD.user_name, 
        OLD.user_email,
        OLD.user_phone, 
        OLD.company_name, 
        OLD.tax_id_type,
        OLD.tax_id_number,
        OLD.is_email_verified, 
        OLD.failed_login_attempts,
        OLD.locked_until, 
        OLD.last_login_at, 
        OLD.password_expires_at,
        OLD.must_change_password,
        OLD.row_status,
        OLD.created_at, 
        OLD.updated_at
    );

    IF      TG_OP = 'UPDATE' THEN RETURN NEW;
    ELSIF   TG_OP = 'DELETE' THEN RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: trg_fn_update_user_last_login(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_update_user_last_login() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
BEGIN
    IF 
        NEW.is_success  = TRUE 
        AND NEW.user_id IS NOT NULL 
    THEN
        UPDATE 
            users
        SET 
            last_login_at           = NEW.created_at,
            failed_login_attempts   = 0,
            locked_until            = NULL
        WHERE 
            user_id = NEW.user_id;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: cart_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_item (
    user_id uuid NOT NULL,
    variant_id bigint NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT cart_item_quantity_check CHECK (((quantity > 0) AND (quantity <= 10000)))
);


--
-- Name: TABLE cart_item; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.cart_item IS 'Items del carrito de compras para usuarios autenticados. Persistencia con borrado físico.';


--
-- Name: COLUMN cart_item.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cart_item.user_id IS 'Usuario propietario del item del carrito.';


--
-- Name: COLUMN cart_item.variant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.cart_item.variant_id IS 'Variante del producto en el carrito';


--
-- Name: color; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.color (
    color_id bigint NOT NULL,
    color_name character varying(50) NOT NULL,
    color_desc text NOT NULL,
    color_code character varying(7) NOT NULL,
    row_status public.enum_row_status DEFAULT 'ACTIVE'::public.enum_row_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT color_color_code_check CHECK (((color_code)::text ~* '^#[A-Fa-f0-9]{6}$'::text))
);


--
-- Name: TABLE color; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.color IS 'Tabla para almacenar los colores en código HEX';


--
-- Name: COLUMN color.color_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.color.color_name IS 'Nombre del color';


--
-- Name: COLUMN color.color_desc; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.color.color_desc IS 'Si quiere agregar alguna descripción llamativa';


--
-- Name: COLUMN color.color_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.color.color_code IS 'El color_code se debe guardar en hexadecimal y en mayúsculas. Solo puede ser en su versión de 6 caracteres';


--
-- Name: color_color_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.color ALTER COLUMN color_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.color_color_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: fiscal_receipt; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fiscal_receipt (
    fiscal_receipt_id uuid DEFAULT gen_random_uuid() NOT NULL,
    sale_id uuid NOT NULL,
    return_id uuid,
    receipt_type public.fiscal_receipt_type NOT NULL,
    afip_cbte_tipo integer NOT NULL,
    point_of_sale integer NOT NULL,
    receipt_number bigint NOT NULL,
    cae character varying(14) NOT NULL,
    cae_due_date date NOT NULL,
    issue_date date NOT NULL,
    doc_type integer NOT NULL,
    doc_number character varying(20) NOT NULL,
    customer_name character varying(255) NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    net_amount numeric(12,2) NOT NULL,
    qr_payload text NOT NULL,
    pdf_storage_path character varying(500),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_by uuid
);


--
-- Name: image; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.image (
    image_id bigint NOT NULL,
    product_id uuid NOT NULL,
    color_id bigint NOT NULL,
    image_url text NOT NULL,
    is_primary boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


--
-- Name: TABLE image; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.image IS 'Imágenes compartidas por todos los talles de un mismo producto y color.';


--
-- Name: COLUMN image.product_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.image.product_id IS 'Producto al que pertenece la galería.';


--
-- Name: COLUMN image.color_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.image.color_id IS 'Color específico del producto al que corresponden las fotografías.';


--
-- Name: COLUMN image.is_primary; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.image.is_primary IS 'Portada principal del color en el catálogo. Máximo una por producto y color.';


--
-- Name: image_image_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.image ALTER COLUMN image_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.image_image_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product (
    product_id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_category public.enum_category NOT NULL,
    target_gender public.enum_target_gender NOT NULL,
    product_name character varying(255) NOT NULL,
    product_short_desc character varying(255) NOT NULL,
    product_long_desc text NOT NULL,
    row_status public.enum_row_status DEFAULT 'ACTIVE'::public.enum_row_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


--
-- Name: TABLE product; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.product IS 'Catálogo de productos del ecommerce por categoría y género objetivo.';


--
-- Name: COLUMN product.target_gender; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product.target_gender IS 'Género al que apunta el producto (NINIAS, NINIOS, HOMBRES, MUJERES, UNISEX).';


--
-- Name: COLUMN product.product_short_desc; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product.product_short_desc IS 'Descripción breve para tarjetas del catálogo.';


--
-- Name: COLUMN product.product_long_desc; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.product.product_long_desc IS 'Descripción completa para la vista de detalle del producto.';


--
-- Name: sale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale (
    sale_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    tracking_token uuid DEFAULT gen_random_uuid() NOT NULL,
    customer_name character varying(255) NOT NULL,
    customer_email character varying(255) NOT NULL,
    customer_phone character varying(50) NOT NULL,
    customer_tax_id_type public.tax_id_type,
    customer_tax_id_number character varying(20),
    customer_notes text,
    shipping_method public.enum_shipping_method NOT NULL,
    shipping_province character varying(100),
    shipping_locality character varying(150),
    shipping_postal_code character varying(10),
    shipping_address text,
    sale_quantity integer NOT NULL,
    sale_subtotal numeric(12,2) NOT NULL,
    sale_discount_amount numeric(12,2) DEFAULT 0.00 NOT NULL,
    shipping_cost numeric(12,2) DEFAULT 0.00 NOT NULL,
    sale_total numeric(12,2) NOT NULL,
    sale_shipped_at timestamp with time zone,
    sale_delivered_at timestamp with time zone,
    sale_status public.enum_sale_status DEFAULT 'PENDIENTE'::public.enum_sale_status NOT NULL,
    payment_method public.enum_payment_method NOT NULL,
    payment_status public.enum_payment_status DEFAULT 'PENDIENTE'::public.enum_payment_status NOT NULL,
    fiscal_rejection boolean DEFAULT false NOT NULL,
    internal_notes text,
    mp_payment_id character varying(100),
    mp_preference_id character varying(100),
    mp_merchant_order_id character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    updated_by uuid,
    CONSTRAINT sale_check CHECK (((sale_total = ((sale_subtotal - sale_discount_amount) + shipping_cost)) AND (sale_total > (0)::numeric))),
    CONSTRAINT sale_sale_discount_amount_check CHECK ((sale_discount_amount >= (0)::numeric)),
    CONSTRAINT sale_sale_quantity_check CHECK ((sale_quantity > 0)),
    CONSTRAINT sale_sale_subtotal_check CHECK ((sale_subtotal > (0)::numeric)),
    CONSTRAINT sale_shipping_cost_check CHECK ((shipping_cost >= (0)::numeric))
);


--
-- Name: TABLE sale; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale IS 'Cabecera consolidada de órdenes de compra con snapshot financiero y logístico.';


--
-- Name: COLUMN sale.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.user_id IS 'Usuario registrado propietario de la orden. Queda en NULL si la compra fue como invitado.';


--
-- Name: COLUMN sale.tracking_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.tracking_token IS 'Token criptográfico único utilizado para el acceso público seguro (magic link) al estado del pedido sin autenticación.';


--
-- Name: COLUMN sale.customer_notes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.customer_notes IS 'Observaciones o aclaraciones cargadas directamente por el cliente durante el checkout.';


--
-- Name: COLUMN sale.shipping_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_method IS 'Método de envío o retiro seleccionado para la compra.';


--
-- Name: COLUMN sale.shipping_province; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_province IS 'Provincia de destino del envío.';


--
-- Name: COLUMN sale.shipping_locality; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_locality IS 'Localidad de destino del envío.';


--
-- Name: COLUMN sale.shipping_postal_code; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_postal_code IS 'Código postal de destino del envío.';


--
-- Name: COLUMN sale.shipping_address; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_address IS 'Dirección completa y normalizada de entrega (calle, número, piso, localidad, CP). NULL cuando se retira en Llavallol.';


--
-- Name: COLUMN sale.sale_quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_quantity IS 'Cantidad total acumulada de unidades de producto que contiene la compra.';


--
-- Name: COLUMN sale.sale_subtotal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_subtotal IS 'Monto acumulado bruto en moneda local (suma de los subtotales de sale_item).';


--
-- Name: COLUMN sale.sale_discount_amount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_discount_amount IS 'Descuento total deducido a la compra expresado en valor monetario fijo (no en porcentaje).';


--
-- Name: COLUMN sale.shipping_cost; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.shipping_cost IS 'Costo de envío cotizado y aplicado a la transacción.';


--
-- Name: COLUMN sale.sale_total; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_total IS 'Monto final a cobrar tras aplicar descuentos fijos y cargos de envío. Validado por restricción CHECK.';


--
-- Name: COLUMN sale.sale_shipped_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_shipped_at IS 'Marca de tiempo UTC en que la orden fue despachada y entregada al servicio de correo/logística.';


--
-- Name: COLUMN sale.sale_delivered_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_delivered_at IS 'Marca de tiempo UTC en que la orden fue confirmada como recibida por el cliente.';


--
-- Name: COLUMN sale.sale_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.sale_status IS 'Estado del ciclo de vida operativo del pedido (PENDIENTE, PREPARACION, ENVIADO, ENTREGADO, CANCELADO, REEMBOLSADO).';


--
-- Name: COLUMN sale.payment_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.payment_method IS 'Medio seleccionado por el cliente para el abono (MERCADO_PAGO, TRANSFERENCIA, EFECTIVO).';


--
-- Name: COLUMN sale.payment_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.payment_status IS 'Estado de la liquidación del cobro (PENDIENTE, APROBADO, RECHAZADO, REEMBOLSADO).';


--
-- Name: COLUMN sale.fiscal_rejection; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.fiscal_rejection IS 'Tiene la finalidad de indicar cuando un intento de emisión de fatura fue rechazado por ARCA debido a inconsistencias en los datos..';


--
-- Name: COLUMN sale.internal_notes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.internal_notes IS 'Anotaciones operativas y de seguimiento exclusivas para uso administrativo del personal de la tienda.';


--
-- Name: COLUMN sale.mp_payment_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.mp_payment_id IS 'Identificador de la transacción de pago retornado por la API de Mercado Pago.';


--
-- Name: COLUMN sale.mp_preference_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.mp_preference_id IS 'Identificador del checkout preference creado para el cobro en Mercado Pago.';


--
-- Name: COLUMN sale.mp_merchant_order_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.mp_merchant_order_id IS 'Identificador de orden comercial retornado por las notificaciones Webhook de Mercado Pago.';


--
-- Name: COLUMN sale.updated_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale.updated_by IS 'Identificador del usuario o administrador que aplicó la última modificación manual.';


--
-- Name: sale_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_item (
    sale_item_id bigint NOT NULL,
    sale_id uuid NOT NULL,
    variant_id bigint,
    product_name character varying(255) NOT NULL,
    product_desc character varying(255) NOT NULL,
    variant_desc character varying(255) NOT NULL,
    variant_sku character varying(100) NOT NULL,
    variant_size public.enum_numeric_size NOT NULL,
    color_name character varying(100) NOT NULL,
    image_url text NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    quantity integer NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sale_item_check CHECK (((subtotal = (unit_price * (quantity)::numeric)) AND (subtotal > (0)::numeric))),
    CONSTRAINT sale_item_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT sale_item_unit_price_check CHECK ((unit_price > (0)::numeric))
);


--
-- Name: TABLE sale_item; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale_item IS 'Detalle de renglones de la compra con copia histórica inmutable del catálogo.';


--
-- Name: COLUMN sale_item.sale_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_item.sale_id IS 'Referencia a la cabecera de la venta. Si la cabecera se borra, sus ítems caen en cascada.';


--
-- Name: COLUMN sale_item.variant_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_item.variant_id IS 'Referencia a la variante viva del catálogo. Pasa a NULL si la variante es eliminada para preservar el renglón.';


--
-- Name: COLUMN sale_item.unit_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_item.unit_price IS 'Precio unitario final de venta acordado para esta variante.';


--
-- Name: COLUMN sale_item.quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_item.quantity IS 'Cantidad de unidades adquiridas de este ítem (mínimo 1).';


--
-- Name: COLUMN sale_item.subtotal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_item.subtotal IS 'Monto resultante de multiplicar unit_price por quantity. Validado por restricción CHECK.';


--
-- Name: sale_item_sale_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale_item ALTER COLUMN sale_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_item_sale_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sale_jn; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_jn (
    jn_id bigint NOT NULL,
    jn_operation character varying(10) NOT NULL,
    jn_timestamp timestamp with time zone DEFAULT now() NOT NULL,
    jn_changed_by character varying(255),
    sale_id uuid NOT NULL,
    user_id uuid,
    tracking_token uuid NOT NULL,
    customer_name character varying(255) NOT NULL,
    customer_email character varying(255) NOT NULL,
    customer_phone character varying(50) NOT NULL,
    customer_tax_id_type public.tax_id_type,
    customer_tax_id_number character varying(20),
    customer_notes text,
    shipping_method public.enum_shipping_method NOT NULL,
    shipping_province character varying(100),
    shipping_locality character varying(150),
    shipping_postal_code character varying(10),
    shipping_address text,
    internal_notes text,
    sale_quantity integer NOT NULL,
    sale_subtotal numeric(12,2) NOT NULL,
    sale_discount_amount numeric(12,2) NOT NULL,
    shipping_cost numeric(12,2) NOT NULL,
    sale_total numeric(12,2) NOT NULL,
    sale_shipped_at timestamp with time zone,
    sale_delivered_at timestamp with time zone,
    sale_status public.enum_sale_status NOT NULL,
    payment_method public.enum_payment_method NOT NULL,
    payment_status public.enum_payment_status NOT NULL,
    fiscal_rejection boolean NOT NULL,
    mp_payment_id character varying(100),
    mp_preference_id character varying(100),
    mp_merchant_order_id character varying(100),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    updated_by uuid,
    CONSTRAINT sale_jn_jn_operation_check CHECK (((jn_operation)::text = ANY ((ARRAY['UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: TABLE sale_jn; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale_jn IS 'Tabla journal histórica para auditoría total de modificaciones y bajas en órdenes de compra.';


--
-- Name: COLUMN sale_jn.jn_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_jn.jn_id IS 'Identificador único secuencial del registro histórico de auditoría.';


--
-- Name: COLUMN sale_jn.jn_operation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_jn.jn_operation IS 'Operación que disparó el registro histórico (UPDATE o DELETE).';


--
-- Name: COLUMN sale_jn.jn_timestamp; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_jn.jn_timestamp IS 'Marca de tiempo UTC exacta en que se ejecutó la operación.';


--
-- Name: COLUMN sale_jn.jn_changed_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_jn.jn_changed_by IS 'Identificador del actor o sesión de base de datos que ejecutó la sentencia.';


--
-- Name: sale_jn_jn_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale_jn ALTER COLUMN jn_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_jn_jn_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sale_return; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_return (
    return_id uuid DEFAULT gen_random_uuid() NOT NULL,
    sale_id uuid NOT NULL,
    tracking_token uuid DEFAULT gen_random_uuid() NOT NULL,
    return_reason public.enum_return_reason NOT NULL,
    return_resolution public.enum_return_resolution DEFAULT 'REEMBOLSO_DINERO'::public.enum_return_resolution NOT NULL,
    return_status public.enum_return_status DEFAULT 'SOLICITADA'::public.enum_return_status NOT NULL,
    shipping_covered_by_store boolean DEFAULT true NOT NULL,
    return_shipping_guide character varying(100),
    refund_amount numeric(12,2) DEFAULT 0.00 NOT NULL,
    customer_notes text NOT NULL,
    inspection_notes text,
    inspection_evidence_path text,
    inspected_by uuid,
    inspected_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    closed_at timestamp with time zone,
    CONSTRAINT sale_return_refund_amount_check CHECK ((refund_amount >= (0)::numeric))
);


--
-- Name: TABLE sale_return; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale_return IS 'Expediente de posventa, reclamos de arrepentimiento legal y cambios de producto.';


--
-- Name: COLUMN sale_return.sale_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.sale_id IS 'Orden de compra original vinculada. ON DELETE RESTRICT impide borrar ventas con reclamos históricos.';


--
-- Name: COLUMN sale_return.tracking_token; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.tracking_token IS 'Token de consulta pública para que el cliente siga el peritaje de su devolución sin loguearse.';


--
-- Name: COLUMN sale_return.return_reason; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.return_reason IS 'Motivo tipificado de la solicitud (Arrepentimiento 10 días, cambio de talle o defecto).';


--
-- Name: COLUMN sale_return.return_resolution; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.return_resolution IS 'Mecanismo de compensación: devolución monetaria, envío de reemplazo o saldo a favor.';


--
-- Name: COLUMN sale_return.shipping_covered_by_store; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.shipping_covered_by_store IS 'Define si el flete inverso corre por cuenta del comercio (obligatorio por ley en arrepentimiento).';


--
-- Name: COLUMN sale_return.return_shipping_guide; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.return_shipping_guide IS 'Número de tracking de la etiqueta provista al cliente para enviar el paquete de regreso.';


--
-- Name: COLUMN sale_return.refund_amount; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.refund_amount IS 'Monto monetario exacto a devolver al comprador una vez superado el peritaje.';


--
-- Name: COLUMN sale_return.customer_notes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.customer_notes IS 'Manifestación del cliente describiendo el motivo o falla declarada.';


--
-- Name: COLUMN sale_return.inspection_notes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.inspection_notes IS 'Dictamen pericial del operador de control de calidad tras recibir y examinar la prenda.';


--
-- Name: COLUMN sale_return.inspection_evidence_path; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.inspection_evidence_path IS 'Enlace al repositorio de imágenes que respaldan el dictamen (fundamental en rechazos por uso).';


--
-- Name: COLUMN sale_return.inspected_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.inspected_by IS 'Identificador del operador/auditor que revisó físicamente la mercadería en taller.';


--
-- Name: COLUMN sale_return.inspected_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.inspected_at IS 'Marca temporal exacta en que se concluyó la inspección de calidad.';


--
-- Name: COLUMN sale_return.closed_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return.closed_at IS 'Marca temporal UTC en que concluyó formalmente el expediente de devolución.';


--
-- Name: sale_return_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_return_item (
    return_item_id bigint NOT NULL,
    return_id uuid NOT NULL,
    sale_item_id bigint NOT NULL,
    quantity integer NOT NULL,
    restock_approved boolean,
    rejection_reason character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sale_return_item_quantity_check CHECK ((quantity > 0))
);


--
-- Name: TABLE sale_return_item; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale_return_item IS 'Desglose renglón por renglón de las prendas físicas reclamadas para devolución o cambio.';


--
-- Name: COLUMN sale_return_item.sale_item_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_item.sale_item_id IS 'Renglón inmutable de la compra que se está retornando.';


--
-- Name: COLUMN sale_return_item.quantity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_item.quantity IS 'Unidades que el cliente devuelve de este renglón específico.';


--
-- Name: COLUMN sale_return_item.restock_approved; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_item.restock_approved IS 'Indica si la prenda reingresa al stock activo de la tienda tras el peritaje físico.';


--
-- Name: COLUMN sale_return_item.rejection_reason; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_item.rejection_reason IS 'Fundamento explícito del rechazo de reingreso o descarte de la prenda.';


--
-- Name: sale_return_item_return_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale_return_item ALTER COLUMN return_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_return_item_return_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sale_return_jn; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_return_jn (
    jn_id bigint NOT NULL,
    jn_operation character varying(10) NOT NULL,
    jn_timestamp timestamp with time zone DEFAULT now() NOT NULL,
    jn_changed_by character varying(255),
    return_id uuid NOT NULL,
    sale_id uuid NOT NULL,
    tracking_token uuid NOT NULL,
    return_reason public.enum_return_reason NOT NULL,
    return_resolution public.enum_return_resolution NOT NULL,
    return_status public.enum_return_status NOT NULL,
    shipping_covered_by_store boolean NOT NULL,
    return_shipping_guide character varying(100),
    refund_amount numeric(12,2) NOT NULL,
    customer_notes text NOT NULL,
    inspection_notes text,
    inspection_evidence_path text,
    inspected_by uuid,
    inspected_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    closed_at timestamp with time zone,
    CONSTRAINT sale_return_jn_jn_operation_check CHECK (((jn_operation)::text = ANY ((ARRAY['UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: TABLE sale_return_jn; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.sale_return_jn IS 'Tabla journal histórica para auditoría total de modificaciones y bajas en solicitudes de devolución/RMA.';


--
-- Name: COLUMN sale_return_jn.jn_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_jn.jn_id IS 'Identificador único secuencial del registro histórico de auditoría.';


--
-- Name: COLUMN sale_return_jn.jn_operation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_jn.jn_operation IS 'Operación que disparó el registro histórico (UPDATE o DELETE).';


--
-- Name: COLUMN sale_return_jn.jn_timestamp; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_jn.jn_timestamp IS 'Marca de tiempo UTC exacta en que se ejecutó la operación de auditoría.';


--
-- Name: COLUMN sale_return_jn.jn_changed_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.sale_return_jn.jn_changed_by IS 'Identificador del actor o sesión que ejecutó la sentencia en base de datos.';


--
-- Name: sale_return_jn_jn_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sale_return_jn ALTER COLUMN jn_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_return_jn_jn_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: shipping_zone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shipping_zone (
    shipping_zone_id bigint NOT NULL,
    shipping_method public.enum_shipping_method NOT NULL,
    zone_name character varying(120) NOT NULL,
    description text,
    postal_codes jsonb DEFAULT '[]'::jsonb NOT NULL,
    base_cost numeric(12,2) DEFAULT 0.00 NOT NULL,
    estimated_days character varying(80) NOT NULL,
    row_status public.enum_row_status DEFAULT 'ACTIVE'::public.enum_row_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    updated_by uuid,
    CONSTRAINT shipping_zone_base_cost_check CHECK ((base_cost >= (0)::numeric))
);


--
-- Name: TABLE shipping_zone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.shipping_zone IS 'Zonas de envío, tarifas, plazos y códigos postales habilitados.';


--
-- Name: COLUMN shipping_zone.shipping_zone_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.shipping_zone_id IS 'Identificador único de la zona de envío.';


--
-- Name: COLUMN shipping_zone.shipping_method; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.shipping_method IS 'Método de envío asociado a la zona.';


--
-- Name: COLUMN shipping_zone.zone_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.zone_name IS 'Nombre visible de la zona de envío.';


--
-- Name: COLUMN shipping_zone.description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.description IS 'Descripción adicional de las condiciones de envío de la zona.';


--
-- Name: COLUMN shipping_zone.postal_codes; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.postal_codes IS 'Códigos postales argentinos de cuatro dígitos habilitados para la zona. Un arreglo vacío indica retiro o cobertura nacional por defecto.';


--
-- Name: COLUMN shipping_zone.base_cost; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.base_cost IS 'Costo base del envío en moneda local.';


--
-- Name: COLUMN shipping_zone.estimated_days; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.estimated_days IS 'Plazo estimado de entrega o coordinación.';


--
-- Name: COLUMN shipping_zone.row_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.row_status IS 'Estado lógico de la zona de envío.';


--
-- Name: COLUMN shipping_zone.created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.created_at IS 'Marca de tiempo UTC de creación del registro.';


--
-- Name: COLUMN shipping_zone.updated_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.updated_at IS 'Marca de tiempo UTC de la última modificación.';


--
-- Name: COLUMN shipping_zone.updated_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.shipping_zone.updated_by IS 'Identificador del usuario o administrador que aplicó la última modificación.';


--
-- Name: shipping_zone_shipping_zone_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.shipping_zone ALTER COLUMN shipping_zone_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.shipping_zone_shipping_zone_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_login_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_login_log (
    log_id bigint NOT NULL,
    user_id uuid,
    attempted_email character varying(255) NOT NULL,
    is_success boolean NOT NULL,
    failure_reason character varying(100),
    ip_address inet,
    user_agent text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: TABLE user_login_log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.user_login_log IS 'Registro histórico e inmutable de todos los intentos de inicio de sesión (éxitos y fallos).';


--
-- Name: COLUMN user_login_log.log_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.log_id IS 'Identificador autoincremental de 64 bits para soportar alto volumen de registros.';


--
-- Name: COLUMN user_login_log.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.user_id IS 'ID del usuario autenticado. NULL si el usuario no existe en la base o fue eliminado.';


--
-- Name: COLUMN user_login_log.attempted_email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.attempted_email IS 'Email ingresado en el formulario de login. Se guarda por si el user_id no existe';


--
-- Name: COLUMN user_login_log.is_success; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.is_success IS 'Indica si la autenticación fue exitosa (true) o rechazada (false).';


--
-- Name: COLUMN user_login_log.failure_reason; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.failure_reason IS 'Código o motivo del fallo (ej: INVALID_CREDENTIALS, ACCOUNT_LOCKED, USER_NOT_FOUND).';


--
-- Name: COLUMN user_login_log.ip_address; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.ip_address IS 'Dirección IP del cliente en formato nativo IPv4 o IPv6.';


--
-- Name: COLUMN user_login_log.user_agent; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.user_agent IS 'Cadena User-Agent del navegador o cliente HTTP para análisis de huella digital.';


--
-- Name: COLUMN user_login_log.created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_login_log.created_at IS 'Fecha y hora exacta en la que se procesó el intento de autenticación.';


--
-- Name: user_login_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_login_log ALTER COLUMN log_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.user_login_log_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_security_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_security_tokens (
    token_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    token_hash character varying(255) NOT NULL,
    token_type character varying(50) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_session (
    session_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    refresh_token_hash character varying(255) NOT NULL,
    device_info character varying(255),
    ip_address inet,
    is_revoked boolean DEFAULT false NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_activity_at timestamp with time zone DEFAULT now() NOT NULL,
    replaced_by_session_id uuid
);


--
-- Name: TABLE user_session; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.user_session IS 'Sesiones activas y almacén de Refresh Tokens para rotación y revocación de JWT.';


--
-- Name: COLUMN user_session.session_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.session_id IS 'Identificador único de la sesión activa del dispositivo.';


--
-- Name: COLUMN user_session.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.user_id IS 'Usuario propietario de la sesión. Si el usuario se elimina, sus sesiones se borran en cascada.';


--
-- Name: COLUMN user_session.refresh_token_hash; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.refresh_token_hash IS 'Hash criptográfico (SHA-256) del Refresh Token entregado al cliente.';


--
-- Name: COLUMN user_session.device_info; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.device_info IS 'Resumen legible del dispositivo o navegador (ej: Chrome 120 en Windows 10).';


--
-- Name: COLUMN user_session.ip_address; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.ip_address IS 'Última dirección IP registrada desde donde operó la sesión.';


--
-- Name: COLUMN user_session.is_revoked; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.is_revoked IS 'Indica si la sesión fue cerrada explícitamente por logout o invalidación de seguridad.';


--
-- Name: COLUMN user_session.expires_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.expires_at IS 'Fecha límite de validez del Refresh Token.';


--
-- Name: COLUMN user_session.created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.created_at IS 'Fecha de inicio de la sesión.';


--
-- Name: COLUMN user_session.last_activity_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.user_session.last_activity_at IS 'Cuando un usuario renueva su token, la sesión vieja se marca como revocada y apunta a la nueva. Si alguien intenta usar de nuevo un refresh token revocado (detección de robo de token), tu backend detecta el rehúso gracias a esta cadena y anula todas las sesiones del usuario.';


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_role public.enum_user_role DEFAULT 'CUSTOMER'::public.enum_user_role NOT NULL,
    user_password character varying(255) NOT NULL,
    user_name character varying(255) NOT NULL,
    user_email character varying(255) NOT NULL,
    user_phone character varying(50),
    company_name character varying(255),
    tax_id_type public.tax_id_type,
    tax_id_number character varying(20),
    is_email_verified boolean DEFAULT false NOT NULL,
    failed_login_attempts integer DEFAULT 0 NOT NULL,
    locked_until timestamp with time zone,
    last_login_at timestamp with time zone,
    password_expires_at timestamp with time zone DEFAULT (now() + '180 days'::interval) NOT NULL,
    must_change_password boolean DEFAULT false NOT NULL,
    row_status public.enum_row_status DEFAULT 'ACTIVE'::public.enum_row_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT users_failed_login_attempts_check CHECK ((failed_login_attempts >= 0)),
    CONSTRAINT users_user_email_check CHECK (((user_email)::text ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$'::text))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.users IS 'Tabla principal de usuarios y credenciales administrada por Spring Boot.';


--
-- Name: COLUMN users.user_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_id IS 'Identificador único UUID.';


--
-- Name: COLUMN users.user_role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_role IS 'Rol del usuario (ADMIN, OPERATOR, WHOLESALER, CUSTOMER). Por defecto es CUSTOMER';


--
-- Name: COLUMN users.user_password; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_password IS 'Hash criptográfico (BCrypt) generado por el backend.';


--
-- Name: COLUMN users.user_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_name IS 'Nombre completo o razón social de contacto.';


--
-- Name: COLUMN users.user_email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_email IS 'Correo electrónico único validado.';


--
-- Name: COLUMN users.user_phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.user_phone IS 'Teléfono o WhatsApp.';


--
-- Name: COLUMN users.company_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.company_name IS 'Razón social (para cuentas WHOLESALER).';


--
-- Name: COLUMN users.is_email_verified; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.is_email_verified IS 'Indica si validó el correo.';


--
-- Name: COLUMN users.failed_login_attempts; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.failed_login_attempts IS 'Contador de intentos fallidos para protección de fuerza bruta.';


--
-- Name: COLUMN users.locked_until; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.locked_until IS 'Bloqueo temporal por exceso de intentos fallidos.';


--
-- Name: COLUMN users.last_login_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.last_login_at IS 'Último acceso con éxito.';


--
-- Name: COLUMN users.must_change_password; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.must_change_password IS 'Indica si el usuario debe cambiar su contraseña antes de continuar.';


--
-- Name: users_jn; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users_jn (
    jn_id bigint NOT NULL,
    jn_operation character varying(10) NOT NULL,
    jn_timestamp timestamp with time zone DEFAULT now() NOT NULL,
    jn_changed_by character varying(255),
    user_id uuid NOT NULL,
    user_role public.enum_user_role NOT NULL,
    user_password character varying(255) NOT NULL,
    user_name character varying(255) NOT NULL,
    user_email character varying(255) NOT NULL,
    user_phone character varying(50),
    company_name character varying(255),
    tax_id_type public.tax_id_type,
    tax_id_number character varying(20),
    is_email_verified boolean NOT NULL,
    failed_login_attempts integer NOT NULL,
    locked_until timestamp with time zone,
    last_login_at timestamp with time zone,
    password_expires_at timestamp with time zone NOT NULL,
    must_change_password boolean NOT NULL,
    row_status public.enum_row_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT users_jn_jn_operation_check CHECK (((jn_operation)::text = ANY ((ARRAY['UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: users_jn_jn_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users_jn ALTER COLUMN jn_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_jn_jn_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: variant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.variant (
    variant_id bigint NOT NULL,
    product_id uuid NOT NULL,
    color_id bigint NOT NULL,
    variant_size public.enum_numeric_size NOT NULL,
    variant_desc character varying(255) NOT NULL,
    variant_sku character varying(100) NOT NULL,
    variant_price numeric(10,2) NOT NULL,
    variant_stock integer DEFAULT 0 NOT NULL,
    row_status public.enum_row_status DEFAULT 'ACTIVE'::public.enum_row_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT variant_variant_price_check CHECK ((variant_price >= (0)::numeric)),
    CONSTRAINT variant_variant_stock_check CHECK ((variant_stock >= 0))
);


--
-- Name: TABLE variant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.variant IS 'Combinaciones vendibles de producto + color + talle con su precio y stock.';


--
-- Name: COLUMN variant.variant_desc; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.variant.variant_desc IS 'Breve descripción particular de la variante.';


--
-- Name: COLUMN variant.variant_price; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.variant.variant_price IS 'Precio al por menor para venta al público general.';


--
-- Name: v_public_product_catalog; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_public_product_catalog AS
 SELECT p.product_id,
    p.product_category,
    p.target_gender,
    p.product_name,
    p.product_short_desc AS short_desc,
    min(pv.variant_price) AS min_price,
    count(DISTINCT pv.variant_size) AS size_count,
    count(DISTINCT c.color_id) AS color_count,
    COALESCE(jsonb_agg(DISTINCT jsonb_build_object('color_id', c.color_id, 'color_name', c.color_name, 'color_code', c.color_code, 'image_url', img.image_url)) FILTER (WHERE (img.image_url IS NOT NULL)), '[]'::jsonb) AS main_images_url
   FROM (((public.product p
     JOIN public.variant pv ON (((pv.product_id = p.product_id) AND (pv.row_status = 'ACTIVE'::public.enum_row_status))))
     JOIN public.color c ON (((c.color_id = pv.color_id) AND (c.row_status = 'ACTIVE'::public.enum_row_status))))
     LEFT JOIN public.image img ON (((img.product_id = p.product_id) AND (img.color_id = c.color_id) AND (img.is_primary = true))))
  WHERE (p.row_status = 'ACTIVE'::public.enum_row_status)
  GROUP BY p.product_id, p.product_category, p.target_gender, p.product_name, p.product_short_desc;


--
-- Name: VIEW v_public_product_catalog; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public.v_public_product_catalog IS 'Catálogo público de productos activos con al menos una variante y un color activos, filtrable por target_gender. Agrupa el precio mínimo, conteo de talles y colores activos, y una imagen primaria por cada color disponible.';


--
-- Name: v_public_product_variants; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_public_product_variants AS
 SELECT p.product_id,
    p.product_name,
    p.product_long_desc,
    pv.variant_id,
    pv.variant_size,
    pv.variant_price,
    pv.variant_stock,
    c.color_id,
    c.color_name,
    c.color_code,
    COALESCE(( SELECT jsonb_agg(jsonb_build_object('image_url', i.image_url, 'is_primary', i.is_primary) ORDER BY i.is_primary DESC, i.created_at, i.image_id) AS jsonb_agg
           FROM public.image i
          WHERE ((i.product_id = pv.product_id) AND (i.color_id = pv.color_id))), '[]'::jsonb) AS images
   FROM ((public.product p
     JOIN public.variant pv ON (((pv.product_id = p.product_id) AND (pv.row_status = 'ACTIVE'::public.enum_row_status))))
     JOIN public.color c ON (((c.color_id = pv.color_id) AND (c.row_status = 'ACTIVE'::public.enum_row_status))))
  WHERE (p.row_status = 'ACTIVE'::public.enum_row_status);


--
-- Name: VIEW v_public_product_variants; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public.v_public_product_variants IS 'Detalle público de variantes activas de productos activos. Incluye talle, color, precio, stock (también cero) e imágenes del producto y color, ordenadas con la principal primero.';


--
-- Name: variant_variant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.variant ALTER COLUMN variant_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.variant_variant_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cart_item cart_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_item
    ADD CONSTRAINT cart_item_pkey PRIMARY KEY (user_id, variant_id);


--
-- Name: color color_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.color
    ADD CONSTRAINT color_pkey PRIMARY KEY (color_id);


--
-- Name: fiscal_receipt fiscal_receipt_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fiscal_receipt
    ADD CONSTRAINT fiscal_receipt_pkey PRIMARY KEY (fiscal_receipt_id);


--
-- Name: image image_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_pkey PRIMARY KEY (image_id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (product_id);


--
-- Name: sale_item sale_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_item
    ADD CONSTRAINT sale_item_pkey PRIMARY KEY (sale_item_id);


--
-- Name: sale_jn sale_jn_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_jn
    ADD CONSTRAINT sale_jn_pkey PRIMARY KEY (jn_id);


--
-- Name: sale sale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_pkey PRIMARY KEY (sale_id);


--
-- Name: sale_return_item sale_return_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return_item
    ADD CONSTRAINT sale_return_item_pkey PRIMARY KEY (return_item_id);


--
-- Name: sale_return_jn sale_return_jn_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return_jn
    ADD CONSTRAINT sale_return_jn_pkey PRIMARY KEY (jn_id);


--
-- Name: sale_return sale_return_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return
    ADD CONSTRAINT sale_return_pkey PRIMARY KEY (return_id);


--
-- Name: shipping_zone shipping_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shipping_zone
    ADD CONSTRAINT shipping_zone_pkey PRIMARY KEY (shipping_zone_id);


--
-- Name: shipping_zone shipping_zone_shipping_method_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shipping_zone
    ADD CONSTRAINT shipping_zone_shipping_method_key UNIQUE (shipping_method);


--
-- Name: fiscal_receipt uq_receipt_number; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fiscal_receipt
    ADD CONSTRAINT uq_receipt_number UNIQUE (receipt_type, point_of_sale, receipt_number);


--
-- Name: user_login_log user_login_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_login_log
    ADD CONSTRAINT user_login_log_pkey PRIMARY KEY (log_id);


--
-- Name: user_security_tokens user_security_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_security_tokens
    ADD CONSTRAINT user_security_tokens_pkey PRIMARY KEY (token_id);


--
-- Name: user_security_tokens user_security_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_security_tokens
    ADD CONSTRAINT user_security_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: user_session user_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_session
    ADD CONSTRAINT user_session_pkey PRIMARY KEY (session_id);


--
-- Name: user_session user_session_refresh_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_session
    ADD CONSTRAINT user_session_refresh_token_hash_key UNIQUE (refresh_token_hash);


--
-- Name: users_jn users_jn_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users_jn
    ADD CONSTRAINT users_jn_pkey PRIMARY KEY (jn_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: variant variant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant
    ADD CONSTRAINT variant_pkey PRIMARY KEY (variant_id);


--
-- Name: idx_cart_item_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_cart_item_variant ON public.cart_item USING btree (variant_id);


--
-- Name: idx_fiscal_receipt_cae; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fiscal_receipt_cae ON public.fiscal_receipt USING btree (cae);


--
-- Name: idx_fiscal_receipt_dates; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fiscal_receipt_dates ON public.fiscal_receipt USING btree (issue_date);


--
-- Name: idx_fiscal_receipt_pending_pdf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fiscal_receipt_pending_pdf ON public.fiscal_receipt USING btree (created_at) WHERE (pdf_storage_path IS NULL);


--
-- Name: idx_fiscal_receipt_return; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fiscal_receipt_return ON public.fiscal_receipt USING btree (return_id);


--
-- Name: idx_fiscal_receipt_sale; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fiscal_receipt_sale ON public.fiscal_receipt USING btree (sale_id);


--
-- Name: idx_image_product_color; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_image_product_color ON public.image USING btree (product_id, color_id, is_primary DESC, created_at);


--
-- Name: idx_login_log_email_recent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_log_email_recent ON public.user_login_log USING btree (lower((attempted_email)::text), created_at DESC) WHERE (is_success = false);


--
-- Name: idx_login_log_ip; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_log_ip ON public.user_login_log USING btree (ip_address, created_at DESC);


--
-- Name: idx_login_log_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_log_user ON public.user_login_log USING btree (user_id, created_at DESC);


--
-- Name: idx_product_gender_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_product_gender_status ON public.product USING btree (target_gender, row_status) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: idx_sale_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_created_at ON public.sale USING btree (created_at DESC);


--
-- Name: idx_sale_customer_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_customer_email ON public.sale USING btree (lower((customer_email)::text));


--
-- Name: idx_sale_customer_tax_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_customer_tax_id ON public.sale USING btree (customer_tax_id_number);


--
-- Name: idx_sale_fiscal_rejection; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_fiscal_rejection ON public.sale USING btree (fiscal_rejection) WHERE (fiscal_rejection = true);


--
-- Name: idx_sale_item_sale; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_item_sale ON public.sale_item USING btree (sale_id);


--
-- Name: idx_sale_item_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_item_variant ON public.sale_item USING btree (variant_id);


--
-- Name: idx_sale_jn_sale_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_jn_sale_id ON public.sale_jn USING btree (sale_id, jn_timestamp DESC);


--
-- Name: idx_sale_mp_payment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_mp_payment ON public.sale USING btree (mp_payment_id) WHERE (mp_payment_id IS NOT NULL);


--
-- Name: idx_sale_payment_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_payment_status ON public.sale USING btree (payment_status);


--
-- Name: idx_sale_return_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_created_at ON public.sale_return USING btree (created_at DESC);


--
-- Name: idx_sale_return_item_return; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_item_return ON public.sale_return_item USING btree (return_id);


--
-- Name: idx_sale_return_item_sale_item; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_item_sale_item ON public.sale_return_item USING btree (sale_item_id);


--
-- Name: idx_sale_return_jn_return_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_jn_return_id ON public.sale_return_jn USING btree (return_id, jn_timestamp DESC);


--
-- Name: idx_sale_return_sale; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_sale ON public.sale_return USING btree (sale_id);


--
-- Name: idx_sale_return_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_return_status ON public.sale_return USING btree (return_status);


--
-- Name: idx_sale_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_status ON public.sale USING btree (sale_status);


--
-- Name: idx_sale_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sale_user ON public.sale USING btree (user_id);


--
-- Name: idx_sec_tokens_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sec_tokens_lookup ON public.user_security_tokens USING btree (token_hash) WHERE (consumed_at IS NULL);


--
-- Name: idx_shipping_zone_postal_codes; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_shipping_zone_postal_codes ON public.shipping_zone USING gin (postal_codes);


--
-- Name: idx_shipping_zone_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_shipping_zone_status ON public.shipping_zone USING btree (row_status);


--
-- Name: idx_user_session_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_session_lookup ON public.user_session USING btree (user_id) WHERE (is_revoked = false);


--
-- Name: idx_user_session_token_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_session_token_active ON public.user_session USING btree (refresh_token_hash) WHERE (is_revoked = false);


--
-- Name: idx_users_jn_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_jn_user_id ON public.users_jn USING btree (user_id, jn_timestamp DESC);


--
-- Name: idx_users_role_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role_status ON public.users USING btree (user_role, row_status);


--
-- Name: idx_users_tax_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_tax_id ON public.users USING btree (tax_id_number);


--
-- Name: idx_variant_color; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_variant_color ON public.variant USING btree (color_id) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: idx_variant_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_variant_product ON public.variant USING btree (product_id) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: uk_color_code_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_color_code_not_deleted ON public.color USING btree (upper((color_code)::text)) WHERE (row_status <> 'DELETED'::public.enum_row_status);


--
-- Name: uk_color_name_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_color_name_not_deleted ON public.color USING btree (lower((color_name)::text)) WHERE (row_status <> 'DELETED'::public.enum_row_status);


--
-- Name: uk_product_color_size_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_product_color_size_not_deleted ON public.variant USING btree (product_id, color_id, variant_size) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: uk_product_name_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_product_name_not_deleted ON public.product USING btree (lower((product_name)::text)) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: uk_user_email_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_user_email_not_deleted ON public.users USING btree (lower((user_email)::text)) WHERE (row_status <> 'DELETED'::public.enum_row_status);


--
-- Name: uk_variant_sku_not_deleted; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_variant_sku_not_deleted ON public.variant USING btree (lower((variant_sku)::text)) WHERE (row_status = ANY (ARRAY['ACTIVE'::public.enum_row_status, 'INACTIVE'::public.enum_row_status]));


--
-- Name: uq_image_product_color_primary; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_image_product_color_primary ON public.image USING btree (product_id, color_id) WHERE (is_primary = true);


--
-- Name: uq_return_sale_item; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_return_sale_item ON public.sale_return_item USING btree (return_id, sale_item_id);


--
-- Name: uq_sale_return_tracking; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_sale_return_tracking ON public.sale_return USING btree (tracking_token);


--
-- Name: uq_sale_tracking_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_sale_tracking_token ON public.sale USING btree (tracking_token);


--
-- Name: cart_item trg_cart_item_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_cart_item_updated_at BEFORE UPDATE ON public.cart_item FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: color trg_color_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_color_update BEFORE UPDATE ON public.color FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: image trg_image_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_image_updated_at BEFORE UPDATE ON public.image FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: product trg_product_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_product_update BEFORE UPDATE ON public.product FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: sale trg_sale_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sale_audit AFTER DELETE OR UPDATE ON public.sale FOR EACH ROW EXECUTE FUNCTION public.trg_fn_audit_sale();


--
-- Name: sale_return trg_sale_return_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sale_return_audit AFTER DELETE OR UPDATE ON public.sale_return FOR EACH ROW EXECUTE FUNCTION public.trg_fn_audit_sale_return();


--
-- Name: sale_return trg_sale_return_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sale_return_update BEFORE UPDATE ON public.sale_return FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: sale trg_sale_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sale_update BEFORE UPDATE ON public.sale FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: shipping_zone trg_shipping_zone_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_shipping_zone_update BEFORE UPDATE ON public.shipping_zone FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: user_login_log trg_user_login_success; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_user_login_success AFTER INSERT ON public.user_login_log FOR EACH ROW EXECUTE FUNCTION public.trg_fn_update_user_last_login();


--
-- Name: users trg_user_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_user_update BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: users trg_users_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_users_audit AFTER DELETE OR UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.trg_fn_audit_users();


--
-- Name: variant trg_variant_update; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_variant_update BEFORE UPDATE ON public.variant FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: cart_item cart_item_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_item
    ADD CONSTRAINT cart_item_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: cart_item cart_item_variant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_item
    ADD CONSTRAINT cart_item_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.variant(variant_id) ON DELETE CASCADE;


--
-- Name: fiscal_receipt fiscal_receipt_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fiscal_receipt
    ADD CONSTRAINT fiscal_receipt_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(user_id);


--
-- Name: fiscal_receipt fiscal_receipt_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fiscal_receipt
    ADD CONSTRAINT fiscal_receipt_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.sale_return(return_id);


--
-- Name: fiscal_receipt fiscal_receipt_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fiscal_receipt
    ADD CONSTRAINT fiscal_receipt_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sale(sale_id);


--
-- Name: image image_color_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_color_id_fkey FOREIGN KEY (color_id) REFERENCES public.color(color_id);


--
-- Name: image image_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON DELETE CASCADE;


--
-- Name: sale_item sale_item_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_item
    ADD CONSTRAINT sale_item_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sale(sale_id) ON DELETE CASCADE;


--
-- Name: sale_item sale_item_variant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_item
    ADD CONSTRAINT sale_item_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.variant(variant_id) ON DELETE SET NULL;


--
-- Name: sale_return sale_return_inspected_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return
    ADD CONSTRAINT sale_return_inspected_by_fkey FOREIGN KEY (inspected_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: sale_return_item sale_return_item_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return_item
    ADD CONSTRAINT sale_return_item_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.sale_return(return_id) ON DELETE CASCADE;


--
-- Name: sale_return_item sale_return_item_sale_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return_item
    ADD CONSTRAINT sale_return_item_sale_item_id_fkey FOREIGN KEY (sale_item_id) REFERENCES public.sale_item(sale_item_id) ON DELETE RESTRICT;


--
-- Name: sale_return sale_return_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_return
    ADD CONSTRAINT sale_return_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sale(sale_id) ON DELETE RESTRICT;


--
-- Name: sale sale_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: sale sale_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: shipping_zone shipping_zone_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shipping_zone
    ADD CONSTRAINT shipping_zone_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: user_login_log user_login_log_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_login_log
    ADD CONSTRAINT user_login_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: user_security_tokens user_security_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_security_tokens
    ADD CONSTRAINT user_security_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: user_session user_session_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_session
    ADD CONSTRAINT user_session_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: variant variant_color_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant
    ADD CONSTRAINT variant_color_id_fkey FOREIGN KEY (color_id) REFERENCES public.color(color_id);


--
-- Name: variant variant_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant
    ADD CONSTRAINT variant_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id);


--
-- PostgreSQL database dump complete
--

\unrestrict 9hIbzYJzqjBL0zIqSJdoxRnafplc2eX6o1nlvYOxWQ0hvWv7afQkNSTTmQNKpfE

