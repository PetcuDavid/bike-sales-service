public with sharing class BikeSalesShipmentService {
    public class Request {
        @InvocableVariable(label='Shipment JSON' required=true)
        public String shipmentJson;
        @InvocableVariable(label='Launching Order ID')
        public String recordId;
    }

    public class Outcome {
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
        @InvocableVariable public Integer assetsCreated;
        @InvocableVariable public Integer shipmentAssets;

        private Outcome(Boolean success, String message, Integer assetsCreated, Integer shipmentAssets) {
            this.success = success;
            this.message = message;
            this.assetsCreated = assetsCreated;
            this.shipmentAssets = shipmentAssets;
        }
    }

    private class Shipment {
        public String orderReference;
        public String shipmentId;
        public String status;
        public String estimatedDeliveryDate;
        public String actualDeliveryDate;
        public String trackingNumber;
        public List<Item> items;
    }

    private class Item {
        public String sku;
        public Decimal quantityOrdered;
        public Decimal quantityDelivered;
        public List<String> serialNumbers;
    }

    private class ShipmentException extends Exception {}

    @InvocableMethod(label='Register Bike Sales Shipment')
    public static List<Outcome> register(List<Request> requests) {
        List<Outcome> outcomes = new List<Outcome>();
        for (Request request : requests) {
            if (requests.size() != 1) {
                outcomes.add(new Outcome(false, 'Submit one shipment at a time.', 0, 0));
            } else if (!FeatureManagement.checkPermission('Bike_Sales_Process_Shipments')) {
                outcomes.add(new Outcome(false, 'The Bike Sales Fulfillment permission is required.', 0, 0));
            } else {
                outcomes.add(registerOne(request));
            }
        }
        return outcomes;
    }

    private static Outcome registerOne(Request request) {
        try {
            require(request != null && !String.isBlank(request.shipmentJson), 'Enter one shipment JSON object.');
            Shipment shipment = (Shipment) JSON.deserializeStrict(request.shipmentJson, Shipment.class);
            require(shipment != null && !String.isBlank(shipment.status), 'Enter a shipment status.');
            if (!'Delivered'.equalsIgnoreCase(shipment.status.trim())) {
                return new Outcome(true, 'Shipment skipped. Only Delivered shipments can register Assets.', 0, 0);
            }
            return new Ledger().register(shipment, request.recordId);
        } catch (JSONException error) {
            return new Outcome(false, 'Enter one valid shipment JSON object with the documented fields.', 0, 0);
        } catch (ShipmentException error) {
            return new Outcome(false, error.getMessage(), 0, 0);
        } catch (QueryException error) {
            return new Outcome(false, 'Could not read or lock the Order. Verify Order access and retry.', 0, 0);
        } catch (DmlException error) {
            String message = error.getDmlType(0) == StatusCode.DUPLICATE_VALUE
                ? 'A shipment or serial key is already in use. Verify the input and retry.'
                : 'Salesforce could not save the shipment. Review the shipment and Asset configuration.';
            return new Outcome(false, message, 0, 0);
        }
    }

    private static void require(Boolean condition, String message) {
        if (!condition) {
            throw new ShipmentException(message);
        }
    }

    private static String textValue(String value, Integer maxLength, String label, Boolean required) {
        if (String.isBlank(value)) {
            require(!required, label + ' is required.');
            return null;
        }
        String cleaned = value.trim();
        require(cleaned.length() <= maxLength, label + ' is too long.');
        return cleaned;
    }

    private static Date deliveryDate(String value, String label, Boolean required) {
        if (String.isBlank(value) && !required) {
            return null;
        }
        require(value != null && Pattern.matches('[0-9]{4}-[0-9]{2}-[0-9]{2}', value),
            label + ' must use YYYY-MM-DD.');
        try {
            Date parsed = Date.valueOf(value);
            require(parsed.year() == Integer.valueOf(value.substring(0, 4))
                && parsed.month() == Integer.valueOf(value.substring(5, 7))
                && parsed.day() == Integer.valueOf(value.substring(8, 10)), label + ' is not a valid date.');
            return parsed;
        } catch (TypeException error) {
            throw new ShipmentException(label + ' is not a valid date.');
        }
    }

    // The global reference and ledger checks must include records shared with other operators.
    // User-mode reads still enforce access to the selected Order and Order Products.
    private without sharing class Ledger {
        public Outcome register(Shipment shipment, String recordId) {
            String orderReference = textValue(shipment.orderReference, 80, 'Order reference', true);
            String shipmentId = textValue(shipment.shipmentId, 120, 'Shipment ID', true);
            String shipmentKey = shipmentId.toUpperCase();
            String tracking = textValue(shipment.trackingNumber, 120, 'Tracking number', false);
            Date estimated = deliveryDate(shipment.estimatedDeliveryDate, 'Estimated delivery date', false);
            Date actual = deliveryDate(shipment.actualDeliveryDate, 'Actual delivery date', true);
            Map<String, Item> items = normalizeItems(shipment.items);
            List<String> skus = new List<String>(items.keySet());
            skus.sort();

            Order order = lockOrder(orderReference, recordId);
            String payloadHash = fingerprint(order.Id, shipmentId, estimated, actual, tracking, items, skus);
            List<Bike_Sales_Shipment__c> existing = [
                SELECT Order__c, Payload_Hash__c, Asset_Count__c
                FROM Bike_Sales_Shipment__c WHERE Shipment_Key__c = :shipmentKey LIMIT 1
            ];
            if (!existing.isEmpty()) {
                Bike_Sales_Shipment__c prior = existing[0];
                require(prior.Order__c == order.Id && prior.Payload_Hash__c == payloadHash,
                    'This shipment ID was already used with different shipment details.');
                return new Outcome(true, 'Shipment already registered.', 0, prior.Asset_Count__c.intValue());
            }

            Map<String, OrderItem> sourceLines = matchLines(order.Id, items);
            Set<Id> sourceIds = new Set<Id>();
            for (OrderItem source : sourceLines.values()) {
                sourceIds.add(source.Id);
            }
            Map<Id, Decimal> previousQuantities = deliveredQuantities(order.Id, sourceIds);
            Set<String> serialKeys = new Set<String>();
            for (String sku : skus) {
                Item item = items.get(sku);
                OrderItem source = sourceLines.get(sku);
                Decimal previous = previousQuantities.containsKey(source.Id) ? previousQuantities.get(source.Id) : 0;
                require(item.quantityOrdered == source.Quantity, 'Ordered quantity differs from the Order for ' + sku + '.');
                require(previous + item.quantityDelivered <= source.Quantity, 'Delivery exceeds the remaining quantity for ' + sku + '.');
                Decimal expectedSerials = isBicycle(source) ? item.quantityDelivered : 0;
                require(item.serialNumbers.size() == expectedSerials, 'Serial count does not match the delivered units for ' + sku + '.');
                for (String serial : item.serialNumbers) {
                    require(serialKeys.add(serial.toUpperCase()), 'A serial number occurs more than once in this shipment.');
                }
            }
            if (!serialKeys.isEmpty()) {
                require([SELECT COUNT() FROM Asset WHERE Bike_Sales_Serial_Key__c IN :serialKeys] == 0,
                    'A serial number is already registered.');
            }
            require(serialKeys.size() + items.size() + 1 <= Limits.getLimitDmlRows() - Limits.getDmlRows(),
                'This shipment exceeds the transaction size limit.');

            Bike_Sales_Shipment__c header = new Bike_Sales_Shipment__c(
                Order__c = order.Id, Shipment_Key__c = shipmentKey, Shipment_Id__c = shipmentId,
                Order_Reference__c = orderReference, Status__c = 'Delivered',
                Estimated_Delivery_Date__c = estimated, Actual_Delivery_Date__c = actual,
                Tracking_Number__c = tracking, Payload_Hash__c = payloadHash, Asset_Count__c = serialKeys.size()
            );
            save(header, order, items, skus, sourceLines);
            return new Outcome(true, 'Shipment registered.', serialKeys.size(), serialKeys.size());
        }

        private Order lockOrder(String reference, String recordId) {
            List<Order> matches = [SELECT Id FROM Order WHERE OrderReferenceNumber = :reference LIMIT 2];
            require(matches.size() == 1, 'The shipment reference must match exactly one Order.');
            Id orderId = matches[0].Id;
            if (!String.isBlank(recordId)) {
                Id launchingOrderId;
                try {
                    launchingOrderId = (Id) recordId;
                } catch (StringException error) {
                    throw new ShipmentException('The launching Order ID is invalid.');
                }
                require(launchingOrderId == orderId, 'The shipment belongs to a different Order.');
            }
            List<Order> orders = [
                SELECT Id, AccountId, OrderReferenceNumber, Pricebook2.Name
                FROM Order WHERE Id = :orderId WITH USER_MODE FOR UPDATE
            ];
            require(orders.size() == 1, 'You do not have access to the matched Order.');
            Order order = orders[0];
            require(reference.equalsIgnoreCase(order.OrderReferenceNumber)
                && [SELECT COUNT() FROM Order WHERE OrderReferenceNumber = :reference] == 1,
                'The shipment reference changed or became ambiguous.');
            require(order.AccountId != null && order.Pricebook2 != null
                && (order.Pricebook2.Name == 'Fleet' || order.Pricebook2.Name == 'Retail'),
                'The match must be a Fleet or Retail project Order with an Account.');
            return order;
        }

        private Map<String, OrderItem> matchLines(Id orderId, Map<String, Item> items) {
            Set<String> skus = items.keySet();
            Map<String, OrderItem> sources = new Map<String, OrderItem>();
            for (OrderItem source : [
                SELECT Id, Quantity, Product2Id, Product2.ProductCode, Product2.Family, Product2.Name
                FROM OrderItem WHERE OrderId = :orderId AND Product2.ProductCode IN :skus WITH USER_MODE
            ]) {
                String sku = source.Product2.ProductCode.toUpperCase();
                require(!sources.containsKey(sku), 'More than one Order Product matches ' + sku + '.');
                sources.put(sku, source);
            }
            for (String sku : skus) {
                require(sources.containsKey(sku), 'No accessible Order Product matches ' + sku + '.');
            }
            return sources;
        }

        private Boolean isBicycle(OrderItem source) {
            return source.Product2.Family == 'Bikes' || source.Product2.Family == 'E-Bikes';
        }

        private void save(Bike_Sales_Shipment__c header, Order order, Map<String, Item> items,
                          List<String> skus, Map<String, OrderItem> sources) {
            Savepoint beforeShipment = Database.setSavepoint();
            try {
                insert header;
                List<Bike_Sales_Delivery_Line__c> deliveries = new List<Bike_Sales_Delivery_Line__c>();
                for (String sku : skus) {
                    Item item = items.get(sku);
                    deliveries.add(new Bike_Sales_Delivery_Line__c(
                        Shipment__c = header.Id, Source_Order_Item__c = sources.get(sku).Id,
                        SKU__c = sku, Quantity_Ordered__c = item.quantityOrdered,
                        Quantity_Delivered__c = item.quantityDelivered
                    ));
                }
                insert deliveries;
                List<Asset> assets = new List<Asset>();
                for (Bike_Sales_Delivery_Line__c line : deliveries) {
                    OrderItem source = sources.get(line.SKU__c);
                    for (String serial : items.get(line.SKU__c).serialNumbers) {
                        assets.add(new Asset(
                            AccountId = order.AccountId, Product2Id = source.Product2Id,
                            Name = (source.Product2.Name + ' / ' + serial).left(255),
                            SerialNumber = serial, Quantity = 1,
                            Bike_Sales_Serial_Key__c = serial.toUpperCase(), Bike_Sales_Delivery_Line__c = line.Id
                        ));
                    }
                }
                if (!assets.isEmpty()) {
                    insert assets;
                }
            } catch (Exception error) {
                Database.rollback(beforeShipment);
                throw error;
            }
        }

        private Map<Id, Decimal> deliveredQuantities(Id orderId, Set<Id> sourceIds) {
            Map<Id, Decimal> quantities = new Map<Id, Decimal>();
            for (AggregateResult entry : [
                SELECT Source_Order_Item__c, SUM(Quantity_Delivered__c) delivered
                FROM Bike_Sales_Delivery_Line__c
                WHERE Shipment__r.Order__c = :orderId AND Source_Order_Item__c IN :sourceIds
                GROUP BY Source_Order_Item__c
            ]) {
                quantities.put((Id) entry.get('Source_Order_Item__c'), (Decimal) entry.get('delivered'));
            }
            return quantities;
        }
    }

    private static Map<String, Item> normalizeItems(List<Item> items) {
        require(items != null && !items.isEmpty(), 'Include at least one shipment item.');
        Map<String, Item> bySku = new Map<String, Item>();
        Boolean hasDeliveredUnits = false;
        for (Item item : items) {
            require(item != null, 'Each shipment item must be an object.');
            String sku = textValue(item.sku, 255, 'SKU', true).toUpperCase();
            require(!bySku.containsKey(sku), 'Include each SKU only once per shipment.');
            require(item.quantityOrdered != null && item.quantityOrdered > 0
                && item.quantityOrdered == item.quantityOrdered.setScale(0),
                'Ordered quantity must be a positive whole number for ' + sku + '.');
            require(item.quantityDelivered != null && item.quantityDelivered >= 0
                && item.quantityDelivered <= item.quantityOrdered
                && item.quantityDelivered == item.quantityDelivered.setScale(0),
                'Delivered quantity must be a whole number between zero and the ordered quantity for ' + sku + '.');
            require(item.serialNumbers != null, 'Include a serialNumbers array for ' + sku + '.');
            List<String> serials = new List<String>();
            for (String serial : item.serialNumbers) {
                serials.add(textValue(serial, 80, 'Serial number', true));
            }
            serials.sort();
            item.serialNumbers = serials;
            item.quantityOrdered = item.quantityOrdered.setScale(0);
            item.quantityDelivered = item.quantityDelivered.setScale(0);
            hasDeliveredUnits = hasDeliveredUnits || item.quantityDelivered > 0;
            bySku.put(sku, item);
        }
        require(hasDeliveredUnits, 'A Delivered shipment must contain at least one delivered unit.');
        return bySku;
    }

    private static String fingerprint(Id orderId, String shipmentId, Date estimated, Date actual, String tracking,
                                      Map<String, Item> items, List<String> skus) {
        List<Object> canonical = new List<Object>{orderId, shipmentId, 'Delivered', estimated, actual, tracking};
        for (String sku : skus) {
            Item item = items.get(sku);
            canonical.add(new List<Object>{sku, item.quantityOrdered, item.quantityDelivered, item.serialNumbers});
        }
        return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256', Blob.valueOf(JSON.serialize(canonical))));
    }
}
