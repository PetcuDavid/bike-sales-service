# Inventory response fixtures

INT-01 defines a small internal mock response schema using the project catalog codes. Suggested fields for review are product code, availability, nonnegative available quantity, and observation timestamp. Label fixtures and UI as mock. Keep these records separate from Salesforce seed data.

Begin with a Static Resource so the LWC can load and parse stable JSON in either workflow. Include fixture cases for available, out of stock, insufficient stock, unknown code, omitted/invalid fields and malformed JSON. Inject an unavailable provider outcome separately from a zero-stock response. Include a compatible replacement outcome if INT-04 ships. Use sales and service tests from the [test plan](../../docs/test-plan.md).

Fixtures do not model real network access, stock allocation, shipping, invoicing or credential handling. Keep transport behind a small loading boundary so INT-05 can add a provider once its purpose, contract, access and availability are known.

AST-01 shipment payloads and the manual acceptance sequence are in [mock fulfillment](ast-01/README.md).
