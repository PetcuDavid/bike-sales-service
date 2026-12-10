# Bike Sales Customer Service

This slice covers [SRV-01](https://github.com/PetcuDavid/bike-sales-service/issues/19), [SRV-02](https://github.com/PetcuDavid/bike-sales-service/issues/20), and [SRV-03](https://github.com/PetcuDavid/bike-sales-service/issues/21).

## What was already in bike-dev

- Case uses the Master record type and standard **New**, **Working**, **Escalated**, and **Closed** statuses. The standard Account, Contact, and Asset lookups are available. Case `00001026` was already linked to `AST-RETAIL-01`.
- The project Case page was already assigned to Bike Sales & Service for Desktop and Phone. It had standard Record Detail and **Inventory Availability**. The verified Case-to-Asset handoff is documented on [SRV-01](https://github.com/PetcuDavid/bike-sales-service/issues/19#issuecomment-7581465749).
- The live standard Case Type and Reason picklists and shared engineering, product, liability, and SLA fields predate this slice. No Bike Sales Case fields, Case queues, project Support Process, Case record types, or active Case/Task Flows or triggers were present. Existing Bike Sales permission sets covered earlier Sales and Fulfillment work.
- The active shared **Standard** Case assignment rule has five entries based on Account country, SLA, and type, with OrgFarm ownership. The active **Standard** escalation rule has eight legacy Account SLA, country, and priority entries. The domestic and non-domestic entries use 120–1,440 minutes and the Case's business hours. Default business hours exist in Europe/Bucharest. These thresholds apply to OrgFarm criteria, and the Retail demo Account has no legacy SLA. Confirm a Bike Sales threshold, clock start, and escalation owner before adding timed escalation. Cases on Accounts that already qualify for a legacy SLA can still be affected by the shared rule.

## Intake, routing, and resolution

The **Bike Sales Service** card is on the app-scoped Case page alongside **Inventory Availability**. Explicit enrollment scopes routing and validation. Intake needs a subject. The category can be left blank for triage, and Asset can be linked later using the standard lookup.

| Action | Behavior |
|---|---|
| Enroll a Case under Setup, Compatibility, Fault, Return, or Warranty | Route to **Bike Sales Service Intake**. |
| Enroll without a category | Route to **Bike Sales Service Triage**. Classifying it while it is still owned by Triage moves it to Intake. |
| Take ownership after routing, or edit an unrelated Case | The routing Flow preserves the chosen or existing owner. |
| Start troubleshooting | Set the standard Case status to **Working** and use a standard Task related to the Case for the next action. Use **Escalated** for a manual escalation. |
| Close a project Case | Provide Account or Contact, category, one resolution outcome, notes describing the work and result, and check **Bike Sales Resolution Confirmed**. Outcomes are Remote Resolution, Repair, Replacement, and Return. |

The [Customer Service manifest](../manifest/customer-service.xml) scopes deployment to the project fields, validation rules, queues, routing Flow, permission set, test class, Service card, and project Case page.

## David's walkthrough

1. **Bike Sales & Service → Cases → New**. Enter a synthetic subject and origin. Choose the Account or Contact if known. Leave **Asset** blank and save. For the existing end-to-end demo, open Case `00001026` and inspect **Details → Asset** for `AST-RETAIL-01`.
2. In the **Bike Sales Service** card, check **Bike Sales Service Case**, select a category such as **Fault**, and click **Save Service Case**. Confirm that **Owner** is **Bike Sales Service Intake**. On a separate synthetic Case, leave the category blank and confirm **Bike Sales Service Triage**. Adding a category while the Case is still in Triage moves it to Intake.
3. Use the **Cases** list view for the queue and **Accept**, or change the Case **Owner** to the intended agent. Set **Working** in the Service card. In **Bike Sales & Service → Tasks → New Task**, set a troubleshooting subject, assignee, and due date. Use **Related To → Cases** to link the Case, then save. Update the Task status as work completes.
4. When a physical item is known, use **Case → Details → Asset → Edit Asset**. For inventory, use **Inventory Availability** and enter the actual replacement SKU and requested quantity.
5. In **Bike Sales Service**, choose an outcome, record the work and result, confirm the resolution, choose **Closed**, and save. Standard **Escalated** is available for manual escalation while timing and ownership are agreed.

Operators need existing Case read/create/edit permissions, access to the Case and relevant Accounts, Contacts, and Assets, and Task permissions. Assign the **Bike Sales Customer Service** permission set for the project Case fields. Add the intended operators through **Setup → Queues → Bike Sales Service Intake / Bike Sales Service Triage → Edit → Queue Members**.

## Deployment and verification

Deployment `0Afbm00000rwtSHCAY` succeeded in bike-dev with 14 components and all three Apex test methods passing. The tests cover all five category values, fallback and reclassification, owner preservation, optional Asset and later linking, a linked Task, the four resolution outcomes, and the closure validation. All 29 inventory regression tests passed locally.

| Live synthetic check | Evidence |
|---|---|
| Case `00001026` | David linked Retail Asset `AST-RETAIL-01`, completed the related troubleshooting Task, recorded a confirmed **Remote Resolution** with a note, and closed the Case. The note is stored on the Case in `Bike_Sales_Resolution_Notes__c`. |
| Case `00001027` | Fault routed to **Bike Sales Service Intake** with Asset blank. A related troubleshooting Task was completed. Closing without evidence failed, and confirmed Remote Resolution with notes closed the Case. |
| Case `00001028` | Unclassified intake routed to **Bike Sales Service Triage** and remains New. |
| Case `00001029` | The unscoped control kept its original owner. |

Routing Flow `Bike_Sales_Route_Service_Case` is active at v1. David is a member of both project queues and the UI API shows all five Service fields editable for him. The project permission set grants read and edit access to the resolution notes field. Operators also need record access to the relevant Case. No active user was assigned to the existing **Custom: Support Profile** at verification. Verify the intended Service Agent's queue visibility, record access, and walkthrough separately. The shared Standard assignment and escalation rules matched their preflight metadata, and the Case page retained standard Record Detail and **Inventory Availability** under its Desktop and Phone app assignments.
