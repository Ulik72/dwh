--liquibase formatted sql

--changeset ya.samorai:baseline-create-view-order-details
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.views WHERE table_schema='core' AND table_name='v_order_details'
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

--rollback DROP VIEW core.v_order_details;
