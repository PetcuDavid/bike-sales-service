# Test plan

Record scenario, synthetic fixture ID, expected result, observed result and evidence in the related issue. Mark evidence as executed on Salesforce, locally executed, simulated, blocked, or pending. Use the same coherent dataset for end-to-end and regression checks.

| Scope | Checks |
|---|---|
| R1–R2 | Fleet and Retail inquiry qualification, duplicate-aware conversion, correct customer type, linked Opportunity and correct segment book. Verify shared product codes and quantity/unit pricing. |
| R3–R4 | Quote lines, Romanian template, accepted/declined/revised outcomes, one synced quote and preserved historic lines. Verify that only intended acceptance triggers handoff. |
| R5 | Orders and matching lines from acceptance, replay/concurrency, bulk updates, missing entry, a line failure and safe retry. Confirm a declined Quote has no handoff. |
| R6 | No Asset before delivery. Verify partial delivery, one Asset per delivered serial, replay, invalid serial, and correct Account/Product/Case links. |
| R7–R8 | Intake with an unknown serial, each Case category, required fields and queues, assignment rule, status changes, escalation timing, Tasks and all resolution paths. |
| R9 and communication | RON and localization. Walk customer inquiry and service intake, outbound quote and case update. Render Romanian templates and capture whether native delivery/receipt or simulation was demonstrated. Use approved synthetic test data and controlled routes. |
| Inventory LWC | Available, zero stock, insufficient quantity, unknown code, missing/invalid field, malformed JSON, provider unavailable. Verify structured mock results on sales and service records. If optional compatibility ships, verify in-stock approved substitution and rejection of an in-stock incompatible part. |
| Security and record UI | Verify intended app, fields and actions with Sales, Fulfillment and Service access. Confirm unauthorized operations fail, including direct record access, fields and automation entry points. |

Use Flow debug/tests and bulk scenarios for automation. Test Apex where introduced, including callout mocks, faults and permissions as applicable. Test LWC parser, UI states and transport error handling locally and on the relevant record pages. Rehearse both business paths after fixes and before December 16 delivery. The [December 3 proof](roadmap.md#december-2-implementation-checklist) is the preliminary Fleet slice.

## December 8 execution record

| Scope | David's manual evidence | Pending |
|---|---|---|
| R1–R2 | Fleet and Retail website intake, routing, qualification, conversion, existing customer reuse and pricing. Automatic Price Book assignment was reported working overall. | Dedicated role access, advanced duplicates, and separate coverage of explicit Price Book preservation and mismatched account segments. |
| R3–R4 | Quote lines, synchronization, PDF, preserved revision, superseded acceptance guard, first version and missing-version guard. | Romanian outbound communication and complete Opportunity stage mapping. |
| R5 | Fleet and Retail Orders, edit without duplicate, Denied without Order, and invalid acceptance rejection. The corrected Order Flow was reported working overall. | Fault after Order insertion, rollback confirmation, bulk, concurrent writes and retry. |
| R6–R9 and cross-cutting | Romanian intake labels and RON totals are evidenced in the sales slice. | Delivery and serials, full service, inventory, communication, and business-user permission tests. |

David acted as an administrator. Invalid input rejection establishes the acceptance guard. Verification of rollback after partial record creation remains pending. [Scenario evidence](checkpoints/2026-12-08.md)
