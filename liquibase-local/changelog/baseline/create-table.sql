--liquibase formatted sql

--changeset ya.samorai:baseline-create-table-customers
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.tables WHERE table_schema='core' AND table_name='customers'
CREATE TABLE core.customers (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    email VARCHAR(200) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--rollback DROP TABLE core.customers;

--changeset ya.samorai:baseline-create-table-products
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.tables WHERE table_schema='core' AND table_name='products'
CREATE TABLE core.products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--rollback DROP TABLE core.products;

--changeset ya.samorai:baseline-create-table-orders
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.tables WHERE table_schema='core' AND table_name='orders'
CREATE TABLE core.orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES core.customers(id),
    product_id BIGINT NOT NULL REFERENCES core.products(id),
    quantity INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP);

--rollback DROP TABLE core.orders;



