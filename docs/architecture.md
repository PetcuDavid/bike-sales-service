# Architecture

## Sales and fulfillment

The initial Fleet demo runs from a converted synthetic Lead to a Business Account, primary Contact, Opportunity and synced draft Quote totaling RON 41,500. A Quote PDF record exists. The initial Retail demo uses a Person Account and a Retail Opportunity totaling RON 9,250. Later Lead conversion evidence is recorded in the [December 8 checkpoint](checkpoints/2026-12-08.md).

`Bike_Sales_Opportunity_Assign_Pricebook` fills a blank Price Book when a new Opportunity has an Account marked Fleet (Business Account) or Retail (Person Account). It resolves the matching active, nonstandard Price Book by name. When no active match exists, the Price Book stays blank. `Opportunity.Project_Price_Book_Segment_Mismatch` reports a conflicting segment and Account type when a new Opportunity needs automatic pricing. Existing Opportunities and explicit Price Book selections are outside the assignment criteria.

Use the dedicated Lightning App and standard Salesforce sales records. Capture an inquiry as a Lead, qualify it, and convert it to the relevant customer records and Opportunity. Business Account plus Contact serves Fleet. Person Account serves Retail. Apply the appropriate price book before adding items. Activate standard prices before segment entries.

Capture customer decisions on Quotes and reflect them in Opportunity stages. Use standard synchronization for one active Quote at a time. Stop sync when retiring a version, preserve its lines, and sync the next version. Verify that edits to the Opportunity affect only the active version. Use explicit quote acceptance as the handoff trigger.

The Quote Versioning section exposes `Version_Number__c`, `Previous_Quote__c` and `Superseded__c`. A project Quote uses the dedicated nonstandard Fleet or Retail Price Book on the Quote or its Opportunity. Keep those names reserved for the project. `Bike_Sales_Quote_Initialize_Version` fills version 1 before saving the first Quote on an Opportunity if its version is blank. Sales numbers revisions and selects the predecessor manually. `Project_Require_Quote_Version` blocks acceptance of a project Quote with a blank or invalid version, so an unnumbered Quote cannot bypass the Order Flow on acceptance. `Project_Prevent_Superseded_Acceptance` continues to block numbered superseded Quotes.

David verified that creating a Quote from its Opportunity copies products and that switching sync to V2 preserved V1's products, prices and PDF. David confirmed automatic first-version initialization, valid-version enforcement, and the superseded-Quote guard. A revision request uses a new Quote with a manually assigned revision number. A Denied Quote creates no Order. Romanian quote outreach and the full Opportunity stage mapping remain open under QUO-03.

`Bike_Sales_Accepted_Quote_To_Order` runs synchronously on an update that changes a numbered Quote to Accepted. It checks that the Quote is current and synced, the Opportunity has an Account and the same active Price Book, and the lines reconcile to the accepted total. It creates a Draft Order using today's date and the org's single currency, RON. It copies the original price entries and quantities and writes Order Products as one collection. It reads the accepted total from the Quote by ID and retrieves the stored Order total after creating Order Products. The Flow reconciles both totals before setting the Opportunity to Closed Won.

The Source Quote lookup identifies the accepted version. `Order.Source_Quote_Key__c` stores its canonical 18-character Salesforce ID and is database-unique. A replay skips an existing Order. A competing insert that loses the unique-key race fails and rolls back. The immediate Flow blocks invalid data with a custom error, and unhandled database faults roll back the acceptance, Order and lines in the same transaction. [Salesforce Flow rollback behavior](https://help.salesforce.com/s/articleView?id=sf.flow_build_logic_fault_default.htm&language=en_US&type=5)

Undiscounted lines retain the agreed unit price. Discounted lines use the net unit price only when it reproduces the source line total at Order precision. The linked Quote retains discount detail. Separate taxes, shipping or other adjustments that cannot be represented block the handoff. Salesforce owns Draft creation. Use `Order.OrderReferenceNumber` for the external fulfillment reference when available. External fulfillment, activation, shipping, invoicing, Asset creation and delivery updates are outside this Flow.

The planned fulfillment workflow confirms delivery and registers one Asset per delivered bicycle with a serial number. AST-01 owns validation of the Order Product link, delivered quantity, serial uniqueness and replay. The diagram shows the implemented sales path through Draft Order and the planned delivery boundary.

```mermaid
flowchart TD
    Web[Romanian website inquiry] --> Lead[Web-to-Lead and Bike Sales Intake]
    Lead --> Qualify[Manual review, Activity and qualification]
    Qualify --> Convert{Native conversion}
    Convert --> Fleet[Business Account and Contact]
    Convert --> Retail[Person Account]
    Fleet --> Opportunity[New Opportunity with Fleet or Retail pricing]
    Retail --> Opportunity
    Opportunity --> Quote[Native Quote, line items, sync and PDF]
    Quote --> Decision{Customer decision recorded by Sales}
    Decision -->|Revision requested| Revision[Create numbered revision and preserve previous offer]
    Revision --> Quote
    Decision -->|Denied| Denied[No Order]
    Decision -->|Accepted current synced version| Order[Reconciled Draft Order and Order Products]
    Order --> Won[Opportunity Closed Won]
    Order -.-> Delivery[Planned fulfillment acknowledgment and delivery confirmation]
    Delivery -.-> Asset[Planned Asset per delivered bicycle serial]
```

## Service, communication and access

Let support open a Case before the Asset is known. Capture category, status, owner and next action, then identify the customer and bicycle by serial number. Route through queues and assignment rules and apply observable escalation criteria. Use Tasks for troubleshooting. Flow supports repair, replacement and return routing, outcome tracking and closure. Confirm the resolution before closing the Case.

Customer sales intake uses native Web-to-Lead. Customer email review has been simulated. Native Romanian quote email and proof of delivery remain open. Use synthetic recipient addresses and an approved test mailbox for live evidence. Keep template rendering, simulated messages and actual delivery evidence separate.

Provide task-specific record pages, layouts, record types and permissions. Review License availability before planning distinct test users. Use least privilege, including sharing, object and field access, queue membership and automation context. Add Apex only when Flow or platform features cannot reliably cover a verified need. Evaluate limits, bulk behavior, controlled faults, and sharing and CRUD/FLS checks where applicable. Use LWC for inventory UI.

## Inventory

Use a project Static Resource with JSON fixtures as the first integration. Keep loading/transport separate from parsing, validation and UI state in the LWC. The same product codes drive Salesforce and fixture lookups. Show stock checks before a quote is sent and before the service team commits to a repair or replacement. Mark the response as mocked and its allocation impact as a simulation. Stock checks may record an observation time and outcome when needed. The external system remains authoritative.

Keep the provider boundary ready for a future endpoint. Review its purpose, contract, availability, authentication, failure handling and access with the mentors before implementing any callout or selecting credentials/configuration. See [fixture plan](../data/mock/README.md).

If delivery capacity remains after the mandatory workflows are stable, match approved parts by Bike Configuration revision and required part, then check availability. A product with stock still needs an approved compatibility match.
