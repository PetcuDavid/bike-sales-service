# Inventory response fixtures

The [INT-01 inventory fixtures](int-01/README.md) define the JSON response, request scenarios, and invalid payloads. The Inventory Availability component loads the valid response from the `Bike_Sales_Inventory_Mock` Static Resource. Use the sales and service scenarios from the [test plan](../../docs/test-plan.md).

Fixtures do not model real network access, stock allocation, shipping, invoicing or credential handling. Keep transport behind a small loading boundary so INT-05 can add a provider once its purpose, contract, access and availability are known.

AST-01 shipment payloads and the manual acceptance sequence are in [mock fulfillment](ast-01/README.md).
