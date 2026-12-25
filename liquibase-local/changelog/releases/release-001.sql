--liquibase formatted sql
--changeset ya.samorai:release-001-create-table-settings
--preconditions onFail:HALT onError:HALT onFailMessage:Таблица core.settings уже существует. Если это повторный запуск, проверь public.databasechangelog.
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.tables WHERE table_schema='core' AND table_name='settings'
CREATE TABLE core.settings (
    key VARCHAR(100) PRIMARY KEY,
    value VARCHAR(500) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--rollback DROP TABLE core.settings;



--changeset ya.samorai:release-001-insert-settings-api-url-dev context:dev
INSERT INTO core.settings (key, value) VALUES ('api_url', 'sueta dev');

--rollback DELETE FROM core.settings WHERE key = 'api_url';

--changeset ya.samorai:release-001-insert-settings-api-url-stage context:stage
INSERT INTO core.settings (key, value) VALUES ('api_url', 'sueta stage');

--rollback DELETE FROM core.settings WHERE key = 'api_url';

--changeset ya.samorai:release-001-insert-settings-api-url-prod context:prod
INSERT INTO core.settings (key, value) VALUES ('api_url', 'sueta prod');

--rollback DELETE FROM core.settings WHERE key = 'api_url';


