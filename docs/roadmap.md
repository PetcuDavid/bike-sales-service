# December 2026 roadmap

The working days below allow roughly 4–5 hours per person per day, subject to availability. Developers can work asynchronously and share ownership of any task. Fleet is the first vertical slice. Both Fleet and Retail are required for delivery.

| Date | Target |
|---|---|
| Wed Dec 2 | Shared org baseline, Romania/Person Accounts readiness and Quotes/Orders checks, dedicated app, catalog, Fleet Price Book, Fleet Lead conversion and demo rehearsal. |
| Thu Dec 3 | Show the working Fleet path. Finish the data model, qualification, stages, catalog and segment price book decisions. |
| Fri Dec 4 | Quotes, synchronization, revisions, customer decisions and quote communications. Import the first coherent synthetic dataset. |
| Mon Dec 7 | Order Products, accepted Quote to Order Flow, and fulfillment handoff. |
| Tue Dec 8 | Serialized delivered Assets, Case categories and statuses, queues, and assignment rules. |
| Wed Dec 9 | Troubleshooting, escalation, repair/replacement/return, communication, and mock inventory contract. |
| Thu Dec 10 | Mock JSON, inventory LWC and placement in Sales and Service. Retail conversion. Consider the optional compatibility extension only after mandatory workflows are stable. |
| Fri Dec 11 | Complete Retail workflows, security, layouts, integration and demo data. Target feature freeze. |
| Mon Dec 14 | Requirements and permission tests, end-to-end Fleet and Retail, automation, integration faults and regression. |
| Tue Dec 15 | Fix defects first. Improve usability, reports and dashboards as capacity allows. |
| Wed Dec 16 | Final regression, documentation, demonstration and delivery. |

INT-05 can be evaluated when mentors supply the endpoint details. Keep work on the mock and required scenarios moving while it is pending.

## December 2 implementation checklist

The first Fleet purchase is already in Salesforce. It includes a linked converted Lead, Business Account, primary Contact and priced Opportunity. The draft Quote PDF is available as the stretch item. Before the demonstration, open the dedicated app and rehearse the path as the intended presenter. Verify navigation, the conversion evidence, the Fleet prices, and the PDF preview. Record the rehearsal on [DEMO-01](https://github.com/PetcuDavid/bike-sales-service/issues/35).

Next, review the inactive Standard Price Book, test a Retail Opportunity against Retail pricing when ready, and finalize qualification fields and sales stages. Start native quote sync and revision testing after the Fleet rehearsal. The checklist below is the original Day 1 sequence and includes the work verified above.

The private [Development Project](https://github.com/users/PetcuDavid/projects/3) has Development Board, Roadmap and All Tasks views. All Tasks shows Status, Priority, Area, Target Date and Assignees. View layout and table fields were set through the API. In the GitHub UI, confirm Development Board uses Status under View → Column field, and set Roadmap → Date fields → Target date to Target Date if it is unset.

1. **ENV-01 → ENV-02.** Both developers verify their own administrator access. Follow the [read-only org baseline](org-baseline.md) and agree on any project-specific changes. Keep pre-existing users, packages and automation dependencies intact.
2. **ENV-03 and ENV-05.** Check existing settings first, then configure project-appropriate RON and localization and confirm Quotes and Orders availability where safe. **ENV-04** can proceed in parallel through readiness checks. Person Account enablement follows an explicit org decision and can proceed independently from the Fleet demo.
3. **APP-01 and CAT-01.** Create the dedicated app and a small active catalog covering bike, e-bike, part and service. Check Standard Price Book entries and RON. Create and activate the Fleet Price Book and its entries as the first slice of **CAT-02**.
4. **SAL-01 and SAL-02.** Create a synthetic Brașov fleet rental inquiry using `buyer@example.com`. Qualify and convert it into a Business Account, Contact and Opportunity. Set Fleet pricing and add two e-bikes and a maintenance service. Verify products, quantities, units and RON totals. Record any unmet checks.
5. **DEMO-01.** Rehearse from the dedicated app. Show the catalog, Fleet book, original Lead and converted records, and the priced Opportunity. A standard Quote is the stretch goal if enabled. Verify the records ahead of the December 3 demo and capture the outcome on the issue.
