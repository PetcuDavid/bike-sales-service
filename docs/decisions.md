# Decisions and open questions

## Confirmed

- Use the shared Developer Edition org with each developer's own account. Keep EPIC OrgFarm and existing dependencies intact. Review configuration read-only before project changes.
- Fleet first and Retail required by delivery. Use Person Accounts for Retail and distinct Price Books over one catalog.
- Sales inquiries originate from a website form. Sales Reps review relevant email and qualify manually. The intake design uses the existing Lead statuses and native conversion with Company populated for Fleet or blank for Retail. [SAL-01 intake and conversion](data-model.md#sal-01-intake-and-conversion)
- Sales automation uses Flow with native quote sync and preserved versions. Asset creation requires proof of delivery. Use LWC with generated JSON for inventory checks.
- Project Account segment determines the default Price Book for a newly created Opportunity with a blank book. Keep the active Fleet and Retail names reserved for the project. Apply the segment manually to existing demo Accounts when needed.
- Acceptance of the current, synced project offer creates a Draft Order and moves the Opportunity to Closed Won after totals reconcile. A Denied Quote creates no Order. A revision request starts a new Quote version with a manual revision number. Sales retains the prior lines and PDF and switches native sync to the new offer.
- Use synthetic demonstration data and bundle the core work before optional compatibility, reports, dashboards or advanced UI. The external system owns stock, shipping and invoicing.

## Resolve during implementation

| Decision or question | What it affects | Issue |
|---|---|---|
| Is simulated customer communication acceptable? Which intake and email paths must mentors see delivered end to end? | Email-to-Case verification, test mailbox, and acceptance evidence. | SRV-04 |
| Are Person Account prerequisites satisfied without disrupting existing users or sharing? Who will confirm irreversible enablement if needed? | Retail conversion and distinct record-type access. | ENV-02, ENV-04 |
| Which existing locale and currency settings are safe to adjust? Is Romanian available for the relevant UI settings? | RON and Romanian localization. Record separate org, user and template checks. | ENV-03 |
| Which Opportunity stages and exit criteria apply to a revision, a declined version while negotiations continue, and a final loss? Are approvals required? | Complete the stage mapping and acceptance evidence for all customer decisions. | SAL-02, QUO-02, QUO-03 |
| How will fulfillment and delivery be acknowledged, including partial deliveries? What is the serial uniqueness scope? | Order retry key, delivery evidence and Asset deduplication. Use controlled synthetic delivery evidence for the mock workflow. | ORD-02, AST-01 |
| What case waiting thresholds, queue membership and closure criteria should be demonstrated? | Escalation clock, handling and test cases. | SRV-02, SRV-03 |
| How should duplicate management support legitimate repeat Fleet inquiries, reuse customers and preserve inquiry history? | Diagnose rejected website submissions, improve feedback and evaluate Person Account matching while preserving unrelated rules. Dedicated Sales Rep access still needs verification. | SAL-01, B2C-01 |
| What does the mentor endpoint do, who provides access, and what are the contract and delivery date? | INT-05 stays in Backlog with no target date until the inputs arrive. Core work can proceed with fixtures. | INT-05 |
