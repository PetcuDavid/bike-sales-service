# Bike Sales & Service

Salesforce DX project for a Romanian bicycle and e-bike business. Salesforce supports fleet and retail sales, fulfillment handoff, and warranty and repair service. The external inventory system owns stock, shipping, and invoicing.

## Get started

1. Install Git, GitHub CLI, and [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli).
2. Clone the [repository](https://github.com/PetcuDavid/bike-sales-service).
3. Sign in to the shared Developer Edition org with your own account. Use the org's My Domain URL if its login policy requires it.

```powershell
sf org login web --alias bike-dev
sf org list
```

See the [December 2 implementation checklist](docs/roadmap.md#december-2-implementation-checklist) and the [org baseline and retrieval instructions](docs/org-baseline.md).

## Current checkpoint

David verified Fleet and Retail website intake, native conversion, segment pricing, Quote revisions and accepted Quote to Draft Order handoff. The next milestone is confirmation of delivery and one serialized Asset per delivered bicycle. Quote communication, business-user access, stock integration and full sales-to-service acceptance remain open. [December 8 checkpoint](docs/checkpoints/2026-12-08.md)

To serve the Romanian inquiry form locally, run `python -m http.server 8000 --bind 127.0.0.1 --directory website` and open [the local form](http://127.0.0.1:8000/). Use the org-generated Web-to-Lead values in the ignored local configuration. [Setup instructions](manifest/README.md#local-website-and-org-setup)

## Project references

- [Requirements and issue traceability](docs/requirements.md)
- [Development Project](https://github.com/users/PetcuDavid/projects/3)
- [Architecture](docs/architecture.md), [data model](docs/data-model.md), and [open decisions](docs/decisions.md)
- [Roadmap](docs/roadmap.md) and [test plan](docs/test-plan.md)
- [Seed data](data/seed/README.md), [inventory fixtures](data/mock/README.md), and [retrieval manifest](manifest/README.md)

## Working together

Both developers share one org and can pick up any issue. Assignments are optional. Direct commits to `main` are allowed. Use a branch or pull request when useful. Before changing an org component, pull the latest Git changes, check its issue, and coordinate overlapping edits with the other developer. Retrieve only your agreed components and review the diff before committing. Keep progress and verification evidence on the issue.

Move a task to Done after its acceptance criteria are met, the relevant checks pass, applicable metadata is versioned, and limitations are recorded. Repository and Project access are managed separately.
