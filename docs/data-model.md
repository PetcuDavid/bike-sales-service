# Data model

## Standard objects

| Stage | Salesforce API objects | Direction and constraints to verify in the org |
|---|---|---|
| Customer | `Lead`, `Account`, `Contact`, `Opportunity` | Fleet converts to a Business Account, Contact and Opportunity. Retail converts to a Person Account and Opportunity. Use the platform-managed person contact relationship for contact lookups where required. |
| Catalog | `Product2`, `Pricebook2`, `PricebookEntry` | Each entry references one product and one book. A product or book can have many entries. Resolve the Standard Price Book dynamically and define Fleet and Retail books. Use stable project product codes. |
| Sales | `OpportunityLineItem`, `Quote`, `QuoteLineItem` | Opportunity has multiple product lines and quote versions. Sales lines use compatible price book entries and retain quantity and unit price. Preserve the accepted commercial snapshot. |
| Fulfillment | `Order`, `OrderItem` | Order belongs to the customer Account and has Order Products. Persist source Quote, Price Book and the handoff identity through supported standard linkage or justified project fields. |
| Installed product | `Asset` | Delivered bike has individual serial, Account, Product and Contact where applicable. An Order Product may deliver multiple serialized Assets. Review a proposed Order Product lookup where supported. |
| Service | `Case`, `Task`, `EmailMessage` where native email applies | Case can link Account, Contact and one identified Asset. An Asset may appear on many Cases. Record findings, case activities and communications. Permit incomplete identification at intake. |

## Proposed metadata

- Project fields for Lead qualification, quote version and decision evidence, order handoff and external reference, delivery or serial provenance, and Case triage, escalation and resolution. Confirm standard field overlap, API names and required states in DAT-01.
- Record types and business processes should support differences in Fleet, Retail and Service where they change behavior or UI. Identify necessary fields and picklist values on each type.
- Optional `Bike_Configuration__c` pairs bicycle product and revision. One configuration can be used by multiple Assets.
- Optional `Part_Compatibility__c` belongs to a configuration and links required and approved substitute `Product2` records. Example: EB-003 revision A can use Display A2 in place of Display A.
- Optional `Case_Part__c` belongs to the Case and has a required part, quantity, resolution state and at most one selected match. A retained stock check is an observation.

See the [seed plan](../data/seed/README.md) for record dependencies and relationship resolution.
