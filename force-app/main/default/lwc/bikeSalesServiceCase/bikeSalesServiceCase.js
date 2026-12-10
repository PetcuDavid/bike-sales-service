import { LightningElement, api } from 'lwc';
import CASE_OBJECT from '@salesforce/schema/Case';
import PROJECT_CASE from '@salesforce/schema/Case.Bike_Sales_Service_Case__c';
import CATEGORY from '@salesforce/schema/Case.Bike_Sales_Service_Category__c';
import STATUS from '@salesforce/schema/Case.Status';
import OUTCOME from '@salesforce/schema/Case.Bike_Sales_Service_Outcome__c';
import NOTES from '@salesforce/schema/Case.Bike_Sales_Resolution_Notes__c';
import CONFIRMED from '@salesforce/schema/Case.Bike_Sales_Resolution_Confirmed__c';

export default class BikeSalesServiceCase extends LightningElement {
    @api recordId;
    caseObject = CASE_OBJECT;
    fields = [PROJECT_CASE, CATEGORY, STATUS, OUTCOME, NOTES, CONFIRMED];
    saving = false;
    saved = false;

    handleSubmit() {
        this.saving = true;
        this.saved = false;
    }

    handleSuccess() {
        this.saving = false;
        this.saved = true;
    }

    handleError() {
        this.saving = false;
        this.saved = false;
    }
}
