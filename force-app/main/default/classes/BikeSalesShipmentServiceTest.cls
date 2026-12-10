@IsTest
private class BikeSalesShipmentServiceTest {
    private static final String RETAIL = 'DEMO-RETAIL-001';
    private static final String FLEET = 'DEMO-FLEET-001';

    @TestSetup
    static void prepareOrders() {
        User operator = new User(
            Username = 'ast.fixture.' + Crypto.getRandomLong() + '@example.invalid',
            Alias = 'astops', LastName = 'AST Shipment Test Operator', Email = 'ast.fixture@example.invalid',
            ProfileId = UserInfo.getProfileId(), TimeZoneSidKey = 'Europe/Bucharest',
            LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US'
        );
        insert operator;
        PermissionSet permission = [SELECT Id FROM PermissionSet WHERE Name = 'Bike_Sales_Fulfillment' LIMIT 1];
        insert new PermissionSetAssignment(AssigneeId = operator.Id, PermissionSetId = permission.Id);
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Account customer = new Account(Name = 'AST Test Account');
            insert customer;
            Product2 bicycle = new Product2(Name = 'AST Test E-Bike', Family = 'E-Bikes', ProductCode = 'EB-003', IsActive = true);
            Product2 service = new Product2(Name = 'AST Test Service', Family = 'Services', ProductCode = 'SV-002', IsActive = true);
            insert new List<Product2>{bicycle, service};
            Id standardBook = Test.getStandardPricebookId();
            update new Pricebook2(Id = standardBook, IsActive = true);
            insert new List<PricebookEntry>{entry(standardBook, bicycle.Id), entry(standardBook, service.Id)};
            Pricebook2 retailBook = new Pricebook2(Name = 'Retail', IsActive = true);
            Pricebook2 fleetBook = new Pricebook2(Name = 'Fleet', IsActive = true);
            insert new List<Pricebook2>{retailBook, fleetBook};
            PricebookEntry retailBicycle = entry(retailBook.Id, bicycle.Id);
            PricebookEntry fleetBicycle = entry(fleetBook.Id, bicycle.Id);
            PricebookEntry fleetService = entry(fleetBook.Id, service.Id);
            insert new List<PricebookEntry>{retailBicycle, fleetBicycle, fleetService};
            Order retailOrder = draft(customer.Id, retailBook.Id, RETAIL);
            Order fleetOrder = draft(customer.Id, fleetBook.Id, FLEET);
            insert new List<Order>{retailOrder, fleetOrder};
            insert new List<OrderItem>{
                orderProduct(retailOrder.Id, retailBicycle.Id, 1),
                orderProduct(fleetOrder.Id, fleetBicycle.Id, 8),
                orderProduct(fleetOrder.Id, fleetService.Id, 8)
            };
        }
    }

    @IsTest
    static void retailRegistersOneAssetAndReplays() {
        Order source = [SELECT Id, AccountId FROM Order WHERE OrderReferenceNumber = :RETAIL];
        String item = itemJson('EB-003', 1, 1, new List<String>{' Test-Retail-01 '});
        String payload = shipment(RETAIL, 'RETAIL-SHIP', 'Delivered', '2026-12-10', new List<String>{item});
        BikeSalesShipmentService.Outcome first = submit(payload, source.Id);
        System.assertEquals(true, first.success, first.message);
        System.assertEquals(1, first.assetsCreated);
        BikeSalesShipmentService.Outcome replay = submit(payload, source.Id);
        System.assertEquals(true, replay.success, replay.message);
        System.assertEquals(0, replay.assetsCreated);
        System.assertEquals(1, replay.shipmentAssets);
        Asset registered = [
            SELECT AccountId, Product2.ProductCode, SerialNumber, Quantity, Bike_Sales_Serial_Key__c,
                Bike_Sales_Delivery_Line__r.Source_Order_Item__r.OrderId
            FROM Asset
        ];
        System.assertEquals(source.AccountId, registered.AccountId);
        System.assertEquals('EB-003', registered.Product2.ProductCode);
        System.assertEquals('Test-Retail-01', registered.SerialNumber);
        System.assertEquals('TEST-RETAIL-01', registered.Bike_Sales_Serial_Key__c);
        System.assertEquals(1, registered.Quantity);
        System.assertEquals(source.Id, registered.Bike_Sales_Delivery_Line__r.Source_Order_Item__r.OrderId);
        assertCounts(1, 1, 1);
    }

    @IsTest
    static void fleetAcceptsPartialShipmentsAndServiceLine() {
        String service = itemJson('SV-002', 8, 8, new List<String>());
        String firstBikes = itemJson('EB-003', 8, 3, serials('F-A', 3));
        String first = shipment(FLEET, 'FLEET-A', 'Delivered', '2026-12-10', new List<String>{firstBikes, service});
        BikeSalesShipmentService.Outcome three = submit(first, null);
        System.assertEquals(true, three.success, three.message);
        System.assertEquals(3, three.assetsCreated);
        String secondBikes = itemJson('EB-003', 8, 5, serials('F-B', 5));
        String second = shipment(FLEET, 'FLEET-B', 'Delivered', '2026-12-11', new List<String>{secondBikes});
        BikeSalesShipmentService.Outcome five = submit(second, null);
        System.assertEquals(true, five.success, five.message);
        System.assertEquals(5, five.assetsCreated);
        String reordered = shipment(FLEET, 'FLEET-A', 'Delivered', '2026-12-10', new List<String>{service, firstBikes});
        BikeSalesShipmentService.Outcome replay = submit(reordered, null);
        System.assertEquals(true, replay.success, replay.message);
        System.assertEquals(0, replay.assetsCreated);
        System.assertEquals(3, replay.shipmentAssets);
        System.assertEquals(8, [SELECT Quantity_Delivered__c FROM Bike_Sales_Delivery_Line__c WHERE SKU__c = 'SV-002'].Quantity_Delivered__c);
        System.assertEquals(0, [SELECT COUNT() FROM Asset WHERE Product2.ProductCode = 'SV-002']);
        assertCounts(2, 3, 8);
    }

    @IsTest
    static void serviceOnlyShipmentPersistsWithoutAssets() {
        String service = itemJson('SV-002', 8, 8, new List<String>());
        String payload = shipment(FLEET, 'SERVICE-ONLY', 'Delivered', '2026-12-10', new List<String>{service});
        BikeSalesShipmentService.Outcome outcome = submit(payload, null);
        System.assertEquals(true, outcome.success, outcome.message);
        System.assertEquals(0, outcome.assetsCreated);
        System.assertEquals(0, outcome.shipmentAssets);
        assertCounts(1, 1, 0);
    }

    @IsTest
    static void rejectsConflictingReplayAndCumulativeOverDelivery() {
        String three = itemJson('EB-003', 8, 3, serials('C-A', 3));
        String first = shipment(FLEET, 'C-SHIP', 'Delivered', '2026-12-10', new List<String>{three});
        System.assertEquals(true, submit(first, null).success);
        String conflicting = shipment(FLEET, 'C-SHIP', 'Delivered', '2026-12-11', new List<String>{three});
        assertRejected(conflicting, 'already used', null);
        String six = itemJson('EB-003', 8, 6, serials('C-B', 6));
        assertRejected(shipment(FLEET, 'C-OVER', 'Delivered', '2026-12-11', new List<String>{six}), 'remaining quantity', null);
        assertCounts(1, 1, 3);
    }

    @IsTest
    static void rejectsDuplicateSerialWithinAndAcrossShipments() {
        String repeated = itemJson('EB-003', 8, 2, new List<String>{'Case-Key', ' case-key '});
        assertRejected(shipment(FLEET, 'D-DUP', 'Delivered', '2026-12-10', new List<String>{repeated}), 'more than once', null);
        assertCounts(0, 0, 0);
        String retailItem = itemJson('EB-003', 1, 1, new List<String>{'Case-Key'});
        System.assertEquals(true, submit(shipment(RETAIL, 'D-OK', 'Delivered', '2026-12-10', new List<String>{retailItem}), null).success);
        String fleetItem = itemJson('EB-003', 8, 1, new List<String>{' case-key '});
        assertRejected(shipment(FLEET, 'D-REUSED', 'Delivered', '2026-12-10', new List<String>{fleetItem}), 'already registered', null);
        assertCounts(1, 1, 1);
    }

    @IsTest
    static void skipsUnconfirmedAndRejectsBadDatesAndQuantities() {
        String one = itemJson('EB-003', 1, 1, new List<String>{'TEST-ONE'});
        BikeSalesShipmentService.Outcome pending = submit(shipment(RETAIL, 'PENDING', 'In Transit', null, new List<String>{one}), null);
        System.assertEquals(true, pending.success, pending.message);
        System.assertEquals(0, pending.assetsCreated);
        assertRejected(shipment(RETAIL, 'NO-DATE', 'Delivered', null, new List<String>{one}), 'Actual delivery date', null);
        assertRejected(shipment(RETAIL, 'BAD-DATE', 'Delivered', '2026-02-31', new List<String>{one}), 'valid date', null);
        String noSerial = itemJson('EB-003', 1, 1, new List<String>());
        assertRejected(shipment(RETAIL, 'BAD-SERIAL', 'Delivered', '2026-12-10', new List<String>{noSerial}), 'Serial count', null);
        String wrongOrdered = itemJson('EB-003', 2, 1, new List<String>{'TEST-ONE'});
        assertRejected(shipment(RETAIL, 'BAD-QTY', 'Delivered', '2026-12-10', new List<String>{wrongOrdered}), 'Ordered quantity', null);
        assertCounts(0, 0, 0);
    }

    @IsTest
    static void rejectsWrongLaunchingOrderAndAmbiguousMatches() {
        Order fleetOrder = [SELECT Id, AccountId, Pricebook2Id FROM Order WHERE OrderReferenceNumber = :FLEET];
        OrderItem fleetBike = [SELECT PricebookEntryId FROM OrderItem WHERE OrderId = :fleetOrder.Id AND Product2.ProductCode = 'EB-003'];
        String retailItem = itemJson('EB-003', 1, 1, new List<String>{'W-1'});
        String retailPayload = shipment(RETAIL, 'WRONG-ORDER', 'Delivered', '2026-12-10', new List<String>{retailItem});
        assertRejected(retailPayload, 'different Order', fleetOrder.Id);
        insert orderProduct(fleetOrder.Id, fleetBike.PricebookEntryId, 8);
        String fleetItem = itemJson('EB-003', 8, 1, new List<String>{'W-2'});
        assertRejected(shipment(FLEET, 'DUP-LINE', 'Delivered', '2026-12-10', new List<String>{fleetItem}), 'More than one Order Product', null);
        insert draft(fleetOrder.AccountId, fleetOrder.Pricebook2Id, RETAIL);
        assertRejected(retailPayload, 'exactly one Order', null);
        assertCounts(0, 0, 0);
    }

    private static PricebookEntry entry(Id book, Id product) {
        return new PricebookEntry(Pricebook2Id = book, Product2Id = product, UnitPrice = 100, IsActive = true);
    }

    private static Order draft(Id customer, Id book, String reference) {
        return new Order(AccountId = customer, Pricebook2Id = book, OrderReferenceNumber = reference,
            Status = 'Draft', EffectiveDate = Date.newInstance(2026, 12, 8));
    }

    private static OrderItem orderProduct(Id orderId, Id priceEntry, Decimal qty) {
        return new OrderItem(OrderId = orderId, PricebookEntryId = priceEntry, Quantity = qty, UnitPrice = 100);
    }

    private static List<String> serials(String prefix, Integer count) {
        List<String> values = new List<String>();
        for (Integer i = 1; i <= count; i++) {
            values.add(prefix + '-' + i);
        }
        return values;
    }

    private static String itemJson(String sku, Integer ordered, Integer delivered, List<String> serialNumbers) {
        return JSON.serialize(new Map<String, Object>{
            'sku' => sku, 'quantityOrdered' => ordered, 'quantityDelivered' => delivered, 'serialNumbers' => serialNumbers
        });
    }

    private static String shipment(String reference, String shipmentId, String status, String actual, List<String> items) {
        Map<String, Object> header = new Map<String, Object>{
            'orderReference' => reference, 'shipmentId' => shipmentId, 'status' => status,
            'estimatedDeliveryDate' => '2026-12-10', 'actualDeliveryDate' => actual, 'trackingNumber' => 'AST-TEST'
        };
        return JSON.serialize(header).removeEnd('}') + ',"items":[' + String.join(items, ',') + ']}';
    }

    private static BikeSalesShipmentService.Outcome submit(String payload, Id orderId) {
        BikeSalesShipmentService.Request request = new BikeSalesShipmentService.Request();
        request.shipmentJson = payload;
        request.recordId = orderId;
        User operator = [SELECT Id FROM User WHERE Alias = 'astops' AND LastName = 'AST Shipment Test Operator'];
        BikeSalesShipmentService.Outcome outcome;
        System.runAs(operator) {
            outcome = BikeSalesShipmentService.register(new List<BikeSalesShipmentService.Request>{request})[0];
        }
        return outcome;
    }

    private static void assertRejected(String payload, String expectedMessage, Id orderId) {
        BikeSalesShipmentService.Outcome result = submit(payload, orderId);
        System.assertEquals(false, result.success, result.message);
        System.assert(result.message.contains(expectedMessage), result.message);
        System.assertEquals(0, result.assetsCreated);
    }

    private static void assertCounts(Integer shipments, Integer lines, Integer assets) {
        System.assertEquals(shipments, [SELECT COUNT() FROM Bike_Sales_Shipment__c]);
        System.assertEquals(lines, [SELECT COUNT() FROM Bike_Sales_Delivery_Line__c]);
        System.assertEquals(assets, [SELECT COUNT() FROM Asset]);
    }
}
