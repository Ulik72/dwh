-- Только для базы dev. Должно совпадать с changeset
-- baseline-create-index-products-name-dev (context:dev).
CREATE INDEX idx_products_name ON core.products (name);
