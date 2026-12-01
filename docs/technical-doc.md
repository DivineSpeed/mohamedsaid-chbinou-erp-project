# Technical documentation: Purchase Request Management

How the solution is built, where each rule lives, and how to install it. The functional requirements (FR), business rules (BR) and non-functional requirements (NFR) referred to below are those of the [requirements specification](requirements-spec.md).

## 1. Architecture

<p align="center">
  <img src="diagrams/05-architecture.svg" alt="Architecture" width="100%">
  <br>
  <em>Figure 1. Architecture</em>
</p>

The solution has three layers, all in one Microsoft 365 tenant:

- **Business Central (data and rules).** An AL extension adds the purchase request tables, the business rules (codeunit *PR Management*), the Business Central pages and reports, and the **API pages** that the app and the flows use. Business Central is the single source of truth: nothing outside it changes a request's status directly (NFR-03).
- **Power Apps (user interface).** A canvas app for every role. It reads and writes requests and lines through the Business Central connector (the custom API pages, plus the standard `items` and `vendors` APIs).
- **Power Automate (workflow).** Four flows: the approval, an action helper used by the app, the decision notification and the daily reminder. They call the Business Central API actions (`submit`, `approve`, `reject`, `reopen`, `createPurchaseOrder`).

Around them:
- **Approvals:** approval requests delivered in Outlook and Teams.
- **Outlook:** notification emails, sent from the service account "Purchasing Notifications".
- **Teams:** post to the *Purchasing › Buyers* channel.
- **SharePoint:** the *Error Log* list, written by every flow when it fails.
- **Developer workstation:** VS Code with the AL Language extension publishes the extension to the Business Central sandbox; the code is versioned on GitHub.

Reading the diagram:
- **Solid arrows** are calls: sign-in, create/read/update/delete through the API, actions, approvals, emails.
- **The dashed arrow** is the error path: a flow's Catch scope writing to the Error Log.
- **The event arrow** is Business Central's own posting event, which closes a request when its receipt is posted.

### Environments
| Part | Where |
|---|---|
| Business Central | Business Central online, sandbox environment `DEV`, company CRONUS FR (demo company, French localization) |
| Power Apps, Power Automate | a Power Platform **developer environment** owned by the service account `svc.purchasing` |
| SharePoint, Teams, Outlook | the tenant's Microsoft 365 services (team and site *Purchasing*) |

<p align="center">
  <img src="images/m365-users.png" alt="Microsoft 365 users of the tenant with their licenses" width="80%">
  <br>
  <em>Figure 2. Microsoft 365 users of the tenant with their licenses</em>
</p>

## 2. Business Central extension (`nav/app`)

Extension "Purchase Request Management", object IDs 50100–50149.

<p align="center">
  <img src="images/vscode-al-project.png" alt="The AL project in VS Code" width="40%">
  <br>
  <em>Figure 3. The AL project in VS Code</em>
</p>

### 2.1 Data model

<p align="center">
  <img src="diagrams/03-data-model.svg" alt="Data model" width="100%">
  <br>
  <em>Figure 4. Data model</em>
</p>

- A **request header** has one or more **lines** (items only) and keeps its **approval history** (one entry per decision).
- **PR Setup** holds the single set of parameters: number series, finance threshold, reminder delay.
- **PR User Setup** maps each user's email to a full name, a role and a department.
- The department is Business Central's department dimension (global dimension 1); items and vendors are standard Business Central tables.
- A table extension on the purchase header adds the link from a purchase order back to its request.

| Object | ID | Purpose |
|---|---|---|
| Table *PR Setup* | 50100 | Number series `PR`, finance threshold (5,000 €), reminder delay (2 days) |
| Table *PR User Setup* | 50101 | Email, full name, role (Requester, Manager, Finance Director, Buyer, Admin) and department |
| Table *Purchase Request Header* | 50102 | No., description, justification, requester, department, dates, status, total (sum of the lines, FlowField), current approver, submitted at, vendor, purchase order no. |
| Table *Purchase Request Line* | 50103 | Item, description, quantity, unit of measure, estimated unit cost (from the item card, editable), line amount |
| Table *PR Approval Entry* | 50104 | Request, level (1 or 2), approver, decision, comment, date-time; never modified |
| Table extension *PR Purchase Header* | 50100 | Field *Purch. Request No.* on purchase orders |
| Enums: <br> *PR Status* <br> *PR Role* <br> *PR Decision* | 50100–50102 |<br> *PR Status:* Draft, Submitted, Pending Finance, Approved, Rejected, Ordered, Closed <br> *PR Role:* the five roles above <br> *PR Decision:* Approved, Rejected |

<p align="center">
  <img src="images/bc-pr-setup.png" alt="Purchase Request Setup" width="80%">
  <br>
  <em>Figure 5. Purchase Request Setup</em>
</p>
<p align="center">
  <img src="images/bc-user-setup.png" alt="Purchase Request User Setup" width="80%">
  <br>
  <em>Figure 6. Purchase Request User Setup</em>
</p>

### 2.2 Request lifecycle

<p align="center">
  <img src="diagrams/04-request-states.svg" alt="Request states" width="100%">
  <br>
  <em>Figure 7. Request states</em>
</p>

- A request is created as **Draft**.
- Submitting it makes it **Submitted**: it waits for the department manager.
- After the manager's approval it is **Approved**, or **Pending Finance** when its total is above the threshold: it then waits for the finance director, whose approval makes it **Approved**.
- Either approver can **reject** it (**Rejected**); the requester can then reopen it (back to **Draft**), change it and submit it again.
- The buyer turns an approved request into a purchase order: **Ordered**.
- Posting the receipt of that order closes it: **Closed**.

<p align="center">
  <img src="images/bc-request-list.png" alt="Purchase Request List in Business Central" width="80%">
  <br>
  <em>Figure 8. Purchase Request List in Business Central</em>
</p>
<p align="center">
  <img src="images/bc-request-card.png" alt="Purchase Request card" width="80%">
  <br>
  <em>Figure 9. Purchase Request card</em>
</p>

### 2.3 Business rules

All status changes go through codeunit **PR Management** (50100). The Business Central pages, the API actions and the flows all call the same procedures, so a rule cannot be bypassed from one channel.

| Rule | Where it is enforced |
|---|---|
| BR-01 A request needs a justification, at least one line and quantities above 0 to be submitted | `Submit` |
| BR-02 Only a Draft can be changed or deleted, by its requester (the buyer may set the vendor of an Approved request) | `CheckCanModify`, `CheckCanDelete`, `CheckCanChangeLines`, called from the table triggers |
| BR-03 Level 1 goes to the manager of the request's department | `Submit` (current approver from PR User Setup) |
| BR-04 Level 2 only when the total is strictly above the finance threshold | `Approve` |
| BR-05 A rejection needs a reason; a rejected request can be reopened | `Reject`, `Reopen` |
| BR-06 Only an Approved request with a vendor, by a buyer, becomes a purchase order | `CreatePurchaseOrder` (creates the order with vendor, department and lines, and links it to the request) |
| BR-07 Posting the receipt closes the request | codeunit *PR Event Subscribers* (50101), subscriber to the standard purchase posting event, calls `CloseIfCompletelyReceived` |
| BR-08 Visibility by role | `GetVisibilityFilter` / `ApplyVisibilityFilter`, used by the API pages, the request list and the reports |
| BR-09 Reminder due after the delay | `IsReminderDue`, exposed as the API field `reminderDue` |
| BR-10 Approval history never changed | entries only inserted; read-only pages and API |

Who may decide: the approve/reject actions accept the approver's email (passed by the approval flow). It must be the request's current approver, and only that user or an administrator may pass it.

<p align="center">
  <img src="images/bc-approval-entries.png" alt="Approval history (BR-10)" width="80%">
  <br>
  <em>Figure 10. Approval history (BR-10)</em>
</p>
<p align="center">
  <img src="images/bc-post-receive.png" alt="Posting the receipt of a purchase order (BR-07)" width="80%">
  <br>
  <em>Figure 11. Posting the receipt of a purchase order (BR-07)</em>
</p>
<p align="center">
  <img src="images/bc-posted-receipt.png" alt="The posted purchase receipt" width="80%">
  <br>
  <em>Figure 12. The posted purchase receipt</em>
</p>
<p align="center">
  <img src="images/bc-item-ledger.png" alt="Item ledger entries: opening stock and receipts" width="80%">
  <br>
  <em>Figure 13. Item ledger entries: opening stock and receipts</em>
</p>

### 2.4 Visibility (BR-08)

| Role | Sees |
|---|---|
| Requester | own requests, drafts included |
| Manager | requests of their department, except drafts |
| Finance Director, Buyer | all requests, except drafts |
| Admin | everything |

The filter is applied in Business Central (filter group 2, which users cannot remove), so it holds in the app, in the Business Central client and in the reports (NFR-02). Lines and approval entries follow the visibility of their request.

<p align="center">
  <img src="images/bc-visibility-requester.png" alt="Purchase Request List seen by a requester: only his own requests" width="80%">
  <br>
  <em>Figure 14. Purchase Request List seen by a requester: only his own requests</em>
</p>

### 2.5 API pages

API publisher `erpigl5`, group `purchaseRequest`, version `v1.0` (connector category `erpigl5/purchaseRequest/v1.0`).

| Entity set | Page | Access | Notes |
|---|---|---|---|
| `purchaseRequests` | 50120 | read, create, update, delete | Bound actions `submit`, `approve(approverEmail, comment)`, `reject(approverEmail, comment)`, `reopen`, `createPurchaseOrder`; computed field `reminderDue`; lines as a nested part |
| `purchaseRequestLines` | 50121 | read, create, update, delete | New lines are numbered automatically |
| `prUserSetups` | 50122 | read only | Returns the caller's own row (role and department for the app) |
| `prApprovalEntries` | 50123 | read only | Approval history |

Standard APIs used: `items` and `vendors` (`v2.0`). A classic **web service** `PurchaseRequests` (page 50102, OData V4 and SOAP) is published automatically from `nav/app/WebServices.xml`.

<p align="center">
  <img src="images/bc-web-services.png" alt="Web Services page with PurchaseRequests" width="80%">
  <br>
  <em>Figure 15. Web Services page with PurchaseRequests</em>
</p>

### 2.6 Pages, reports and permission sets

| Object | ID | Purpose |
|---|---|---|
| *PR Setup*, *PR User Setup* | 50100, 50101 | Administration |
| *Purchase Request List*, *Card*, *Subform* | 50102–50104 | Requests in Business Central; card actions Submit, Approve, Reject, Reopen, Create Purchase Order, Print (same codeunit as the API) |
| *PR Approval Entries*, *PR Decision Dialog* | 50105, 50106 | History; comment dialog for decisions in Business Central |
| Page extension *PR Purchase Order* | 50100 | Shows *Purch. Request No.* on the purchase order |
| Report *Purchase Request* | 50100 | Printable request: header, lines, total, approval history (FR-21) |
| Report *Purchase Requests by Dept.* | 50101 | Requests by department and status with subtotals and total (FR-22) |

<p align="center">
  <img src="images/report-purchase-request.png" alt="Purchase Request report" width="80%">
  <br>
  <em>Figure 16. Purchase Request report</em>
</p>
<p align="center">
  <img src="images/report-by-department.png" alt="Purchase Requests by Department report" width="80%">
  <br>
  <em>Figure 17. Purchase Requests by Department report</em>
</p>

| Permission set | For | Rights |
|---|---|---|
| `PR-BASIC` | included in all the others | read setup and history, run the pages, codeunits, APIs and the request report |
| `PR-REQUESTER` | requesters | create, change and delete requests and lines (the codeunit limits this to their own drafts) |
| `PR-APPROVER` | managers, finance director | read requests and lines, record decisions, department report |
| `PR-BUYER` | buyer | read requests, set the vendor (purchase orders and receipts through the standard Business Central rights) |
| `PR-ADMIN` | administrator, service account | setup, user setup, all requests, department report |

Permission sets say what a role may touch; the codeunit decides which records and when (own drafts, current approver, status).

<p align="center">
  <img src="images/bc-permission-sets.png" alt="Purchase request permission sets" width="80%">
  <br>
  <em>Figure 18. Purchase request permission sets</em>
</p>

### 2.7 Automated tests (`nav/test`)

A separate test extension (IDs 50150–50199) with 19 tests of BR-01 to BR-09, run from Business Central's AL Test Tool; see [its README](../nav/test/README.md).

<p align="center">
  <img src="images/al-test-tool.png" alt="AL Test Tool results" width="80%">
  <br>
  <em>Figure 19. AL Test Tool results</em>
</p>

## 3. Power Apps (`powerapps`)

Canvas app "Purchase Requests" (tablet layout), sources in `powerapps/src` (one `.pa.yaml` file per screen) and the exported `PurchaseRequests.msapp`; see [its README](../powerapps/README.md).

| Screen | Used by | Content |
|---|---|---|
| Home | everyone | role and department, counters for the role, navigation |
| Requests | everyone | list with search and status filter (limited by BR-08), New request |
| Request detail | everyone | header, lines, total, status, approval history; Edit / Submit / Delete (own draft), Revise (own rejected request), Order in Purchasing (buyer) |
| Request edit | requester | description, justification, needed-by date, lines |
| Line edit | requester | item, quantity, estimated cost, item details |
| My approvals | manager, finance director | requests waiting for the user (level, Overdue badge), recent decisions, link to Outlook |
| Purchasing | buyer | approved requests to order (vendor, Create purchase order), ordered and received requests |

At start-up the app reads the user's row in `prUserSetups` (role, department); buttons and screens depend on the role, and Business Central filters the data again on its side. Submit, Revise and Create purchase order call flows, because Power Apps cannot call Business Central's bound actions.

<p align="center">
  <img src="images/studio-screens.png" alt="Power Apps Studio: the seven screens" width="40%">
  <br>
  <em>Figure 20. Power Apps Studio: the seven screens</em>
</p>
<p align="center">
  <img src="images/studio-data-sources.png" alt="Business Central data sources of the app" width="40%">
  <br>
  <em>Figure 21. Business Central data sources of the app</em>
</p>
<p align="center">
  <img src="images/studio-flows.png" alt="Flows added to the app" width="40%">
  <br>
  <em>Figure 22. Flows added to the app</em>
</p>
<p align="center">
  <img src="images/studio-code-view.png" alt="Code view of a screen (Power Fx YAML)" width="80%">
  <br>
  <em>Figure 23. Code view of a screen (Power Fx YAML)</em>
</p>
<p align="center">
  <img src="images/app-sharing.png" alt="The app shared with the demo users" width="40%">
  <br>
  <em>Figure 24. The app shared with the demo users</em>
</p>

## 4. Power Automate (`powerautomate`)

| Flow | Type | Started by | Does |
|---|---|---|---|
| PR - Approval | approval | Submit button | 1. Business Central `submit`, reply to the app <br> 2. Approval to the current approver (Outlook and Teams) <br> 3. `approve` / `reject` with the approver's email and comment <br> 4. Repeats for level 2 when Business Central requires it, until Approved or Rejected |
| PR - Run request action | action | Revise and Create purchase order buttons | checks the caller's role, runs `reopen` or `createPurchaseOrder`, replies with the status and the purchase order number |
| PR - Decision notification | event-triggered | a request changes in Business Central | Approved: email to the requester and post in *Purchasing › Buyers*; Rejected: email to the requester with the approver's reason |
| PR - Daily reminder | scheduled | weekdays at 08:00 (Paris time) | emails the current approver of every request whose `reminderDue` is true |

Every flow has a **Try / Catch** structure: on failure the administrator receives an email (error message and link to the run) and a row is added to the SharePoint list *Error Log* (NFR-04). The flows run with the service account's connections; the two flows started from the app check who pressed the button before acting. Details, tests and import steps: see [its README](../powerautomate/README.md).

<p align="center">
  <img src="images/flows-list.png" alt="The four flows, all on" width="80%">
  <br>
  <em>Figure 25. The four flows, all on</em>
</p>
<p align="center">
  <img src="images/flow-approval.png" alt="PR - Approval" width="80%">
  <br>
  <em>Figure 26. PR - Approval</em>
</p>
<p align="center">
  <img src="images/flow-run-request-action.png" alt="PR - Run request action" width="80%">
  <br>
  <em>Figure 27. PR - Run request action</em>
</p>
<p align="center">
  <img src="images/flow-decision-notification.png" alt="PR - Decision notification" width="80%">
  <br>
  <em>Figure 28. PR - Decision notification</em>
</p>
<p align="center">
  <img src="images/flow-daily-reminder.png" alt="PR - Daily reminder" width="80%">
  <br>
  <em>Figure 29. PR - Daily reminder</em>
</p>
<p align="center">
  <img src="images/flow-approval-run.png" alt="Approval flow run" width="80%">
  <br>
  <em>Figure 30. Approval flow run</em>
</p>
<p align="center">
  <img src="images/error-log.png" alt="Error Log list" width="80%">
  <br>
  <em>Figure 31. Error Log list</em>
</p>
<p align="center">
  <img src="images/flow-failed-run.png" alt="A failed run handled by the Catch scope" width="80%">
  <br>
  <em>Figure 32. A failed run handled by the Catch scope</em>
</p>
<p align="center">
  <img src="images/failure-email.png" alt="Failure email to the administrator" width="80%">
  <br>
  <em>Figure 33. Failure email to the administrator</em>
</p>

## 5. Security

- **Sign-in:** every user has their own Microsoft Entra ID account; the app and Business Central run as that user (NFR-01).
- **Business Central:** permission sets per role (2.6) and the visibility filter (2.4) apply to every channel; the codeunit checks requester, approver and buyer rights on each action.
- **Flows:** they act through the service account (Admin in Business Central) because approvals and notifications must work for everyone; the flows started from the app read the caller's email from the trigger and check their role first, and the approver's email is recorded in the history, not the service account.
- **Secrets:** no password or key is stored in the repository; demo account passwords are kept in a separate file.

<p align="center">
  <img src="images/run-only-users.png" alt="Run only users: the app flows use the service account's connections" width="80%">
  <br>
  <em>Figure 34. Run only users: the app flows use the service account's connections</em>
</p>

## 6. Installation and import

### 6.1 Prerequisites
- A Business Central online environment (sandbox) and a Microsoft 365 tenant with Outlook, Teams and SharePoint.
- A Power Platform environment where the premium **Business Central connector** can be used (here: the service account's developer environment).
- VS Code with the **AL Language** extension.
- Users: one Microsoft 365 account per demo user and the service account, each with a Business Central license.

### 6.2 Business Central
1. Open `nav/app` in VS Code, run **AL: Download Symbols** for the target environment (`.vscode/launch.json`), then **AL: Publish** (F5). The web service `PurchaseRequests` is published with the extension.
2. **Configuration Packages** → Import Package → `nav/config/PR-CONFIG.rapidstart` → **Apply Package**. It contains the number series `PR`, the department values, the four demo items, the item journal batch, PR Setup and PR User Setup.
3. Post the opening stock of the four items with the item journal batch from the package.
4. **Users** → *Update users from Microsoft 365*; assign the permission sets of each role (2.6) and check the rows of **Purchase Request User Setup** (email, role, department).

<p align="center">
  <img src="images/bc-extension.png" alt="Extension Management with Purchase Request Management installed" width="80%">
  <br>
  <em>Figure 35. Extension Management with Purchase Request Management installed</em>
</p>
<p align="center">
  <img src="images/bc-config-package.png" alt="Configuration package PR-CONFIG" width="80%">
  <br>
  <em>Figure 36. Configuration package PR-CONFIG</em>
</p>
<p align="center">
  <img src="images/bc-number-series.png" alt="Number series PR" width="80%">
  <br>
  <em>Figure 37. Number series PR</em>
</p>
<p align="center">
  <img src="images/bc-dimension-values.png" alt="Department dimension values" width="80%">
  <br>
  <em>Figure 38. Department dimension values</em>
</p>
<p align="center">
  <img src="images/bc-items.png" alt="The four demo items" width="80%">
  <br>
  <em>Figure 39. The four demo items</em>
</p>

### 6.3 Microsoft 365
1. Create a Teams team **Purchasing** with a standard channel **Buyers**; add the service account.
2. On the team's SharePoint site, create the list **Error Log** with the columns *Flow* (renamed Title), *Request No.* (single line of text), *Error* (multiple lines of text), *Run link* (hyperlink).

<p align="center">
  <img src="images/teams-purchasing-team.png" alt="Teams team Purchasing with its Buyers channel" width="80%">
  <br>
  <em>Figure 40. Teams team Purchasing with its Buyers channel</em>
</p>

### 6.4 Power Automate
1. Signed in as the service account: Power Automate → **My flows** → **Import** → *Import package (Legacy)* → each `.zip` of `powerautomate/`; for each connection (Business Central, Approvals, Office 365 Outlook, SharePoint, Microsoft Teams) select or create the service account's connection.
2. In the flows, check the Business Central environment and company, the SharePoint site and list, the Teams team and channel, and the administrator's email address.
3. For **PR - Approval** and **PR - Run request action**: flow details → *Run only users* → set the connections to the service account's connections.
4. Turn the four flows on.

### 6.5 Power Apps
1. make.powerapps.com → **Apps** → **Import canvas app** → `powerapps/PurchaseRequests.msapp`; add the Business Central connection (custom API category and `v2.0`).
2. Signed in as the service account (co-owner of the app), add the two flows **PR - Approval** and **PR - Run request action** to the app.
3. Save, publish, and share the app with the users.

### 6.6 Checks
- Run the automated tests (`nav/test`, AL Test Tool, codeunits 50151–50154): 19 successful.
- Run the scenarios of [test-scenarios.md](test-scenarios.md).
