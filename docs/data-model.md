# Data model

## Core records

The minimum fields below are project workflow requirements. Salesforce can also enforce its own platform requirements.

| Stage and owner | Standard fields, types and relationships | Required point and record identity |
|---|---|---|
| Website inquiry and manual review · Sales | `Lead.LastName`, `FirstName`, `Company` (text), `Email` (email), `Phone` (phone), `Description` (long text), `LeadSource` and `Status` (picklists), `OwnerId` (user or queue). `Task.WhoId` can link a review to the Lead. | Website requires last name, email, inquiry and a segment. Company is required for Fleet and blank for Retail. The Sales Rep checks contactability, a sales need and duplicates before conversion. Use normalized email to review possible duplicate open Leads within the same segment. [SAL-01 plan](#sal-01-implementation-plan) |
| Customer and conversion · Sales | Fleet uses `Account` with `Business_Account`, `Contact.AccountId` (lookup), and `Opportunity.AccountId` (lookup). Retail uses `Account` with `PersonAccount`, `PersonEmail` (email), and the platform-managed `PersonContactId` (reference) when an actual Contact lookup requires it. | Fleet matches the reviewed business name and contact email within that Account. Retail matches normalized PersonEmail. Multiple or conflicting matches pause conversion for review. The match keys are review criteria, with Salesforce record relationships as the durable links. |
| Catalog and Opportunity · Sales | `Product2.ProductCode` (text), `Family` (picklist) and `IsActive` (checkbox). `Pricebook2` and `PricebookEntry` link a product to a book and a currency amount. `Opportunity.StageName` (picklist), `CloseDate` (date), and `Pricebook2Id` (lookup). `OpportunityLineItem` uses `OpportunityId`, `PricebookEntryId` (lookups), `Quantity` (number) and `UnitPrice` (currency). | Create the deal at conversion, confirm stage and close date, then select Fleet or Retail before adding lines. Catalog identity is ProductCode. Price identity is product, book and currency where exposed. Look up the Standard Price Book by `IsStandard`. |
| Quote · Sales | `Quote.OpportunityId` and `Pricebook2Id` (lookups), `Name` (text), `QuoteNumber` (generated text), `Status` (picklist) and `ExpirationDate` (date). Each `QuoteLineItem` links to the Quote and price entry and records quantity and unit price. | A draft is linked to a priced Opportunity. Create a separate Quote record for each revision and retain its lines. `Quote.Id` identifies the accepted version. Sync one active Quote and record the customer decision before handoff. Exact status transitions and send-time requirements belong to QUO-02/03. |
| Order · Fulfillment | `Order.AccountId` and `Pricebook2Id` (lookups), `EffectiveDate` (date), `Status` (picklist) and `OrderReferenceNumber` (text). The connected org exposes no `Order.QuoteId` or `Order.OpportunityId` in the checked schema. `OrderItem` links to its Order and compatible price entry with numeric quantity and currency unit price. | Create one Order per accepted Quote. Proposed for ORD-02 is `Order.Source_Quote_Key__c`, unique text of length 18, populated by the handoff Flow with the accepted Quote ID. It provides source traceability and prevents a duplicate Order on retry. Capture the external reference in `OrderReferenceNumber` once the external contract is agreed. |
| Delivered bicycle · Fulfillment | `Asset.AccountId`, `ContactId` and `Product2Id` (lookups), `SerialNumber` (text) and `Status` (picklist). The checked schema has no `Asset.OrderProductId`. | Create one Asset per bicycle after confirmed delivery, including partial delivery. Match customer, product and normalized serial evidence against the delivered line. AST-01 must confirm serial uniqueness scope and whether an additional unique key or source-line reference is needed. |
| Service boundary · Customer Service | `Case.AccountId`, `ContactId` and `AssetId` (lookups), `Subject` (text), standard `Origin`, `Status`, `Type` and `Reason` (picklists). `Task.WhatId` can reference the Case, with `Status` (picklist) and `ActivityDate` (date). Native email can be recorded through `EmailMessage` where applicable. | Intake can proceed without an identified Asset. Add the customer and Asset link when confirmed. SRV-01–03 own the mapping of setup, compatibility, faults, returns and warranty to the actual fields, statuses, routing and closure gates. |

Use the existing Master Lead record type and both Account record types. Reuse Opportunity Stage and Case Status as starting points. Consider additional record types and processes only if segment-specific stages, categorization or layouts require them. Keep optional compatibility separate.

## SAL-01 implementation plan

### Layout and metadata

On December 8 the Lead Metadata API returned `Lead-Lead Layout` with `Company` set to `Edit`. The UI API separately returned `required: false` for Company on the connected administrator’s create layout. The field is also optional in the object schema. The developer had seen Company marked required during manual inspection. Check the intended Sales Rep’s effective create layout if the UI still requires it. Keep Company optional at schema level and leave the shared layout unchanged for initial intake.

| Artifact or setting | Proposed change for implementation |
|---|---|
| `Lead.Customer_Segment__c` · CustomField | Create one restricted picklist, values `Fleet` and `Retail`, with no default and no global requiredness. The website requires it. The field lets Salesforce enforce Fleet Company and blank Retail Company independently of the submitted Company value, and identifies project Leads without relying on the shared `Web` source. Give the intended Sales Rep access through the applicable permission set. Keep the segment on Lead. |
| `Lead.Project_Company_By_Segment` · ValidationRule | Show “Enter a company for Fleet inquiries. Leave Company blank for Retail.” at Company. Reject blank or whitespace-only Fleet Company and any populated Retail Company. Legacy Leads with a blank project segment remain outside the rule. |
| Website inquiry HTML and Web-to-Lead Setup | Verify the switch, default creator and owner before sending test data. Generate the form from this org with the named fields and generated mapping for the segment picklist. Use the approved demo host, return URL and Salesforce’s supported spam controls. Keep the org-specific generated identifiers in deployment configuration or an ignored copy. |
| `AssignmentRules:Lead` · conditional | Keep the current active rule and its country-based entries. Test actual ownership first. If routing is needed, add a segment-scoped entry before any conflicting entry within the existing active rule, with an agreed Sales Rep or Lead queue. Preserve the unrelated routes and verify an unrelated Lead still follows its prior routing. |
| Lead Status, Lead record types and conversion mappings | Reuse the four active statuses and standard mappings. Today’s manual gate uses the review record. Revisit a distinct `Qualified` value only if acceptance requires a Salesforce-enforced gate or reporting needs a separate stage. Protect the current Lead process if adding it later. The developer inspected the existing custom fields and found no custom Lead conversion mappings. |

Proposed validation formula:

```text
OR(
    AND(
        ISPICKVAL(Customer_Segment__c, "Fleet"),
        ISBLANK(TRIM(Company))
    ),
    AND(
        ISPICKVAL(Customer_Segment__c, "Retail"),
        NOT(ISBLANK(Company))
    )
)
```

In DX source, use `objects/Lead/fields/Customer_Segment__c.field-meta.xml` and `objects/Lead/validationRules/Project_Company_By_Segment.validationRule-meta.xml`. Give the intended Sales Rep field access and verify the segment in their intake list. If the Rep needs to edit it on the Lead record, expose the optional field on the layout assigned to that user and preserve the existing Company behavior for other users.

### Intake, qualification and mapping

1. Publish one small website form. Require segment, last name, email and inquiry text. First name and phone are optional. Post `LeadSource = Web`. For Fleet require trimmed Company. For Retail clear and omit Company, including after switching from Fleet. Use the existing default initial Status, `Open - Not Contacted`.
2. The Sales Rep reviews the inquiry and any customer email manually and records a linked activity or Task with the review outcome. Use `Working - Contacted` after contact. Before conversion, confirm the segment, usable contact information, a concrete sales need, and a resolved match or a new customer. Leave unresolved inquiries open and use `Closed - Not Converted` when disqualified. Use `Closed - Converted` through native conversion. Add no `Qualification_Notes__c` field because the review belongs in Activities.
3. Keep the native conversion mappings. Fleet Company supplies Account name and the relationship context. First name, last name, email and phone map to the Fleet Contact or the Retail Person Account as applicable. Preserve the inquiry on the Lead and use the native Contact Description mapping where it applies. Check mapped values on newly created and matched records, since matching may preserve existing values. Select the corresponding Price Book after conversion before adding products. [Salesforce standard field mapping](https://help.salesforce.com/s/articleView?id=sales.lead_conversion_mapping.htm&language=en_US&type=5) · [Blank Company behavior](https://help.salesforce.com/s/articleView?id=000171026&language=en_US&type=1)
4. Reuse the existing duplicate rules as candidate detection. For Fleet confirm the Business Account first, then Contact email within that Account. For Retail review matches by PersonEmail. Normalize email case and surrounding whitespace for review and treat matching company names as candidates. Pause on conflicting matches and let the Sales Rep select a confirmed customer through native conversion. No automatic merge is part of this design.

### Acceptance checks for implementation

- Submit Fleet and Retail from the real form. Check source, default status, owner, segment and inquiry. Verify Fleet Company is stored and Retail Company stays blank. Try Fleet with spaces only and Retail with a populated Company. Confirm rejection through both the form and Salesforce for records marked with the project segment. Check a blank-segment legacy Lead is unaffected.
- As a Sales Rep, review and log a synthetic email or approved simulation. Exercise an unqualified inquiry, an unambiguous duplicate and an ambiguous match. The unqualified and ambiguous inquiries remain unconverted during this test. Any desired technical enforcement is a separate decision.
- Convert qualified Fleet to Business Account, Contact and Opportunity. Convert qualified Retail to Person Account and Opportunity. Verify Email and ownership, then apply Fleet and Retail pricing and check the same catalog SKU in each. Record the test evidence on SAL-01 and B2C-01.

## DAT-01 design verification

The existing Fleet records support the Lead-to-Quote relationships and RON 41,500 total. The existing Retail Person Account and RON 9,250 Opportunity support the Retail Account, Email and pricing relationships. Native Retail Lead conversion remains an implementation test. Reviewed the remaining relationships against the org’s standard field schema and walked a design example from accepted Quote through Order, two serialized deliveries, Case and troubleshooting Task. Order, Asset and Case behavior in this walkthrough is planned. The approval, delivery acknowledgment, service statuses, queue rules and closure evidence remain implementation decisions under their existing issues.

## Optional compatibility metadata

- Optional `Bike_Configuration__c` pairs bicycle product and revision. One configuration can be used by multiple Assets.
- Optional `Part_Compatibility__c` belongs to a configuration and links required and approved substitute `Product2` records. Example: EB-003 revision A can use Display A2 in place of Display A.
- Optional `Case_Part__c` belongs to the Case and has a required part, quantity, resolution state and at most one selected match. A retained stock check is an observation.

See the [seed plan](../data/seed/README.md) for record dependencies and relationship resolution.
