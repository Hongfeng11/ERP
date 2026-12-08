# ERP MySQL 8 schema (Flyway)

This is the DBA-oriented target schema, maintained as a standalone Flyway location in `database/flyway`. It is intentionally separate from `backend/src/main/resources/db/migration`, which belongs to the earlier starter API and uses a smaller legacy model. Do not point both migration locations at the same database: their schema histories and entity mappings are different.

Migrations:

1. `V1__erp_schema.sql` — 19 InnoDB/utf8mb4 tables, common audit/version/soft-delete fields, constraints and workload indexes.
2. `V2__erp_report_views.sql` — contract billing reconciliation, project delivery cost and receivables aging views.
3. `V3__erp_demo_data.sql` — illustrative demo records with dates relative to the migration date.

Example from repository root (Flyway Maven plugin):

```powershell
mvn -f backend/pom.xml org.flywaydb:flyway-maven-plugin:10.20.1:migrate `
  "-Dflyway.url=jdbc:mysql://localhost:3306/erp?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai" `
  "-Dflyway.user=erp" "-Dflyway.password=your-password" `
  "-Dflyway.locations=filesystem:database/flyway"
```

The standalone design location is not wired into the starter backend's runtime Flyway config. `database/self_checks.sql` contains seven manual integrity queries; each should return no rows. Stock is represented only by signed movements. Protect against a negative balance in the posting transaction by serializing/locking the `(item_id, warehouse_code)` ledger key before accepting an outbound movement; the check SQL is a reconciliation safeguard, not a substitute for that write-path lock.
