# Architecture

## Sales and fulfillment

The initial Fleet demo runs from a converted synthetic Lead to a Business Account, primary Contact, Opportunity and synced draft Quote totaling RON 41,500. A Quote PDF record exists. The initial Retail demo uses a Person Account and a Retail Opportunity totaling RON 9,250. Later Lead conversion evidence is recorded in the [December 8 checkpoint](checkpoints/2026-12-08.md).

Use the dedicated Lightning App and standard Salesforce sales records. Capture an inquiry as a Lead, qualify it, and convert it to the relevant customer records and Opportunity. Business Account plus Contact serves Fleet. Person Account serves Retail. Apply the appropriate price book before adding items. Activate standard prices before segment entries.

Capture customer decisions on Quotes and reflect them in Opportunity stages. Use standard synchronization for one active Quote at a time. Stop sync when retiring a version, preserve its lines, and sync the next version. Verify that edits to the Opportunity affect only the active version. Use explicit quote acceptance as the handoff trigger.

The Quote Versioning section exposes `Version_Number__c`, `Previous_Quote__c` and `Superseded__c`. Sales enters these values manually and selects the predecessor from the same Opportunity. The validation rule `Project_Prevent_Superseded_Acceptance` blocks Accepted status when a numbered quote is marked superseded. David previously verified that creating a Quote from its Opportunity copies products, and that switching sync to V2 preserved V1's products, prices and PDF. Acceptance testing of the new fields and rule, quote outcomes, and outreach remain open under QUO-02 and QUO-03.

Use Flow to validate the acceptance transition and create an Order plus its lines from the accepted Quote. Derive a stable handoff key from the accepted transaction, backed by a unique field where supported. Verify action on replay, concurrent submissions, missing pricing, and line-creation faults. Use a single transaction with rollback or a recoverable, clearly flagged draft path. Choose the simplest verified design. External shipping, invoicing and inventory actions need a confirmed interface. A demo can record a synthetic external reference and delivery evidence in Salesforce.

Register one Asset per confirmed delivered bicycle with a serial number. Validate the order line and quantity before registration. A stable normalized identity must prevent duplicates on replay. Confirm the serial uniqueness scope before choosing the unique field. Model delivery evidence and source Order Product linkage when DAT-01 is finalized.

## Service, communication and access

Let support open a Case before the Asset is known. Capture category, status, owner and next action, then identify the customer and bicycle by serial number. Route through queues and assignment rules and apply observable escalation criteria. Use Tasks for troubleshooting. Flow supports repair, replacement and return routing, outcome tracking and closure. Confirm the resolution before closing the Case.

Use standard Lead intake, Case intake and Salesforce email features. Evaluate Web-to-Lead or a captured sample inquiry, and Email-to-Case or a simulated inbound case if routing and verification are unavailable. Use native quote and case email actions and Romanian templates. Evidence must distinguish actual delivery or receipt, template rendering, and simulated messages. Use synthetic recipient addresses. Any live end-to-end proof requires an approved test mailbox.

Provide task-specific record pages, layouts, record types and permissions. Review License availability before planning distinct test users. Use least privilege, including sharing, object and field access, queue membership and automation context. Add Apex only when Flow or platform features cannot reliably cover a verified need. Evaluate limits, bulk behavior, controlled faults, and sharing and CRUD/FLS checks where applicable. Use LWC for inventory UI.

## Inventory

Use a project Static Resource with JSON fixtures as the first integration. Keep loading/transport separate from parsing, validation and UI state in the LWC. The same product codes drive Salesforce and fixture lookups. Show stock checks before a quote is sent and before the service team commits to a repair or replacement. Mark the response as mocked and its allocation impact as a simulation. Stock checks may record an observation time and outcome when needed. The external system remains authoritative.

Keep the provider boundary ready for a future endpoint. Review its purpose, contract, availability, authentication, failure handling and access with the mentors before implementing any callout or selecting credentials/configuration. See [fixture plan](../data/mock/README.md).

If delivery capacity remains after the mandatory workflows are stable, match approved parts by Bike Configuration revision and required part, then check availability. A product with stock still needs an approved compatibility match.
