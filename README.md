<a id="top"></a>

<div align="center">

# Purchase Request Management

**From "I need this" to "goods received": purchase requests, approvals and purchase orders in Dynamics 365 Business Central.**

![Dynamics 365 Business Central](https://img.shields.io/badge/Dynamics_365-Business_Central-0B556A?style=for-the-badge)
![AL](https://img.shields.io/badge/AL-extension-0E6B75?style=for-the-badge)
![Power Apps](https://img.shields.io/badge/Power_Apps-canvas_app-742774?style=for-the-badge)
![Power Automate](https://img.shields.io/badge/Power_Automate-4_flows-0066FF?style=for-the-badge)
![Tests](https://img.shields.io/badge/tests-19_passing-2EA44F?style=for-the-badge)

[Features](#features) · [Architecture](#architecture) · [Documentation](#documentation) · [Installation](#installation) · [Demo accounts](#demo-accounts) · [Screenshots](#screenshots)

</div>

---

An employee asks to buy something, their **department manager** approves it (and the **finance director** too above 5,000 €), a **buyer** turns the approved request into a Business Central **purchase order**, and posting the goods receipt **closes** the request. Every decision is recorded, notified and visible only to the right people.

## Features

| | |
|---|---|
| **Purchase requests** | several item lines, a justification and an estimated total |
| **Two-level approval** | department manager, then finance director above 5,000 €; approve or reject from Outlook or Teams, with a comment |
| **Revise and resubmit** | a rejected request goes back to its requester, who can change it and submit it again |
| **Purchase orders** | the buyer creates a standard Business Central purchase order; posting the receipt closes the request automatically |
| **Notifications** | approved / rejected email to the requester (with the reason), Teams post to the buyers, daily reminder of overdue approvals |
| **Role-based access** | requester, manager, finance director, buyer, administrator: each sees only what they may see, enforced in Business Central |
| **Error handling** | every flow reports failures to the administrator by email and in a SharePoint error log |
| **Reports** | a printable request and a summary by department and status |
| **Tests** | 19 automated tests of the business rules and 14 documented end-to-end scenarios |

## Architecture

<p align="center">
  <img src="docs/diagrams/05-architecture.svg" alt="Architecture" width="100%">
  <br>
  <em>Architecture</em>
</p>

| Layer | Technology | Role |
|---|---|---|
| Data and rules | Business Central online (sandbox, CRONUS FR) + AL extension | tables, business rules, API pages, permission sets, reports |
| User interface | Power Apps canvas app | one app for every role, through the Business Central connector |
| Workflow | Power Automate (4 flows) | approval, request actions, decision notification, daily reminder |
| Services | Approvals, Outlook, Teams, SharePoint | approval requests, emails, buyers' channel, error log |

More in the [technical documentation](docs/technical-doc.md).

## Documentation

| Document | Content |
|---|---|
| [Project report](report/erp-report.pdf) | the full report (PDF): context and methodology, analysis, Business Central, Power Apps, Power Automate, security and tests |
| [Presentation](presentation/erp-presentation.pdf) | the slide deck (PDF): context, analysis, architecture, Business Central, Power Apps, Power Automate, integration, security, tests, project management |
| [Requirements specification](docs/requirements-spec.md) | context, actors, functional requirements, business rules, non-functional requirements |
| [Technical documentation](docs/technical-doc.md) | architecture, Business Central objects and rules, APIs, app, flows, security, installation |
| [User guide](docs/user-guide.md) | how to use the solution, role by role |
| [Test scenarios](docs/test-scenarios.md) | test dataset and the 14 end-to-end scenarios |
| [Diagrams](docs/diagrams/) | use cases, BPMN process, data model, request states, architecture |
| [Business Central extension](nav/app/README.md) · [Configuration package](nav/config/README.md) · [Automated tests](nav/test/README.md) · [Power Apps](powerapps/README.md) · [Power Automate](powerautomate/README.md) | component details, build and import steps |

<details>
<summary><b>Repository structure</b></summary>

```
├── docs/                  requirements, technical documentation, user guide, test scenarios, diagrams
├── nav/
│   ├── app/               AL extension "Purchase Request Management"
│   ├── test/              AL test extension (automated tests)
│   └── config/            Business Central configuration package (PR-CONFIG)
├── powerapps/             canvas app (.msapp) and its sources (one .pa.yaml file per screen)
├── powerautomate/         the four flows (.zip packages)
├── report/                project report
└── presentation/          presentation slides
```

</details>

## Installation

1. **Business Central:** publish `nav/app` from VS Code (AL Language extension), then import and apply the configuration package `nav/config/PR-CONFIG.rapidstart`.
2. **Users:** create the users, assign their permission sets and their rows in Purchase Request User Setup.
3. **Microsoft 365:** a Teams team *Purchasing* with a channel *Buyers*, and the SharePoint list *Error Log* on its site.
4. **Power Automate:** import the four `.zip` packages of `powerautomate/` with the service account's connections.
5. **Power Apps:** import `powerapps/PurchaseRequests.msapp`, add the two app flows, publish and share the app.

> [!TIP]
> Full step-by-step instructions: [technical documentation, section 6](docs/technical-doc.md#6-installation-and-import).

## Demo accounts

| Account | Role | Department |
|---|---|---|
| Emna Hammami | Requester | Sales (`VENTES`) |
| Youssef Jaziri | Department manager | Sales (`VENTES`) |
| Amine Ferchichi | Requester | Production (`FABR`) |
| Ranim Jemaa | Department manager | Production (`FABR`) |
| Salma Gharbi | Finance director | — |
| Karim Mansouri | Buyer | — |
| `svc.purchasing` (Purchasing Notifications) | Service account used by the flows | — |

## Screenshots

<div align="center">

<p align="center">
  <img src="docs/images/home-requester.png" alt="Home screen of a requester" width="80%">
  <br>
  <em>Home screen of a requester</em>
</p>
<p align="center">
  <img src="docs/images/request-detail.png" alt="Request detail with its approval history" width="80%">
  <br>
  <em>Request detail with its approval history</em>
</p>
<p align="center">
  <img src="docs/images/approval-email.png" alt="Approval request in Outlook" width="80%">
  <br>
  <em>Approval request in Outlook</em>
</p>
<p align="center">
  <img src="docs/images/purchasing.png" alt="Purchasing screen" width="80%">
  <br>
  <em>Purchasing screen</em>
</p>
<p align="center">
  <img src="docs/images/teams-buyers-post.png" alt="Teams post to the buyers" width="80%">
  <br>
  <em>Teams post to the buyers</em>
</p>

More screens in the [user guide](docs/user-guide.md).

</div>

## Demo video

The whole process end to end: a request above 5,000 € through rejection, revision, manager and finance approval, purchase order and receipt, with the notifications and each role's view.

▶ **[Watch the demo video](https://drive.google.com/drive/folders/1p1lo7VbosI5JEsT43t4YZSoLqwdTMfI3?usp=sharing)** (Google Drive)

## Project management

- **GitHub Projects** board (Backlog / Todo / In progress / Review / Done), one issue per task and one milestone per phase: **[open the board](https://github.com/users/DivineSpeed/projects/2)**.
- **Git flow:** `main` ← `development` ← `feature/<issue>-<name>`, merge commits only, one pull request per issue (`Closes #n`).
- **Releases:** one tag per phase, `phase-0` to `phase-7`.

<details>
<summary><b>Phases</b></summary>

| Phase | Content |
|---|---|
| 0 Setup | repository, board, environment checks |
| 1 Analysis | requirements specification and diagrams |
| 2 Business Central configuration | number series, departments, items, users, configuration package |
| 3 Business Central development | AL extension: tables, rules, APIs, permission sets, reports |
| 4 Power Apps | canvas app, 7 screens |
| 5 Power Automate | approval, notification and reminder flows, error log |
| 6 Tests | automated tests, test dataset and scenarios |
| 7 Deliverables | documentation, report, presentation, video |

<p align="center">
  <img src="docs/images/github-board.png" alt="GitHub Projects board" width="80%">
  <br>
  <em>GitHub Projects board</em>
</p>

</details>

## Environment notes

- Built on **Business Central online**, the successor of Dynamics NAV.
- The trial tenant uses the country **France** (Business Central is not available everywhere), so the demo company is **CRONUS FR**.
- The Business Central connector is premium in Power Platform: the app and flows run in a **Power Apps developer environment**.

---

<div align="center">

**Purchase Request Management** · Business Central · AL · Power Apps · Power Automate

Made by **Mohamed Said Chbinou** ([DivineSpeed](https://github.com/DivineSpeed)) · ERP module project, IGL5

[↑ Back to top](#top)

</div>
