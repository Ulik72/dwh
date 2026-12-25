--liquibase formatted sql

--changeset ya.samorai:baseline-create-schema-core
--preconditions onFail:MARK_RAN onError:HALT
--precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM information_schema.schemata WHERE schema_name='core'
CREATE SCHEMA core;

--rollback DROP SCHEMA core;
