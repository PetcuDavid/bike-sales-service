# Synthetic Salesforce seed data

Use small, coherent fixtures versioned as templates and resolved at runtime. Pick demo-only stable IDs or a dedicated project namespace and use safe addresses such as `buyer@example.com`. Catalog codes must match the mock fixtures. Treat generated payloads with resolved org IDs as local outputs. All contact details, serial numbers and transactions are synthetic.

| Step | Data and dependency |
|---|---|
| 1 | Resolve record types and the existing Standard Price Book. Match `Product2` by project ProductCode and books by preflighted name. Add active standard prices before Fleet and Retail entries. Resolve account and currency context before building records. |
| 2 | Create Fleet Business Accounts and Contacts. Create Person Accounts after readiness using an appropriate record type and resolve their person contact IDs where needed. Seed Fleet and Retail Leads, reserving some for live conversion demos. |
| 3 | Convert qualified Lead fixtures through the native operation or create explicit standalone Opportunity scenarios. Resolve the appropriate Account and book, then create Opportunity Products by matching the entry for product, book and currency. |
| 4 | Create Quotes and their line items using the Opportunity context. Use the supported sync action and accepted Quote Flow for tested handoff. If creating explicit Orders and Order Products for a scenario, use a separate fixture key to avoid colliding with generated records. |
| 5 | Register delivered bicycle Assets with unique synthetic serials, then connect Cases and Tasks to the correct customer/Asset. Add Bike Configurations, Part Compatibility and Case Parts if implemented. |

Build the import one stage at a time. Use CLI data tree only for object graphs it supports. Use object-specific CSV/Bulk upsert for objects with suitable external IDs, or a staged resolve and insert/update process for composite keys, platform-managed actions and unsupported objects. Preview matches and writes, abort on ambiguity or unrelated records, and verify relationship resolution and counts after every stage. Rerun a complete fixture to confirm no duplicate products, commercial records or Assets. Respect active automation and suppress delivery to real recipients. Preserve baseline records.
