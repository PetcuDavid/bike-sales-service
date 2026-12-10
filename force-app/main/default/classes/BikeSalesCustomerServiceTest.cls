@IsTest
private class BikeSalesCustomerServiceTest {
    private static Case intake(String category, Boolean enrolled) {
        return new Case(Subject = 'Synthetic Bike Sales Case', Origin = 'Phone', Status = 'New',
            Bike_Sales_Service_Case__c = enrolled, Bike_Sales_Service_Category__c = category);
    }

    private static Id queueId(String name) {
        return [SELECT QueueId FROM QueueSobject WHERE SobjectType = 'Case' AND Queue.DeveloperName = :name LIMIT 1].QueueId;
    }

    private static Map<Id, Case> owners(List<Case> cases) {
        Set<Id> ids = new Map<Id, Case>(cases).keySet();
        return new Map<Id, Case>([
            SELECT OwnerId, AssetId FROM Case WHERE Id IN :ids
        ]);
    }

    @IsTest
    static void routesFiveCategoriesAndUnclassifiedIntake() {
        Id service = queueId('Bike_Sales_Service_Intake');
        Id fallback = queueId('Bike_Sales_Service_Triage');
        Case other = intake('Fault', false);
        Case unclassified = intake(null, true);
        List<Case> categorized = new List<Case>();
        for (String category : new List<String>{'Setup', 'Compatibility', 'Fault', 'Return', 'Warranty'}) {
            categorized.add(intake(category, true));
        }
        List<Case> cases = new List<Case>{other, unclassified};
        cases.addAll(categorized);
        insert cases;

        Map<Id, Case> actual = owners(cases);
        for (Case classified : categorized) {
            System.assertEquals(service, actual.get(classified.Id).OwnerId, classified.Bike_Sales_Service_Category__c);
            System.assertEquals(null, actual.get(classified.Id).AssetId);
        }
        System.assertEquals(fallback, actual.get(unclassified.Id).OwnerId);
        System.assertEquals(UserInfo.getUserId(), actual.get(other.Id).OwnerId);

        update new Case(Id = unclassified.Id, Bike_Sales_Service_Category__c = 'Setup');
        System.assertEquals(service, owners(cases).get(unclassified.Id).OwnerId);
    }

    @IsTest
    static void enrollsAnExistingCaseAndRespectsAnAgentTakingOwnership() {
        Id fallback = queueId('Bike_Sales_Service_Triage');
        Case existing = intake(null, false);
        insert existing;
        update new Case(Id = existing.Id, Bike_Sales_Service_Case__c = true);
        System.assertEquals(fallback, owners(new List<Case>{existing}).get(existing.Id).OwnerId);

        update new Case(Id = existing.Id, OwnerId = UserInfo.getUserId(), Status = 'Working');
        update new Case(Id = existing.Id, Bike_Sales_Service_Category__c = 'Fault', Status = 'Escalated');
        Case actual = [SELECT OwnerId, Status FROM Case WHERE Id = :existing.Id];
        System.assertEquals(UserInfo.getUserId(), actual.OwnerId);
        System.assertEquals('Escalated', actual.Status);
    }

    @IsTest
    static void requiresClosureEvidenceAndSupportsEachOutcomeAndATask() {
        Account customer = new Account(Name = 'Synthetic Bike Sales Service Test');
        insert customer;
        Asset bicycle = new Asset(Name = 'Synthetic service Asset', AccountId = customer.Id, SerialNumber = 'SRV-TEST-1');
        insert bicycle;
        List<Case> cases = new List<Case>();
        List<String> outcomes = new List<String>{'Remote Resolution', 'Repair', 'Replacement', 'Return'};
        for (Integer i = 0; i < outcomes.size(); i++) {
            cases.add(intake('Fault', true));
        }
        insert cases;
        System.assertEquals(null, owners(cases).get(cases[0].Id).AssetId);
        update new Case(Id = cases[0].Id, AccountId = customer.Id, AssetId = bicycle.Id);
        System.assertEquals(bicycle.Id, owners(cases).get(cases[0].Id).AssetId);

        Task troubleshoot = new Task(
            WhatId = cases[0].Id, Subject = 'Troubleshoot bicycle', Status = 'Not Started',
            Priority = 'Normal', ActivityDate = Date.today()
        );
        insert troubleshoot;
        update new Task(Id = troubleshoot.Id, Status = 'Completed');
        Task actualTask = [SELECT WhatId, Status FROM Task WHERE Id = :troubleshoot.Id];
        System.assertEquals(cases[0].Id, actualTask.WhatId);
        System.assertEquals('Completed', actualTask.Status);

        Case incomplete = new Case(Id = cases[0].Id, Status = 'Closed');
        Case missingCustomer = resolved(cases[1].Id, 'Repair', null);
        Case missingCategory = resolved(cases[1].Id, 'Repair', customer.Id);
        missingCategory.Bike_Sales_Service_Category__c = null;
        Case missingOutcome = resolved(cases[1].Id, null, customer.Id);
        Case missingNotes = resolved(cases[1].Id, 'Repair', customer.Id);
        missingNotes.Bike_Sales_Resolution_Notes__c = '   ';
        Case unconfirmed = resolved(cases[1].Id, 'Repair', customer.Id);
        unconfirmed.Bike_Sales_Resolution_Confirmed__c = false;
        Case unenrolledOnClose = new Case(Id = cases[0].Id, Status = 'Closed', Bike_Sales_Service_Case__c = false);
        for (Case rejected : new List<Case>{
            incomplete, missingCustomer, missingCategory, missingOutcome, missingNotes, unconfirmed, unenrolledOnClose
        }) {
            Database.SaveResult result = Database.update(rejected, false);
            System.assertEquals(false, result.isSuccess(), 'Closing without evidence must fail.');
            System.assertEquals(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION, result.getErrors()[0].getStatusCode());
        }

        List<Case> complete = new List<Case>();
        for (Integer i = 0; i < outcomes.size(); i++) {
            complete.add(resolved(cases[i].Id, outcomes[i], customer.Id));
        }
        update complete;
        Set<Id> closedIds = new Map<Id, Case>(complete).keySet();
        Set<String> savedOutcomes = new Set<String>();
        for (Case closed : [SELECT IsClosed, Bike_Sales_Service_Outcome__c FROM Case WHERE Id IN :closedIds]) {
            System.assertEquals(true, closed.IsClosed);
            savedOutcomes.add(closed.Bike_Sales_Service_Outcome__c);
        }
        System.assertEquals(new Set<String>(outcomes), savedOutcomes);
    }

    private static Case resolved(Id caseId, String outcome, Id accountId) {
        return new Case(Id = caseId, AccountId = accountId, Status = 'Closed', Bike_Sales_Service_Category__c = 'Fault',
            Bike_Sales_Service_Outcome__c = outcome, Bike_Sales_Resolution_Notes__c = 'Recorded work and confirmed result.',
            Bike_Sales_Resolution_Confirmed__c = true);
    }
}
