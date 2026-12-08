# Data model

## Core records

The minimum fields below are project workflow requirements. Salesforce can also enforce its own platform requirements.

| Stage and owner | Standard fields, types and relationships | Required point and record identity |
|---|---|---|
| Website inquiry and manual review · Sales | `Lead.LastName`, `FirstName`, `Company` (text), `Email` (email), `Phone` (phone), `Description` (long text), `LeadSource` and `Status` (picklists), `OwnerId` (user or queue). `Task.WhoId` can link a review to the Lead. | Website requires first name, last name, email, inquiry and a segment. Company is required for Fleet and blank for Retail. The Sales Rep checks contactability, a sales need and duplicates before conversion. Use normalized email to review possible duplicate open Leads within the same segment. [SAL-01 plan](#sal-01-intake-and-conversion) |
| Customer and conversion · Sales | Fleet uses `Account` with `Business_Account`, `Contact.AccountId` (lookup), and `Opportunity.AccountId` (lookup). Retail uses `Account` with `PersonAccount`, `PersonEmail` (email), and the platform-managed `PersonContactId` (reference) when an actual Contact lookup requires it. | Fleet matches the reviewed business name and contact email within that Account. Retail matches normalized PersonEmail. Multiple or conflicting matches pause conversion for review. The match keys are review criteria, with Salesforce record relationships as the durable links. |
| Catalog and Opportunity · Sales | `Product2.ProductCode` (text), `Family` (picklist) and `IsActive` (checkbox). `Pricebook2` and `PricebookEntry` link a product to a book and a currency amount. `Opportunity.StageName` (picklist), `CloseDate` (date), and `Pricebook2Id` (lookup). `OpportunityLineItem` uses `OpportunityId`, `PricebookEntryId` (lookups), `Quantity` (number) and `UnitPrice` (currency). | Create the deal at conversion, confirm stage and close date, then select Fleet or Retail before adding lines. Catalog identity is ProductCode. Price identity is product, book and currency where exposed. Look up the Standard Price Book by `IsStandard`. |
| Quote · Sales | `Quote.OpportunityId` and `Pricebook2Id` (lookups), `Name` (text), `QuoteNumber` (generated text), `Status` (picklist) and `ExpirationDate` (date). Each `QuoteLineItem` links to the Quote and price entry and records quantity and unit price. | A draft is linked to a priced Opportunity. Create a separate Quote record for each revision and retain its lines. `Quote.Id` identifies the accepted version. Sync one active Quote and record the customer decision before handoff. Exact status transitions and send-time requirements belong to QUO-02/03. |
| Order · Fulfillment | Standard `Order.AccountId`, `Pricebook2Id`, `EffectiveDate`, `Status` and `OrderReferenceNumber`. Project lookups `Source_Quote__c` and `Source_Opportunity__c` link the accepted Quote and its Opportunity. `OrderItem` links to its Order and compatible price entry and stores quantity and unit price. | Salesforce creates one Draft Order per accepted project Quote. The Flow writes the canonical 18-character Quote ID to the unique `Order.Source_Quote_Key__c`. `OrderReferenceNumber` can hold the later external fulfillment reference. |
| Delivered bicycle · Fulfillment | `Asset.AccountId`, `ContactId` and `Product2Id` (lookups), `SerialNumber` (text) and `Status` (picklist). The checked schema has no `Asset.OrderProductId`. | Create one Asset per bicycle after confirmed delivery, including partial delivery. Match customer, product and normalized serial evidence against the delivered line. AST-01 must confirm serial uniqueness scope and whether an additional unique key or source-line reference is needed. |
| Service boundary · Customer Service | `Case.AccountId`, `ContactId` and `AssetId` (lookups), `Subject` (text), standard `Origin`, `Status`, `Type` and `Reason` (picklists). `Task.WhatId` can reference the Case, with `Status` (picklist) and `ActivityDate` (date). Native email can be recorded through `EmailMessage` where applicable. | Intake can proceed without an identified Asset. Add the customer and Asset link when confirmed. SRV-01–03 own the mapping of setup, compatibility, faults, returns and warranty to the actual fields, statuses, routing and closure gates. |

Use the existing Master Lead record type and both Account record types. Reuse Opportunity Stage and Case Status as starting points. Consider additional record types and processes only if segment-specific stages, categorization or layouts require them. Keep optional compatibility separate.

## SAL-01 intake and conversion

- The Romanian website requires segment, first name, last name, email and description. Phone and city are optional. Web-to-Lead sets Lead Source to Web. The form requires Company for Fleet and clears and omits it for Retail. The restricted `Lead.Customer_Segment__c` picklist and `Lead.Project_Company_By_Segment` enforce the segment rules in Salesforce.
- The active Standard assignment rule routes Fleet and Retail to `Bike_Sales_Intake` before the existing unrelated entries. The user takes ownership, records the review activity and checks `Lead.Project_Qualified__c`. `Lead.Project_Require_Qualification` blocks conversion of unqualified project Leads. The layout retains Convert and the process uses the existing Lead statuses.
- Native conversion maps Fleet to Business Account, Contact and optional Opportunity, and Retail with blank Company to Person Account and optional Opportunity. Reuse an existing customer after reviewing matches. Select the corresponding Price Book for any new Opportunity.
- David manually verified both paths using an administrator acting as Sales Rep. See the [December 8 checkpoint](checkpoints/2026-12-08.md) for evidence, remaining access checks and the open duplicate-management follow-up.

## DAT-01 design verification

The existing Fleet records support the Lead-to-Quote relationships and RON 41,500 total. The existing Retail Person Account and RON 9,250 Opportunity support the Retail Account, Email and pricing relationships. David subsequently verified native Retail Lead conversion. Reviewed the remaining relationships against the org’s standard field schema and walked a design example from accepted Quote through Order, two serialized deliveries, Case and troubleshooting Task. Order, Asset and Case behavior in this walkthrough is planned. The approval, delivery acknowledgment, service statuses, queue rules and closure evidence remain implementation decisions under their existing issues.

## Optional compatibility metadata

- Optional `Bike_Configuration__c` pairs bicycle product and revision. One configuration can be used by multiple Assets.
- Optional `Part_Compatibility__c` belongs to a configuration and links required and approved substitute `Product2` records. Example: EB-003 revision A can use Display A2 in place of Display A.
- Optional `Case_Part__c` belongs to the Case and has a required part, quantity, resolution state and at most one selected match. A retained stock check is an observation.

See the [seed plan](../data/seed/README.md) for record dependencies and relationship resolution.
