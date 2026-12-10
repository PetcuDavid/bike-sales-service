# INT-01 mock inventory

A successful provider response is a JSON array with one observation per returned catalog SKU. Each observation contains:

| Field | Value |
|---|---|
| `sku` | Exact code from the project catalog, such as `EB-003`. |
| `availableQuantity` | Nonnegative safe integer in units. |
| `observedAt` | ISO 8601 UTC timestamp, such as `2026-12-10T08:00:00Z`. Milliseconds are optional. |

The consumer supplies a positive whole requested quantity. A matched SKU with zero units is **out of stock**. A positive quantity below the request is **insufficient stock**. A quantity that meets or exceeds the request is **available**. An absent SKU is **unknown**. A response with invalid fields or malformed JSON cannot provide an inventory result.

Provider unavailability is a loading or transport failure, such as a timeout, network failure, or failed HTTP response. Report **Inventory unavailable**. A valid zero-stock response means the provider reported zero units at the specified time.

| Fixture | Purpose |
|---|---|
| [inventory-response.json](inventory-response.json) | Valid synthetic observations for `EB-003`, `PT-001`, and `PT-002`. |
| [stock-checks.json](stock-checks.json) | Requests and expected results for available, zero stock, insufficient stock, and an intentionally unknown SKU. |
| [invalid-fields.json](invalid-fields.json) | Individually invalid responses for missing fields, wrong quantity types and ranges, and invalid timestamps. |
| [malformed-response.txt](malformed-response.txt) | Raw JSON payload with a trailing comma to exercise the parser failure. |

The Salesforce Static Resource `Bike_Sales_Inventory_Mock` contains the same JSON as `inventory-response.json`. The **Inventory Availability** Lightning component loads it through `@salesforce/resourceUrl/Bike_Sales_Inventory_Mock`. These numbers are synthetic inventory observations.

## Quote and Case record pages

In Lightning App Builder, edit a Quote record page and find **Inventory Availability** under **Custom**. After placing and activating it for the intended audience, select a Quote Line Item. The component shows the product's catalog SKU, prefills the line quantity, and lets the user adjust the requested quantity for the stock check. The Quote, its line items, line number and quantity, and the Product and Product Code must be readable by the operator. Lightning Data Service applies Salesforce access to those records and fields.

The same component is available on Case record pages. Coordinate placement with Ingrid. Case users enter the replacement SKU and requested quantity explicitly. They need access to the Case record page and the Static Resource through their authenticated Lightning session.

Use the [inventory deployment manifest](../../../manifest/inventory.xml) to deploy the component and the Static Resource together. The manifest contains only those two components.

From the repository root, run `node --test data/mock/int-01/inventory-fixtures.test.cjs tests/inventory-availability.test.mjs` to validate the fixtures, provider, and result states.
