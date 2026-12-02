# Shared org baseline

The team shares a Salesforce Developer Edition org. Preserve pre-existing users, packages and automation, including EPIC OrgFarm and its dependencies.

## Developer-reported baseline on December 2

| Area | Reported observation |
|---|---|
| Access | Four Salesforce licenses, two development administrator accounts and active EPIC OrgFarm. |
| Storage | 5 MB data and 20 MB file limits. At baseline the org used 68 KB of data storage and zero file storage. |
| Installed components | Developer Edition package v0.9 (`devedapp`). The baseline showed 110 Flow definitions, with managed-installed examples, and no visible Apex triggers. |
| Sharing | Account internal OWD Public Read/Write and Contact Controlled by Parent. |
| Email | Deliverability All email. Email-to-Case availability was observed. Activation and routing still need evidence. |
| Account setup | Person Accounts enabled. Business Account was the default record type in the inspected admin profile. |
| Business hours | Europe/Bucharest, Monday–Friday 09:00–18:00. The UI failed to save weekend closure. |

## Read-only checks

The `bike-dev` alias resolved to the shared Developer Edition domain. The org reports four Salesforce licenses with three in use, three active System Administrator users, and storage limits of 5 MB data and 20 MB file. Locale is `ro_RO`, org language is `en_US`, and the default time zone is `Europe/Bucharest`. Org settings and user defaults are documented here because the available settings metadata groups shared configuration together and profile defaults would require retrieving shared profiles.

The active Default Business Hours record uses Europe/Bucharest with 09:00–18:00 Monday through Friday. Both start and end fields for Saturday and Sunday are null, confirming both days are closed. The stored schedule already matches the requested configuration.

Both Account record types are active. Business Account is the default for the connected administrator and the type used by the Fleet demo. Quote, Order and Order Product are available through the API. The org uses single currency. Its currency symbol is RON and the UI API formats the quote total as `41.500,00 RON`. Actual email delivery, routing, sharing impact and pre-installed automation dependencies still require their relevant checks. Reported audit-time usage, package and Flow inventory remain baseline observations.

The final audit confirmed the active standard book via `IsStandard`. Fleet and Retail are active, and the separate custom book named Standard is inactive and empty. These flags are business record data. The [seed snapshots](../data/seed/README.md) include only the three project books.

The UI API returned the retrieved Person Account Layout with `PersonEmail` for the connected administrator. Layout assignments for other profiles and record page activation are outside this selective retrieval. The developer reported that Lightning App Builder uses standard Record Detail and previews the intended layout. Visual verification with the intended presenter and Retail business users remains open.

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
