# Decisions and open questions

## Confirmed

- Use the shared Developer Edition org with each developer's own account. Keep EPIC OrgFarm and existing dependencies intact. Review configuration read-only before project changes.
- Fleet first and Retail required by delivery. Use Person Accounts for Retail and distinct Price Books over one catalog.
- Sales inquiries originate from a website form. Sales Reps review relevant email and qualify manually. The intake design uses the existing Lead statuses and native conversion with Company populated for Fleet or blank for Retail. [SAL-01 implementation plan](data-model.md#sal-01-implementation-plan)
- Sales automation uses Flow with native quote sync and preserved versions. Asset creation requires proof of delivery. Use LWC with generated JSON for inventory checks.
- Use synthetic demonstration data and bundle the core work before optional compatibility, reports, dashboards or advanced UI. The external system owns stock, shipping and invoicing.

## Resolve during implementation

| Decision or question | What it affects | Issue |
|---|---|---|
| Is simulated customer communication acceptable? Which intake and email paths must mentors see delivered end to end? | Email-to-Case verification, test mailbox, and acceptance evidence. | SRV-04 |
| Are Person Account prerequisites satisfied without disrupting existing users or sharing? Who will confirm irreversible enablement if needed? | Retail conversion and distinct record-type access. | ENV-02, ENV-04 |
| Which existing locale and currency settings are safe to adjust? Is Romanian available for the relevant UI settings? | RON and Romanian localization. Record separate org, user and template checks. | ENV-03 |
| What events represent accepted, revised and declined quotes, including a declined version when negotiation continues? Are any approvals required? | Opportunity stage mapping, history and handoff trigger. | QUO-02, QUO-03 |
| How will fulfillment and delivery be acknowledged, including partial deliveries? What is the serial uniqueness scope? | Order retry key, delivery evidence and Asset deduplication. Use controlled synthetic delivery evidence for the mock workflow. | ORD-02, AST-01 |
| What case waiting thresholds, queue membership and closure criteria should be demonstrated? | Escalation clock, handling and test cases. | SRV-02, SRV-03 |
| Which approved demo host, return URL, Sales Rep owner or Lead queue will receive website submissions? Is a platform-enforced qualification gate necessary beyond the manual review? | Web-to-Lead setup, routing and verification. Use the documented field and matching rules for the first implementation. | SAL-01, B2C-01 |
| What does the mentor endpoint do, who provides access, and what are the contract and delivery date? | INT-05 stays in Backlog with no target date until the inputs arrive. Core work can proceed with fixtures. | INT-05 |
