# Shared org baseline

The project brief reports a shared Salesforce Developer Edition org, four Salesforce licenses, separate administrator accounts for both developers, and existing integration/system users. The EPIC OrgFarm administrator is referenced by existing automation. Preserve that user and its dependencies. The brief is the current evidence for the org baseline. Record the results of the following read-only checks when each developer signs in.

| Check | Evidence to record without credentials or personal data |
|---|---|
| Access and edition | Each developer can sign in to the same org with their own administrator account. Confirm edition and available license counts in Company Information. |
| Existing configuration | Inventory existing apps, objects, settings, flows, workflow, triggers, packages and integrations that could touch Lead, Quote, Order, Asset or Case. Identify dependencies and avoid retrieving or editing unrelated components. |
| Localization | Capture currency configuration, active currencies if applicable, default locale, language and time zone. Review existing impact before any changes. |
| Person Accounts | Check current enablement, at least one Account record type, effective Account/Contact read access, contact and account sharing defaults, and record-type visibility. If disabled, escalate the readiness results to the project team before enabling. Enablement is permanent. |
| Quotes and Orders | Check feature availability, current settings, object access, record pages and existing automation. |
| Access and communication | Check role/sharing baseline, available test licenses, Case/Lead intake options, email deliverability, verified routing needs and existing assignment/escalation rules. |

[Salesforce Person Account setup and prerequisites](https://help.salesforce.com/s/articleView?id=account_person_enable.htm&language=en_US&type=5)

## CLI and metadata retrieval

Authenticate interactively with your own account. Use explicit target org flags to reduce the chance of selecting the wrong org. The source API version is set in `sfdx-project.json` and in the manifest. Confirm that version against the target org's supported API list before the first retrieval.

```powershell
sf org login web --alias bike-dev
sf org list
sf api request rest /services/data/ --target-org bike-dev
```

In the org, confirm the exact metadata full names, dependencies, and ownership with the other developer. Populate the allowlist in [manifest/package.xml](../manifest/package.xml) and use only project-owned components or narrowly scoped project changes. Pull the latest Git changes first.

```powershell
sf project retrieve start --target-org bike-dev --manifest manifest/package.xml
git status --short
git diff
```

Review app, FlexiPage, layouts, custom fields, record types, Flows, permission sets, templates and LWC selectively. Some settings, assignment rules and shared standard metadata can retrieve whole containers. Review their contents and agree on a safe versioning scope before including them. Keep Profile, package and org-wide metadata out of the starter manifest. Avoid committing user references, org IDs, credentials, or unrelated settings. Coordinate retrieval and configuration edits to the same component in the shared org.
