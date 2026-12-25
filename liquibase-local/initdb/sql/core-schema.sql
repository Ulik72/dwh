-- Исходное состояние схемы core. Этот DDL должен в точности совпадать
-- с baseline-миграциями Liquibase (без тестовых данных ниже).
-- Тестовые данные нужны только для локальных стендов, в changelog их нет.
-- Индекс idx_products_name здесь не создаётся: он на стендах разный и
-- создаётся отдельно (core-index-dev.sql / core-index-stage-prod.sql).

CREATE SCHEMA core;

CREATE TABLE core.customers (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    email VARCHAR(200) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE core.products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE core.orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES core.customers(id),
    product_id BIGINT NOT NULL REFERENCES core.products(id),
    quantity INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_orders_customer_id ON core.orders (customer_id);

CREATE VIEW core.v_order_details AS
SELECT
    o.id AS order_id,
    c.name AS customer_name,
    c.email AS customer_email,
    p.name AS product_name,
    p.price AS product_price,
    o.quantity,
    (p.price * o.quantity) AS total_amount,
    o.created_at AS ordered_at
FROM core.orders o
JOIN core.customers c ON c.id = o.customer_id
JOIN core.products p ON p.id = o.product_id;

INSERT INTO core.customers (name, email) VALUES
    ('Иван Петров', 'ivan@example.com'),
    ('Анна Сидорова', 'anna@example.com');

INSERT INTO core.products (name, price) VALUES
    ('Ноутбук', 89990.00),
    ('Мышь', 1990.00);

INSERT INTO core.orders (customer_id, product_id, quantity) VALUES
    (1, 1, 1),
    (2, 2, 2);
