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

The Salesforce Static Resource `Bike_Sales_Inventory_Mock` contains the same JSON as `inventory-response.json`. The upcoming LWC can load it through `@salesforce/resourceUrl/Bike_Sales_Inventory_Mock`. These numbers are synthetic inventory observations.

From the repository root, run `node --test data/mock/int-01/inventory-fixtures.test.cjs` to validate the fixtures and confirm that the resource matches the valid response.
