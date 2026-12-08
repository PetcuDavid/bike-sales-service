# Project metadata manifest

`package.xml` contains the verified Lightning App and its Utility Bar, the Business and Person Account record types, the Person Account Layout, and the Product Family standard value set. Salesforce returned the two record types in object envelopes. The source directory contains the individual record types only. The retrieved layout retains its existing field references. Its empty default summary layout, which had an org-generated label, was omitted from source. Confirm referenced fields before using the layout in another org.

Expand this allowlist by exact component name as project ownership is confirmed. Shared org settings, Business Hours, permission defaults, email configuration and currency are recorded in the baseline. Retrieve shared containers only after reviewing their scope. Commercial records belong in the seed snapshot.

The Lead intake deployment added Fleet and Retail entries at the top of the existing active `Standard` Lead assignment rule, both targeting `Bike_Sales_Intake`. The full shared rule and the queue's org-specific administrator membership are held in the local retrieval. Merge current membership and routing when applying this configuration to an existing org.

Use the [shared org baseline](../docs/org-baseline.md) to review scope and retrieval steps. Keep the manifest API version aligned with `sfdx-project.json`.
