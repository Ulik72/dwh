-- Только для баз stage и prod. Должно совпадать с changeset
-- baseline-create-index-products-name-stage-prod (context:stage,prod).
-- Индекс по lower(name): поиск по названию без учёта регистра.
CREATE INDEX idx_products_name ON core.products (lower(name));
