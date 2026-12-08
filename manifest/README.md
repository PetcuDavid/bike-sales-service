# Project metadata manifest

`package.xml` contains the Lightning app, sales record types and layouts, Product Family values, the project queue, Lead conversion mapping, permissions, fields, validation rules and the three sales Flows. Price Books and catalog entries are record data. The versioned layouts reference shared Salesforce fields and actions. Use them as a reference and merge project changes into the target org's current layouts.

Expand this allowlist by exact component name as project ownership is confirmed. Shared org settings, Business Hours, permission defaults, email configuration and currency are recorded in the baseline. Retrieve shared containers only after reviewing their scope. Commercial records belong in the seed snapshot.

The Lead intake deployment added Fleet and Retail entries at the top of the existing active `Standard` Lead assignment rule, both targeting `Bike_Sales_Intake`. The full shared rule and the queue's org-specific administrator membership are held in the local retrieval. Merge current membership and routing when applying this configuration to an existing org.

Use the [shared org baseline](../docs/org-baseline.md) to review scope and retrieval steps. Keep the manifest API version aligned with `sfdx-project.json`.

## Local website and org setup

Generate a native Web-to-Lead form with Customer Segment in the target org. In ignored `website/config.local.js`, set `window.webToLeadConfig = { orgId: "ORG_ID_FROM_GENERATED_FORM", segmentField: "SEGMENT_INPUT_NAME_FROM_GENERATED_FORM" }`. Serve it from the repository root with `python -m http.server 8000 --bind 127.0.0.1 --directory website`. The confirmation page acknowledges submission. Salesforce Lead creation must be checked in the org.

For a future deployment, select only the intended components and use an explicit `--target-org`. Review the target's active assignment rule, queue membership, layout assignments and Lead mappings before merging. Assign the project permission sets to intended users in the target org. Ensure the dedicated Fleet and Retail Price Books are active and mark existing project Accounts manually when they need automatic pricing. The [December 8 checkpoint](../docs/checkpoints/2026-12-08.md) lists the deployed sales metadata and evidence.
