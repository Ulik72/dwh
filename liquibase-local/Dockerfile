FROM liquibase/liquibase:5.0.4

COPY changelog/ /liquibase/changelog/

USER root
RUN curl -L -o /liquibase/lib/postgresql.jar https://jdbc.postgresql.org/download/postgresql-42.7.7.jar
USER liquibase

WORKDIR /liquibase

ENTRYPOINT ["liquibase"]
CMD ["update"]
