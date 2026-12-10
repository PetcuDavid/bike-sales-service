const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const test = require('node:test');

const root = join(__dirname, '../../..');
const readFixture = (name) => readFileSync(join(__dirname, name), 'utf8');
const catalog = JSON.parse(readFileSync(join(root, 'data/seed/day-1-fleet.json'), 'utf8'));
const catalogSkus = new Set(catalog.products.map(({ code }) => code));
const validPayload = readFixture('inventory-response.json');

function parseResponse(raw) {
    const response = JSON.parse(raw);
    assert.ok(Array.isArray(response), 'Expected an array of inventory observations');
    const bySku = new Map();
    for (const observation of response) {
        assert.deepEqual(Object.keys(observation).sort(), ['availableQuantity', 'observedAt', 'sku']);
        const { sku, availableQuantity, observedAt } = observation;
        assert.ok(catalogSkus.has(sku), 'Expected an existing catalog SKU');
        assert.ok(!bySku.has(sku), 'Expected one observation per SKU');
        assert.ok(Number.isSafeInteger(availableQuantity) && availableQuantity >= 0, 'Expected a nonnegative integer');
        assert.equal(typeof observedAt, 'string', 'Expected a UTC timestamp');
        const match = observedAt.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z$/);
        assert.ok(match, 'Expected an ISO 8601 UTC timestamp');
        const expected = match[1] ? observedAt : observedAt.replace('Z', '.000Z');
        assert.equal(new Date(observedAt).toISOString(), expected, 'Expected a real calendar date and time');
        bySku.set(sku, observation);
    }
    return bySku;
}

test('valid response matches the Salesforce Static Resource and catalog', () => {
    const resource = join(root, 'force-app/main/default/staticresources/Bike_Sales_Inventory_Mock.resource');
    assert.equal(readFileSync(resource, 'utf8'), validPayload);
    assert.equal(parseResponse(validPayload).size, 3);
});

for (const { sku, requestedQuantity, expected } of JSON.parse(readFixture('stock-checks.json'))) {
    test(expected, () => {
        assert.ok(Number.isSafeInteger(requestedQuantity) && requestedQuantity > 0);
        const observation = parseResponse(validPayload).get(sku);
        if (expected === 'unknown SKU') {
            assert.ok(!observation && !catalogSkus.has(sku));
        } else {
            assert.ok(observation);
            const { availableQuantity } = observation;
            const outcome = availableQuantity === 0
                ? 'out of stock'
                : availableQuantity < requestedQuantity ? 'insufficient stock' : 'available';
            assert.equal(outcome, expected);
        }
    });
}

for (const { case: label, response } of JSON.parse(readFixture('invalid-fields.json'))) {
    test(`rejects ${label}`, () => {
        assert.throws(() => parseResponse(JSON.stringify(response)), assert.AssertionError);
    });
}

test('rejects malformed JSON before field validation', () => {
    assert.throws(() => parseResponse(readFixture('malformed-response.txt')), SyntaxError);
});
