import { loadInventory } from './inventoryProvider.js';

const LABELS = {
    loading: 'Checking inventory',
    available: 'Available',
    outOfStock: 'Out of stock',
    insufficient: 'Insufficient stock',
    unknownSku: 'Unknown SKU',
    invalidPayload: 'Invalid inventory response',
    unavailable: 'Inventory unavailable'
};

export function validRequestedQuantity(value) {
    if (typeof value !== 'string' && typeof value !== 'number') {
        return false;
    }
    const quantity = Number(value);
    return Number.isSafeInteger(quantity) && quantity > 0;
}

export async function checkInventory(resourceUrl, request, showResult) {
    showResult({ ...request, status: 'loading', label: LABELS.loading });
    const response = await loadInventory(resourceUrl);
    let status = response.status;
    const observation = response.inventory?.get(request.sku);
    if (status === 'loaded') {
        if (!observation) {
            status = 'unknownSku';
        } else if (observation.availableQuantity === 0) {
            status = 'outOfStock';
        } else {
            status = observation.availableQuantity < request.requestedQuantity ? 'insufficient' : 'available';
        }
    }
    showResult({ ...request, status, label: LABELS[status], observation });
}
