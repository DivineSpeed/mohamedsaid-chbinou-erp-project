# Requirements specification: Purchase Request Management

| | |
|---|---|
| **Project** | ERP module |
| **Solution** | Dynamics 365 Business Central (AL extension) + Power Apps + Power Automate |
| **Company (fictional)** | CRONUS FR (Business Central demo company) |
| **Version** | 1.1 |

---

## 1. Context

CRONUS FR buys goods for its departments (Sales, Production…). Today an employee who needs something asks for it by email or in a shared spreadsheet. Requests get lost, nobody knows who approved what, large purchases are not checked by finance, and buyers re-type the information into purchase orders.

The goal is a **purchase request process** inside the ERP:

1. any employee records a request with its items and a justification;
2. the request goes through a **validation circuit**: the department manager, then the finance director when the amount is above a threshold;
3. the buyer turns the approved request into a standard Business Central **purchase order**;
4. the request is closed automatically when the goods are received;
5. every decision is notified, every step is traced, and each request is visible to the right people only.

## 2. Scope

**In scope:** purchase requests with several item lines; two-level approval with an amount threshold; conversion to a purchase order; closing on goods receipt; email and Teams notifications; daily reminders for pending approvals; role-based access; a printable request and an analysis report; a canvas app for all roles.

**Out of scope:** budgets and budget control, vendor quotations, purchase invoicing and payment, multiple currencies, non-item lines (G/L accounts, services).

## 3. Actors

| Actor | Description | Main goals |
|---|---|---|
| **Requester** | Any employee of a department | Ask for goods, follow the request |
| **Department Manager** | Manager of one department | Approve or reject the requests of their department (level 1) |
| **Finance Director** | Finance, company-wide | Approve or reject requests above the threshold (level 2) |
| **Buyer** | Purchasing department | Choose a vendor, create the purchase order, receive the goods |
| **Administrator** | IT / ERP administrator | Configure the system, users and roles |
| **Scheduler** *(system)* | Daily timer | Remind approvers of overdue requests |

Demo accounts (fictional): Emna Hammami and Amine Ferchichi (requesters, Sales and Production), Youssef Jaziri and Ranim Jemaa (managers, Sales and Production), Salma Gharbi (finance director), Karim Mansouri (buyer), and the service account `svc.purchasing` that runs the flows.

<p align="center">
  <img src="diagrams/01-use-cases.svg" alt="Use cases" width="100%">
  <br>
  <em>Figure 1. Use cases</em>
</p>

## 4. Functional requirements

### 4.1 Purchase requests

| ID | Requirement | Actor |
|---|---|---|
| FR-01 | Create a purchase request with a description, justification, department and an optional needed-by date. The request number comes from the number series `PR` (PR-00001…). | Requester |
| FR-02 | Add, edit and delete request lines: item, quantity and estimated unit cost (defaulted from the item card); the description and unit of measure come from the item. | Requester |
| FR-03 | See the request total, computed from the lines. | All |
| FR-04 | Edit or delete a request only while it is in **Draft**, and only one's own. | Requester |
| FR-05 | Submit a request for approval. | Requester |
| FR-06 | Follow the status and the approval history of one's requests. | Requester |
| FR-07 | Revise a rejected request (back to Draft) and submit it again. | Requester |

### 4.2 Approval

| ID | Requirement | Actor |
|---|---|---|
| FR-08 | A submitted request is sent for approval to the manager of its department. | System |
| FR-09 | Approve or reject a request with a comment, from the approval email or Teams. | Manager, Finance Director |
| FR-10 | After a level-1 approval, a request whose total is above the threshold (5,000 €) is sent to the finance director; otherwise it is approved. | System |
| FR-11 | Every decision is recorded: who, when, level, decision, comment. | System |
| FR-12 | Approvers see the queue of requests waiting for them, read-only, in the app; overdue requests are marked. | Manager, Finance Director |

### 4.3 Purchasing

| ID | Requirement | Actor |
|---|---|---|
| FR-13 | See the approved requests waiting for a purchase order. | Buyer |
| FR-14 | Choose a vendor and create a Business Central purchase order from an approved request; the request becomes **Ordered** and keeps the order number. | Buyer |
| FR-15 | When the receipt of that purchase order is posted, the request becomes **Closed** automatically. | System |

### 4.4 Notifications and reminders

| ID | Requirement | Actor |
|---|---|---|
| FR-16 | Notify the requester by email when a request is approved, or rejected (with the approver's reason). | System |
| FR-17 | Post a message in the Teams channel *Purchasing › Buyers* when a request is approved. | System |
| FR-18 | Every working day at 08:00, email the current approver of each request waiting longer than the reminder delay (2 days). | Scheduler |

### 4.5 Administration and reporting

| ID | Requirement | Actor |
|---|---|---|
| FR-19 | Configure the number series, the finance threshold and the reminder delay. | Administrator |
| FR-20 | Map each user to a role and a department. | Administrator |
| FR-21 | Print a purchase request (document report). | All |
| FR-22 | Print the purchase requests by department and status, with amounts (analysis report). | Manager, Finance Director, Administrator |

## 5. Business rules

| ID | Rule |
|---|---|
| BR-01 | A request can be submitted only if it has at least one line, every quantity is greater than 0, and the justification is filled in. |
| BR-02 | Only a request in **Draft** can be modified or deleted, and only by its requester. Exception: the buyer may set the vendor of an **Approved** request before creating the purchase order. |
| BR-03 | Level 1 is decided by the manager of the request's department. |
| BR-04 | Level 2 is required when the request total is **strictly greater** than the finance threshold (setup value, 5,000 €). Business Central evaluates this rule, not the flow. |
| BR-05 | A rejection at either level requires a reason and sets the status to **Rejected**; the requester may reopen the request (back to Draft). |
| BR-06 | Only an **Approved** request can be converted into a purchase order, and a vendor must be chosen. |
| BR-07 | Posting the receipt of the linked purchase order sets the request to **Closed**. |
| BR-08 | Visibility: a requester sees only their own requests; a manager sees the requests of their department; the finance director and buyer see all requests; the administrator sees all requests. A draft is visible only to its requester and the administrator: the others see a request once it has been submitted. |
| BR-09 | A request is overdue when it has been waiting for a decision longer than the reminder delay (setup value, 2 days). |
| BR-10 | Approval history entries are never modified or deleted. |

The full process is shown in Figure 2, and the statuses and transitions of a request in Figure 3.

<p align="center">
  <img src="diagrams/02-bpmn-approval-process.svg" alt="Purchase request process" width="100%">
  <br>
  <em>Figure 2. Purchase request process</em>
</p>

<p align="center">
  <img src="diagrams/04-request-states.svg" alt="Request states" width="100%">
  <br>
  <em>Figure 3. Request states</em>
</p>

## 6. Non-functional requirements

| ID | Category | Requirement |
|---|---|---|
| NFR-01 | Security | Every user signs in with their own Microsoft Entra ID account. Business Central permission sets (`PR-REQUESTER`, `PR-APPROVER`, `PR-BUYER`, `PR-ADMIN`) limit what each role can do. |
| NFR-02 | Security | Visibility rule BR-08 is enforced by Business Central (API pages), not only hidden in the app. |
| NFR-03 | Integrity | Business Central is the single source of truth: the app and the flows never change a status directly, they call Business Central actions that check the rules. |
| NFR-04 | Reliability | Every flow handles errors (try/catch scopes with "run after"): the administrator receives a failure email and a row is written in a SharePoint error log. |
| NFR-05 | Traceability | Each request keeps its full approval history and the link to its purchase order. |
| NFR-06 | Usability | The app uses a tablet layout, shows only what the user's role needs, and uses the same vocabulary as Business Central. |
| NFR-07 | Maintainability | Custom objects are an AL extension versioned in Git; configuration is exported as configuration packages; app and flows are exported to the repository. |
| NFR-08 | Data | Only fictional data is used. |

## 7. Traceability

Where each requirement is verified: the end-to-end scenarios of the [test scenarios](test-scenarios.md) (TS) and the [automated tests](../nav/test/README.md) of the business rules.

### 7.1 Functional requirements

| ID | Test scenarios | Automated tests |
|---|---|---|
| FR-01 Create a request | TS-02 | — |
| FR-02 Request lines | TS-02 | — |
| FR-03 Request total | TS-02 | — |
| FR-04 Edit or delete own draft | TS-02, TS-03, TS-12 | `Requester_CanChangeOnlyOwnDraft`, `SubmittedRequest_CannotBeChangedOrDeleted` |
| FR-05 Submit | TS-05 | `Submit_SendsRequestToDepartmentManager` |
| FR-06 Follow status and history | TS-05, TS-06 | — |
| FR-07 Revise a rejected request | TS-07 | `Rejected_IsRevisedResubmittedAndApproved` |
| FR-08 Sent to the department manager | TS-05 | `Submit_SendsRequestToDepartmentManager` |
| FR-09 Decide from the email or Teams | TS-05, TS-06, TS-07 | — |
| FR-10 Finance director above the threshold | TS-05, TS-06 | `Approve_AtThreshold_IsApprovedByManagerAlone`, `Approve_AboveThreshold_NeedsFinanceDirector` |
| FR-11 Decisions recorded | TS-06, TS-07 | `Approve_AboveThreshold_NeedsFinanceDirector`, `Rejected_IsRevisedResubmittedAndApproved` |
| FR-12 Approval queue | TS-06, TS-11 | — |
| FR-13 Approved requests for the buyer | TS-08 | — |
| FR-14 Purchase order | TS-08 | `CreatePO_ByBuyer_CreatesLinkedPurchaseOrder` |
| FR-15 Closed on receipt | TS-09 | `PostedReceipt_ClosesRequest` |
| FR-16 Email to the requester | TS-05, TS-06, TS-07 | — |
| FR-17 Teams post to the buyers | TS-05 | — |
| FR-18 Daily reminder | TS-11 | `Reminder_IsDueAfterTheDelay`, `Reminder_IsNotDueBeforeTheDelayOrWhenDecided` |
| FR-19 Setup | test dataset (setup) | set by every automated test (`Initialize`) |
| FR-20 Users and roles | TS-01 | — |
| FR-21 Request report | TS-13 | — |
| FR-22 Report by department | TS-13 | — |

### 7.2 Business rules

| ID | Test scenarios | Automated tests |
|---|---|---|
| BR-01 Conditions to submit | TS-04 | `Submit_WithoutLines_IsRefused`, `Submit_WithZeroQuantity_IsRefused`, `Submit_WithoutJustification_IsRefused` |
| BR-02 Only own drafts can change | TS-02, TS-03, TS-12 | `SubmittedRequest_CannotBeChangedOrDeleted`, `Requester_CanChangeOnlyOwnDraft` |
| BR-03 Level 1 by the department manager | TS-05 | `Submit_SendsRequestToDepartmentManager`, `Decision_ByAnotherUser_IsRefused` |
| BR-04 Level 2 strictly above the threshold | TS-05, TS-06 | `Approve_AtThreshold_IsApprovedByManagerAlone`, `Approve_AboveThreshold_NeedsFinanceDirector` |
| BR-05 Rejection with a reason, reopen | TS-07 | `Reject_WithoutReason_IsRefused`, `Rejected_IsRevisedResubmittedAndApproved` |
| BR-06 Purchase order from an approved request | TS-08 | `CreatePO_NeedsApprovedRequestVendorAndBuyer`, `CreatePO_ByBuyer_CreatesLinkedPurchaseOrder` |
| BR-07 Receipt closes the request | TS-09 | `PostedReceipt_ClosesRequest` |
| BR-08 Visibility | TS-10, TS-12 | `Visibility_Requester_SeesOnlyOwnRequests`, `Visibility_Manager_SeesOwnDepartmentWithoutDrafts`, `Visibility_FinanceBuyerAdmin` |
| BR-09 Overdue requests | TS-11 | `Reminder_IsDueAfterTheDelay`, `Reminder_IsNotDueBeforeTheDelayOrWhenDecided` |
| BR-10 History never changed | TS-07 | `Rejected_IsRevisedResubmittedAndApproved` (the rejection stays in the history) |

