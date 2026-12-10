# AST-01 mock fulfillment

The Salesforce Screen Flow processes one shipment JSON object and displays the outcome, the number of new Assets, and the total registered for that shipment. It leaves Orders in Draft. The synthetic bike-dev Orders use `DEMO-RETAIL-001` for one EB-003 and `DEMO-FLEET-001` for eight EB-003 plus eight SV-002.

## Launch in bike-dev

1. Assign **Bike Sales Fulfillment** to the operator. Their existing permissions must allow reading Orders, Order Products, and Products and viewing the selected Order. They also need existing Asset read access to inspect the registered records.
2. In the authenticated bike-dev Lightning browser, open `/flow/Bike_Sales_Process_Shipment` on the same host as Salesforce. **Setup → Flows → Bike Sales Process Shipment → Run** is the admin launch path.
3. Paste one fixture into **Shipment JSON**, then select **Process Shipment**. For an Order-context check, launch `/flow/Bike_Sales_Process_Shipment?recordId=<OrderId>`. The service checks that the JSON reference resolves to that exact Order.

The Flow URL keeps the shared Order layout and record page out of this deployment. David can verify the result screens and the links on the registered records in bike-dev.

## Local JSON shape

The header contains `orderReference`, `shipmentId`, `status`, `estimatedDeliveryDate`, `actualDeliveryDate` and `trackingNumber`. Use `YYYY-MM-DD` dates. `Delivered` requires an actual delivery date. Other statuses return a skip outcome without persisting a shipment.

The local mock uses `items[]` with `sku`, `quantityOrdered`, `quantityDelivered` and `serialNumbers`. Ordered quantity is the full Salesforce Order Product quantity. Delivered quantity is the quantity in this shipment. A SKU must match one Order Product. Bikes and E-Bikes require a serial for each delivered unit. Services and Parts use an empty serial array.

The shipment ledger uses the trimmed, uppercased shipment ID as a unique key. Its fingerprint includes the resolved Order, shipment header, quantities, and serials. JSON formatting and item or serial array order can change on replay. Each delivery line looks up the source Order Product and inherits its Order link through the shipment. Each bike Asset links to its delivery line and stores the original serial capitalization. The case-insensitive unique project key uses the trimmed, uppercased serial.

## Fixture order and expected results

Run these in order against an unused ledger. The last column counts new Assets for each submission.

| Fixture | Expected result | New Assets |
|---|---|---:|
| `retail-in-transit.json` | Skipped | 0 |
| `retail-delivered.json` | Retail 1 of 1 | 1 |
| `retail-delivered.json` again | Identical replay, one Asset already registered | 0 |
| `retail-conflicting-replay.json` | Rejected because the existing shipment has a different tracking number | 0 |
| `fleet-duplicate-serial.json` | Rejected because the serial belongs to the Retail Asset | 0 |
| `fleet-serial-count-mismatch.json` | Rejected because two delivered bicycles have only one serial | 0 |
| `fleet-delivered-3.json` | Fleet 3 of 8 | 3 |
| `fleet-over-delivery.json` | Rejected because 3 prior plus 6 would exceed 8 | 0 |
| `fleet-delivered-5.json` | Fleet remaining 5 of 8 | 5 |
| `fleet-service-delivered.json` | Eight service units recorded on one delivery line | 0 |

Expected incremental totals after the run are four shipment headers, four delivery lines, and nine Assets. The rejection, skip, and replay submissions leave the running counts unchanged. Inspect the Retail and Fleet Asset Account and Product links, each Asset's Quantity of 1, and its delivery line and Order Product links. Repeat the Order-context launch with a deliberately different Order to verify rejection.

## Deployment and acceptance

On December 10, deployment `0Afbm00000rwGsHCAU` succeeded in bike-dev with 24 components and all seven Apex tests passing. The deployment used `manifest/ast-01.xml` with `RunSpecifiedTests` and `BikeSalesShipmentServiceTest`.

David owns the manual Flow and intended-user permission checks. Two independent Salesforce transactions are still needed to exercise same-Order lock contention and simultaneous claims on the same serial across Orders.
