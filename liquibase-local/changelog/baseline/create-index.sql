--liquibase formatted sql

--changeset ya.samorai:baseline-create-index-orders-customer-id
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM pg_indexes WHERE schemaname='core' AND indexname='idx_orders_customer_id'
CREATE INDEX idx_orders_customer_id ON core.orders (customer_id);

--rollback DROP INDEX core.idx_orders_customer_id;


--changeset ya.samorai:baseline-create-index-products-name-dev context:dev
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM pg_indexes WHERE schemaname='core' AND indexname='idx_products_name'
CREATE INDEX idx_products_name ON core.products (name);

--rollback DROP INDEX core.idx_products_name;

--changeset ya.samorai:baseline-create-index-products-name-stage-prod context:stage,prod
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM pg_indexes WHERE schemaname='core' AND indexname='idx_products_name'
CREATE INDEX idx_products_name ON core.products (lower(name));

--rollback DROP INDEX core.idx_products_name;
