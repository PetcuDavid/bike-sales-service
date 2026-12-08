# Requirements and traceability

The original Endava presentation, Business Case 2 and the general requirements on slides 7–9, governs mandatory scope. The project summary and data model are proposals. The December 2 clarifications resolve the scope differences below. Source files are held locally. This matrix maps delivery and verification work, with implementation results tracked on the issues.

| Requirement | Planned implementation and evidence | Issues |
|---|---|---|
| R1 Capture and qualify customer inquiries | The website form creates a Lead. A Sales Rep reviews relevant email, qualifies manually and converts Fleet and Retail leads into the appropriate customer records and an Opportunity. | SAL-01, SAL-02, B2C-01, B2C-02 |
| R2 Maintain catalog and pricing | Verify Products, Price Books, Price Book Entries and Opportunity Products. Show correct Fleet and Retail prices for shared catalog codes. | CAT-01, CAT-02, SAL-02, B2C-02 |
| R3 Create and send customer quotes | Build a Quote with line items and evidence of the Romanian outbound quote communication. | QUO-01, QUO-03, SRV-04 |
| R4 Track quote outcomes | Demonstrate accepted, declined and revised decisions, Opportunity stages, native quote sync and retained revisions. | QUO-02, QUO-03, ORD-02 |
| R5 Pass accepted sales to fulfillment | Flow creates one Order with matching Order Products from the accepted Quote and records the fulfillment handoff. | ORD-01, ORD-02 |
| R6 Track products sold | On delivery, register individual serialized Assets and link Cases to Accounts, Contacts and the correct Assets. | AST-01, SRV-01 |
| R7 Manage support requests | Test categories for setup, compatibility, faults, returns and warranty, required data, statuses, assignment rules, queues and escalation criteria. | SRV-01, SRV-02, SRV-03 |
| R8 Troubleshoot and escalate | Verify Tasks and queue/Flow actions through remote resolution, repair, replacement and return. | SRV-03 |
| R9 Support Romania | Verify RON, appropriate locale and language, and Romanian customer-facing communications and templates. | ENV-03, QUO-03, SRV-04 |

| Cross-cutting requirement | Planned evidence | Issues |
|---|---|---|
| Standard and custom data model | Trace standard object relationships and justify project fields plus any optional custom objects. | DAT-01, INT-04 |
| Record types and record management | Show intended record types, record selection and required fields in the relevant UI. | DAT-01, ENV-04, UI-01, SEC-01 |
| Layouts and Lightning Record Pages | Check relevant fields, related lists and actions in the dedicated app for each workflow and user. | APP-01, UI-01 |
| Profiles, roles and permissions | Show different Sales, Fulfillment and Service access with positive and negative checks. | SEC-01, QA-03 |
| Customer-to-Salesforce and Salesforce-to-customer communication | Trace inquiry and service intake, quote send and case updates. Record verified native behavior and any simulations with mentor sign-off pending. | SAL-01, QUO-03, SRV-04 |
| Mock stock integration with structured Salesforce UI | Query product codes during sales and service. The LWC parses JSON and displays availability, quantities and actionable error states. | INT-01, INT-02, INT-03 |
| Both customer segments | Fleet comes first. The delivered application includes Business Accounts for Fleet and Person Accounts for Retail. | ENV-04, CAT-02, B2C-01, B2C-02 |

## Source differences

- The original brief expects provided mock JSON. The team will generate fixtures and keep those separate from Salesforce seed records.
- The proposal phases Retail after Fleet. Both are required at final delivery, so Account and pricing choices must support both from day one.
- The proposal shows Email-to-Case. The mandatory bidirectional communication remains in scope while mentors confirm if simulation is enough. The starter proof should show the native workflow where available and name any simulation.
- The proposal uses configuration-specific compatibility to select substitutes. Basic compatibility intake and triage remain required by R7. Automated matching with Bike Configuration, Part Compatibility and Case Part is optional.
- Quote approvals apply where justified by the original brief. A business approval rule is still open. External stock, shipping and invoicing remain external throughout.
- The external endpoint is a conditional dependency for INT-05. Its scope and acceptance criteria depend on mentor-provided details.

## December 8 verification

See the [December 8 checkpoint](checkpoints/2026-12-08.md) for David's manual results and the [December 2 baseline](checkpoints/2026-12-02.md) for the initial org and catalog evidence.

| Requirement | Verified progress | Remaining acceptance |
|---|---|---|
| R1 | Both website paths, queue assignment, qualification gates, native conversion and existing-customer reuse verified manually. | Sales Rep access, representative email review and advanced duplicate handling. |
| R2 | Fleet and Retail product pricing verified. David reported automatic segment Price Book assignment working. | Agree the remaining Opportunity stage exits and verify line stability through all stage outcomes. |
| R3 | Standard Quotes, copied lines and PDF generation verified. | Romanian quote template and outbound communication. |
| R4 | Native sync, retained revisions, superseded check, first version initialization and invalid version rejection verified. Accepted and Denied paths exercised. | Agreed Opportunity stage mapping for revised and declined offers. |
| R5 | Fleet and Retail Draft Orders, replay by editing, Denied and invalid acceptance cases verified. | Controlled post-insert rollback, retry, bulk and concurrent updates. External fulfillment acknowledgment remains planned. |
| R6 | Delivery and serialized Asset relationships designed. | Capture delivery and register delivered Assets, including partial delivery and replay. |
| R7–R8 | Service work remains tracked under its existing issues. | Full support and escalation acceptance evidence. |
| R9 | Romanian website labels, RON pricing and baseline locale recorded. | Romanian outbound templates and business-user settings. |

| Cross-cutting area | Verified progress | Remaining acceptance |
|---|---|---|
| Data and record management | Standard relationships and project fields documented. Both Account types are active. | Advanced duplicate handling, delivery evidence and Asset serial uniqueness. |
| Layouts and Lightning pages | Lead, Account, Quote and Order sales layouts configured. | Verify assignments, related lists and actions for intended users. |
| Permissions | Project permission sets are implemented and acceptance runs used an administrator. | Verify Sales, Fulfillment and Service access and denials. |
| Customer communication and inventory UI | Website intake and Quote PDF verified. Email review simulated. | Verify bidirectional communication and structured inventory responses. |

See the [Day 1 checkpoint](checkpoints/2026-12-02.md) for scenario links and remaining verification.
