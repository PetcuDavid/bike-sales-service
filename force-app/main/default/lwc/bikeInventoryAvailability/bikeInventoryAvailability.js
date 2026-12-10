import { LightningElement, api, wire } from 'lwc';
import { getRelatedListRecords } from 'lightning/uiRelatedListApi';
import inventoryResource from '@salesforce/resourceUrl/Bike_Sales_Inventory_Mock';
import { checkInventory, validRequestedQuantity } from './inventoryCheck.js';

const QUOTE_FIELDS = [
    'QuoteLineItem.Id',
    'QuoteLineItem.LineNumber',
    'QuoteLineItem.Quantity',
    'QuoteLineItem.Product2.ProductCode'
];

export default class BikeInventoryAvailability extends LightningElement {
    @api objectApiName;
    currentRecordId;
    quoteLines;
    quoteLinesError = false;
    hasMoreQuoteLines = false;
    selectedLineId;
    manualSku = '';
    requestedQuantity;
    result;
    checkId = 0;

    @api
    get recordId() {
        return this.currentRecordId;
    }

    set recordId(value) {
        if (value !== this.currentRecordId) {
            this.currentRecordId = value;
            this.quoteLines = undefined;
            this.quoteLinesError = false;
            this.hasMoreQuoteLines = false;
            this.manualSku = '';
            this.selectLine(undefined);
        }
    }

    get isQuote() {
        return this.objectApiName === 'Quote';
    }

    get quoteId() {
        return this.isQuote ? this.recordId : undefined;
    }

    get quoteLinesLoading() {
        return !this.quoteLines && !this.quoteLinesError;
    }

    get hasQuoteLines() {
        return Boolean(this.quoteLines?.length);
    }

    get showInputs() {
        return !this.isQuote || this.hasQuoteLines;
    }

    get quoteOptions() {
        return this.quoteLines?.map(line => ({
            label: `${line.number} · ${line.sku || 'SKU unavailable'} · Qty ${line.quantity}`,
            value: line.id
        }));
    }

    get selectedLine() {
        return this.quoteLines?.find(line => line.id === this.selectedLineId);
    }

    get sku() {
        return this.isQuote ? this.selectedLine?.sku || '' : this.manualSku;
    }

    get missingQuoteSku() {
        return this.isQuote && this.selectedLineId && !this.sku;
    }

    get quoteInputDisabled() {
        return this.isQuote && !this.sku;
    }

    get isChecking() {
        return this.result?.status === 'loading';
    }

    get checkDisabled() {
        return this.quoteInputDisabled || this.isChecking;
    }

    @wire(getRelatedListRecords, {
        parentRecordId: '$quoteId',
        relatedListId: 'QuoteLineItems',
        fields: QUOTE_FIELDS,
        pageSize: 1999
    })
    receiveQuoteLines({ data, error }) {
        if (data) {
            const previous = this.selectedLine;
            this.quoteLinesError = false;
            this.hasMoreQuoteLines = Boolean(data.nextPageToken);
            this.quoteLines = data.records.map(record => ({
                id: record.id,
                number: record.fields.LineNumber.value,
                sku: record.fields.Product2?.value?.fields?.ProductCode?.value?.trim() || '',
                quantity: record.fields.Quantity.value
            }));
            const updated = this.selectedLine;
            if (previous && (!updated || updated.sku !== previous.sku || updated.quantity !== previous.quantity)) {
                this.selectLine(updated);
            }
        } else if (error) {
            this.quoteLines = undefined;
            this.quoteLinesError = true;
            this.hasMoreQuoteLines = false;
            this.selectLine(undefined);
        }
    }

    handleQuoteLineChange(event) {
        this.selectLine(this.quoteLines.find(line => line.id === event.detail.value));
        this.refs.quantity?.setCustomValidity('');
    }

    selectLine(line) {
        this.selectedLineId = line?.id;
        this.requestedQuantity = line?.quantity;
        this.clearResult();
    }

    handleSkuChange(event) {
        this.manualSku = event.target.value;
        event.target.setCustomValidity('');
        this.clearResult();
    }

    handleQuantityChange(event) {
        this.requestedQuantity = event.target.value;
        event.target.setCustomValidity('');
        this.clearResult();
    }

    clearResult() {
        this.checkId += 1;
        this.result = undefined;
    }

    async handleCheck() {
        const sku = this.sku.trim();
        const quantityInput = this.refs.quantity;
        const skuInput = this.refs.sku;
        quantityInput.setCustomValidity(
            validRequestedQuantity(this.requestedQuantity) ? '' : 'Enter a positive whole number.'
        );
        if (!this.isQuote) {
            skuInput.setCustomValidity(sku ? '' : 'Enter a SKU.');
            skuInput.reportValidity();
        }
        quantityInput.reportValidity();
        if (!sku || !quantityInput.checkValidity()) {
            return;
        }

        const checkId = ++this.checkId;
        await checkInventory(
            inventoryResource,
            { sku, requestedQuantity: Number(this.requestedQuantity) },
            result => {
                if (checkId === this.checkId) {
                    this.result = result;
                }
            }
        );
    }
}
