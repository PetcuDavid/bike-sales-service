import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { loadInventory } from '../force-app/main/default/lwc/bikeInventoryAvailability/inventoryProvider.js';
import {
    checkInventory,
    validRequestedQuantity
} from '../force-app/main/default/lwc/bikeInventoryAvailability/inventoryCheck.js';

const resourceUrl = '/resource/Bike_Sales_Inventory_Mock';
const fixture = name => readFileSync(new URL(`../data/mock/int-01/${name}`, import.meta.url), 'utf8');
const validPayload = fixture('inventory-response.json');
const rows = new Map(JSON.parse(validPayload).map(row => [row.sku, row]));
const labels = {
    available: ['available', 'Available'],
    'out of stock': ['outOfStock', 'Out of stock'],
    'insufficient stock': ['insufficient', 'Insufficient stock'],
    'unknown SKU': ['unknownSku', 'Unknown SKU']
};
const defaultRequest = { sku: 'EB-003', requestedQuantity: 1 };

async function resultsFor(request = defaultRequest) {
    const results = [];
    await checkInventory(resourceUrl, request, result => results.push(result));
    return results;
}

test('provider reads the resource and preserves the observation, including zero stock', async t => {
    const getResource = t.mock.method(globalThis, 'fetch', async () => new Response(validPayload));
    const loaded = await loadInventory(resourceUrl);
    assert.equal(getResource.mock.calls[0].arguments[0], resourceUrl);
    assert.equal(getResource.mock.calls[0].arguments[1].method ?? 'GET', 'GET');
    assert.equal(loaded.status, 'loaded');
    assert.deepEqual(loaded.inventory.get('PT-001'), {
        availableQuantity: 0,
        observedAt: rows.get('PT-001').observedAt
    });
});

for (const { sku, requestedQuantity, expected } of JSON.parse(fixture('stock-checks.json'))) {
    test(`shows ${expected} for ${sku} × ${requestedQuantity}`, async t => {
        t.mock.method(globalThis, 'fetch', async () => new Response(validPayload));
        const [loading, result] = await resultsFor({ sku, requestedQuantity });
        const [status, label] = labels[expected];
        const row = rows.get(sku);
        assert.deepEqual(loading, { sku, requestedQuantity, status: 'loading', label: 'Checking inventory' });
        assert.deepEqual(result, {
            sku,
            requestedQuantity,
            status,
            label,
            observation: row && { availableQuantity: row.availableQuantity, observedAt: row.observedAt }
        });
    });
}

for (const { case: label, response } of JSON.parse(fixture('invalid-fields.json'))) {
    test(`reports invalid payload for ${label}`, async t => {
        t.mock.method(globalThis, 'fetch', async () => new Response(JSON.stringify(response)));
        const [, result] = await resultsFor();
        assert.equal(result.status, 'invalidPayload');
        assert.equal(result.label, 'Invalid inventory response');
        assert.equal(result.observation, undefined);
    });
}

test('reports invalid payload for malformed JSON', async t => {
    t.mock.method(globalThis, 'fetch', async () => new Response(fixture('malformed-response.txt')));
    const [, result] = await resultsFor();
    assert.equal(result.status, 'invalidPayload');
});

test('reports provider unavailable when the resource returns an HTTP error', async t => {
    t.mock.method(globalThis, 'fetch', async () => new Response(validPayload, { status: 503 }));
    const [, result] = await resultsFor();
    assert.equal(result.status, 'unavailable');
    assert.equal(result.label, 'Inventory unavailable');
    assert.equal(result.observation, undefined);
});

test('reports provider unavailable after a network error', async t => {
    t.mock.method(globalThis, 'fetch', async () => { throw new TypeError('Network error'); });
    const [, result] = await resultsFor();
    assert.equal(result.status, 'unavailable');
});

test('reports provider unavailable when the response body cannot finish loading', async t => {
    t.mock.method(globalThis, 'fetch', async () => ({
        ok: true,
        async text() {
            throw new TypeError('Body stream interrupted');
        }
    }));
    const [, result] = await resultsFor();
    assert.equal(result.status, 'unavailable');
});

test('keeps the loading result visible while the resource request is pending', async t => {
    let respond;
    t.mock.method(globalThis, 'fetch', () => new Promise(resolve => { respond = resolve; }));
    const results = [];
    const check = checkInventory(resourceUrl, defaultRequest, result => results.push(result.status));
    assert.deepEqual(results, ['loading']);
    respond(new Response(validPayload));
    await check;
    assert.deepEqual(results, ['loading', 'available']);
});

test('accepts only positive whole requested quantities', () => {
    for (const value of [1, '8', '2.0']) {
        assert.equal(validRequestedQuantity(value), true);
    }
    for (const value of ['', undefined, null, false, ' ', '1.5', 0, -1, NaN, Infinity, '9007199254740992']) {
        assert.equal(validRequestedQuantity(value), false);
    }
});
