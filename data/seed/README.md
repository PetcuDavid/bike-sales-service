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

## Day 1 Fleet snapshot

[day-1-fleet.json](day-1-fleet.json) captures the eight verified products, 24 price entries and the first Fleet scenario. [day-1-retail.json](day-1-retail.json) adds the synthetic Person Account and Retail Opportunity against the same catalog. All relationships use logical keys. The Fleet Contact and Lead use replacement demo names and an example.com address. Quote sync and PDF presence are observations. Use native actions to reproduce them after the Quote lines exist.

Resolve the active Standard Price Book by `IsStandard`, and Fleet and Retail by their exact names after confirming ownership. The inactive custom book named Standard is outside these fixtures. Use ProductCode and the resolved price book as the entry key, alongside currency when exposed. Validate the active state before loading and keep book activation outside automatic writes.

Look up the scenario keys and confirm all matches are project records before creating anything. For an empty scenario, create a synthetic Lead and use native conversion to create or match the Business Account, Contact and Opportunity. Then set the Fleet Price Book and verify or add the two Opportunity lines and draft Quote lines using resolved entries. An existing complete scenario should be verified and skipped. A partial or ambiguous scenario calls for review before writing. The snapshot is source material for those steps and was not re-imported.

For Retail, resolve the Person Account record type, match or create the Person Account, and then resolve the Retail Opportunity and entries. Direct creation reproduces the Day 1 scenario. Add a separate Retail Lead scenario once B2C-01 defines conversion and matching. SEED-02 still needs the implementation with preflight match reporting, deterministic relationship resolution, and a controlled rerun proving stable counts and links.
