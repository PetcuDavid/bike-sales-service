const INVENTORY_TIMEOUT_MS = 10000;
const UTC_TIMESTAMP = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z$/;

function isObservationTime(value) {
    const match = typeof value === 'string' && value.match(UTC_TIMESTAMP);
    if (!match) {
        return false;
    }
    const date = new Date(value);
    const expected = match[1] ? value : value.replace('Z', '.000Z');
    return Number.isFinite(date.valueOf()) && date.toISOString() === expected;
}

function parseInventory(body) {
    const rows = JSON.parse(body);
    if (!Array.isArray(rows)) {
        throw new TypeError('Expected an array of inventory observations.');
    }

    const inventory = new Map();
    for (const row of rows) {
        if (!row || Object.keys(row).length !== 3) {
            throw new TypeError('Expected one SKU, quantity, and observation time per row.');
        }
        const { sku, availableQuantity, observedAt } = row;
        if (
            typeof sku !== 'string' || !sku || sku !== sku.trim() || inventory.has(sku) ||
            !Number.isSafeInteger(availableQuantity) || availableQuantity < 0 ||
            !isObservationTime(observedAt)
        ) {
            throw new TypeError('Invalid inventory observation.');
        }
        inventory.set(sku, { availableQuantity, observedAt });
    }
    return inventory;
}

export async function loadInventory(resourceUrl) {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), INVENTORY_TIMEOUT_MS);
    let body;
    try {
        const response = await fetch(resourceUrl, { signal: controller.signal });
        if (!response.ok) {
            return { status: 'unavailable' };
        }
        body = await response.text();
    } catch {
        return { status: 'unavailable' };
    } finally {
        clearTimeout(timeout);
    }

    try {
        return { status: 'loaded', inventory: parseInventory(body) };
    } catch {
        return { status: 'invalidPayload' };
    }
}
