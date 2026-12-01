# Test dataset and scenarios

How the solution was tested end to end: the dataset used, and the scenarios run through the Power Apps app, the Power Automate flows and Business Central, with their expected and actual results.

The business rules are also covered by **automated tests** in Business Central (19 tests, `nav/test`, see [its README](../nav/test/README.md)); scenario TS-14 runs them.

## 1. Test dataset

### 1.1 Users and roles (Purchase Request User Setup)

| User | Role | Department |
|---|---|---|
| Emna Hammami | Requester | Sales (`VENTES`) |
| Youssef Jaziri | Manager | Sales (`VENTES`) |
| Amine Ferchichi | Requester | Production (`FABR`) |
| Ranim Jemaa | Manager | Production (`FABR`) |
| Salma Gharbi | Finance Director | — |
| Karim Mansouri | Buyer | — |
| Administrator | Admin | — |
| `svc.purchasing` (Purchasing Notifications) | service account used by the flows | — |

### 1.2 Setup

| Setting | Value |
|---|---|
| Request numbers | number series `PR` (PR-00001…) |
| Finance threshold | 5,000.00 € (level 2 when the total is strictly above) |
| Reminder after | 2 days |

### 1.3 Items and vendors

| Item | Description | Unit cost | Opening stock | Vendor |
|---|---|---|---|---|
| 1000 | Laptop 14-inch | 1,150.00 | 10 | 20000 |
| 1001 | Monitor 27-inch | 240.00 | 20 | 20000 |
| 1002 | Docking station | 160.00 | 15 | 30000 |
| 1003 | Ergonomic office chair | 320.00 | 10 | 30000 |

### 1.4 Requests

Requests used by the scenarios.

| Request | Requester | Lines | Total | Created in | Final status |
|---|---|---|---|---|---|
| Monitors for the sales team | Emna | 1001 × 4 | 960.00 | TS-02 | Draft |
| Docking stations for the workshop | Amine | 1002 × 2 | 320.00 | TS-05 | Ordered (TS-08) |
| Laptops for new sales staff | Emna | 1000 × 5 | 5,750.00 | TS-06 | Closed (TS-09) |
| Monitors for the workshop | Amine | 1001 × 3, then × 4 | 960.00 | TS-07 | Approved |
| Docking stations for the sales desks | Emna | 1002 × 3 | 480.00 | prepared for TS-11 | Submitted, waiting more than 2 days |
| Office chairs for the workshop | Amine | 1003 × 16 | 5,120.00 | prepared for TS-11 | Pending Finance, waiting more than 2 days |

## 2. Scenarios

Each scenario includes:
- **Requirements covered:** the functional requirements (FR), business rules (BR) and non-functional requirements (NFR) of the requirements specification that the scenario checks.
- **Actors:** the users (demo accounts) who perform the steps.
- **Preconditions:** what must exist before the scenario starts; when an earlier scenario does not produce it, it is prepared beforehand.
- **Status:** the overall outcome of the scenario: Pass when every step passes, otherwise Fail.
- **Step table:** each step with its actor, the action, the expected result and the actual **Result** (Pass / Fail, with a note when it differs from the expected result).

Scenarios are run in order.

### TS-01 Role-based home screen

| | |
|---|---|
| **Requirements covered** | BR-08, NFR-06 |
| **Actors** | every user |
| **Preconditions** | users set up in Purchase Request User Setup; app shared with them |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna, Amine | Open the app | Header: "Requester · department" <br> Buttons: View requests, New request | Pass |
| 2 | Youssef, Ranim | Open the app | Header: "Manager · department" <br> Buttons: View requests, My approvals | Pass |
| 3 | Salma | Open the app | Header: "Finance Director" <br> Buttons: View requests, My approvals | Pass |
| 4 | Karim | Open the app | Header: "Buyer" <br> Buttons: View requests, Purchasing | Pass |
| 5 | Administrator | Open the app | Header: "Admin" <br> Buttons: all buttons | Pass |

### TS-02 Create and edit a draft with lines

| | |
|---|---|
| **Requirements covered** | FR-01–FR-04, BR-02 |
| **Actors** | Emna (requester) |
| **Preconditions** | none |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | New request: <br> Description: "Monitors for the sales team" <br> Justification: "The sales advisers work on laptop screens only; a 27-inch monitor each will speed up quote preparation." <br> Needed by: empty <br> Save | Request created with status Draft <br> Department filled in from the user setup (VENTES) | Pass |
| 2 | Emna | + Add line: item 1001 (Monitor 27-inch), quantity 3; save | Estimated cost pre-filled with 240.00 <br> Line amount 720.00 <br> Total 720.00 | Pass |
| 3 | Emna | + Add line: item 1002 (Docking station), quantity 1; save | Line amount 160.00 <br> Total 880.00 | Pass |
| 4 | Emna | Change the first line to quantity 4; delete the second line | Total 960.00 <br> Status still Draft, with Edit / Submit / Delete | Pass |

### TS-03 Delete a draft

| | |
|---|---|
| **Requirements covered** | FR-04, BR-02 |
| **Actors** | Emna (requester) |
| **Preconditions** | a saved draft request of Emna with at least one line (created as in TS-02) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | Open the draft | Detail with Edit / Submit / Delete | Pass |
| 2 | Emna | Delete | Confirmation asked (Confirm delete) | Pass |
| 3 | Emna | Confirm delete | The request and its lines are deleted <br> It no longer appears in the list | Pass |

### TS-04 Submit refused, error handling

| | |
|---|---|
| **Requirements covered** | BR-01, NFR-04 |
| **Actors** | Emna (requester); administrator |
| **Preconditions** | none |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | New request: <br> Description: "Headsets for the sales desk" <br> Justification: "Two headsets are broken and customer calls are hard to hear." <br> Save, without adding a line <br> Submit | Message: "Purchase request PR-… has no lines. Add at least one item before submitting." <br> Status stays Draft | Pass |
| 2 | Administrator | Check the mailbox | Email "Flow failure: PR - Approval (submit)" <br> Contains the same message and a link to the flow run | Pass |
| 3 | Administrator | Open the SharePoint list Error Log | New row: flow, request number, error message, run link | Pass |
| 4 | Emna | Delete the request | The request no longer appears in the list | Pass |

### TS-05 Approval by the manager, amount ≤ 5,000 €

| | |
|---|---|
| **Requirements covered** | FR-05, FR-08–FR-11, FR-16, FR-17, BR-03, BR-04 |
| **Actors** | Amine (requester), Ranim (manager), Karim (buyer) |
| **Preconditions** | none |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Amine | New request: <br> Description: "Docking stations for the workshop" <br> Justification: "Two inspection benches now use laptops; a docking station connects each one to the bench screen and scanner." <br> Line: item 1002 × 2 <br> Submit | Total 320.00 <br> Message: "Submitted for approval to ranim.jemaa@…" <br> Status Submitted, no Edit / Delete | Pass |
| 2 | Ranim | Open the approval in Outlook (or Teams) | Approval with the request number, requester, department, amount and justification <br> Buttons Approve / Reject | Pass |
| 3 | Ranim | Approve with the comment "OK, needed for the benches." | Status **Approved** (320.00 ≤ 5,000.00: no finance step) <br> History: level 1, Ranim, Approved, her comment | Pass |
| 4 | Amine | Check the mailbox | "Approved" email for the request | Pass |
| 5 | Karim | Open the Teams channel Purchasing › Buyers | Post: "Purchase request PR-… is approved and ready to order: Docking stations for the workshop (Amine Ferchichi, FABR, 320.00 EUR)…" | Pass |

### TS-06 Two-level approval, amount > 5,000 €

| | |
|---|---|
| **Requirements covered** | FR-10, FR-11, FR-12, BR-04 |
| **Actors** | Emna (requester), Youssef (manager), Salma (finance director) |
| **Preconditions** | none |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | New request: <br> Description: "Laptops for new sales staff" <br> Justification: "Five sales advisers join on 4 January and need a laptop on their first day." <br> Needed by: 04/01/2027 <br> Line: item 1000 × 5 <br> Submit | Total 5,750.00 <br> Status Submitted, current approver Youssef | Pass |
| 2 | Youssef | My approvals | The request is listed at level 1 | Pass |
| 3 | Youssef | Approve in the email with the comment "Approved for the new hires." | Status **Pending Finance** (5,750.00 > 5,000.00) <br> Current approver Salma <br> No email to Emna yet | Pass |
| 4 | Salma | My approvals | The request is listed with "Level 2 · finance" | Pass |
| 5 | Salma | Approve in the email with the comment "Budget confirmed." | Status **Approved** <br> History: level 1 Youssef, level 2 Salma <br> Emna receives the "approved" email | Pass |

### TS-07 Rejected → revised → approved

| | |
|---|---|
| **Requirements covered** | FR-07, FR-16, BR-05 |
| **Actors** | Amine (requester), Ranim (manager) |
| **Preconditions** | none |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Amine | New request: <br> Description: "Monitors for the workshop" <br> Justification: "The planning boards of the workshop workstations will be shown on screens instead of paper." <br> Line: item 1001 × 3 <br> Submit | Total 720.00 <br> Status Submitted | Pass |
| 2 | Ranim | Reject in the email with the comment "Please order one more for the new workstation." | Status **Rejected** <br> Amine receives the "rejected" email with Ranim's reason | Pass |
| 3 | Amine | Open the request; Revise | Status **Draft** <br> The rejection stays in the history | Pass |
| 4 | Amine | Edit the line to quantity 4; Submit | Total 960.00 <br> Status Submitted | Pass |
| 5 | Ranim | Approve in the email with the comment "Thanks, approved." | Status **Approved** <br> History: Rejected, then Approved | Pass |

### TS-08 Purchase order from an approved request

| | |
|---|---|
| **Requirements covered** | FR-13, FR-14, BR-06 |
| **Actors** | Karim (buyer); administrator |
| **Preconditions** | "Docking stations for the workshop" and "Laptops for new sales staff" Approved (TS-05, TS-06) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Karim | Purchasing: select "Docking stations for the workshop", vendor 30000, Create purchase order | Message: "Purchase order … created for PR-…" <br> The request moves to the Ordered list with the order number and vendor <br> Status **Ordered** | Pass |
| 2 | Karim | Same for "Laptops for new sales staff" with vendor 20000 | Same result | Pass |
| 3 | Administrator | Business Central: open both purchase orders | Each order has: the vendor, Purch. Request No., the department, the request's lines with quantities and costs | Pass |

### TS-09 Receipt closes the request

| | |
|---|---|
| **Requirements covered** | FR-15, BR-07 |
| **Actors** | Karim (buyer), in Business Central |
| **Preconditions** | "Laptops for new sales staff" Ordered (TS-08) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Karim | Open the purchase order of "Laptops for new sales staff"; Post → Receive | Receipt posted <br> Stock of item 1000 increases by 5 | Pass |
| 2 | Karim | Open the request (Business Central or app) | Status **Closed** <br> Shown as received in the app's Ordered list | Pass |

### TS-10 Visibility by role

| | |
|---|---|
| **Requirements covered** | BR-08, NFR-02 |
| **Actors** | every user |
| **Preconditions** | the requests of section 1.4 exist in both departments (the two prepared for TS-11 included) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | View requests | Only her own requests, her draft included | Pass |
| 2 | Amine | View requests | Only his own requests | Pass |
| 3 | Youssef | View requests | Sales requests, except Emna's draft <br> No Production request | Pass |
| 4 | Ranim | View requests | Production requests <br> No Sales request | Pass |
| 5 | Salma, Karim | View requests | Every request except drafts | Pass |
| 6 | Administrator | View requests | Every request, drafts included | Pass |

### TS-11 Daily reminder

| | |
|---|---|
| **Requirements covered** | FR-18, BR-09 |
| **Actors** | Youssef (manager), Salma (finance director) |
| **Preconditions** | "Docking stations for the sales desks" (Submitted, waiting for Youssef) and "Office chairs for the workshop" (Pending Finance, waiting for Salma), with no decision for more than 2 days <br> A weekday 08:00 reminder has run since then |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Youssef | Check the mailbox | Reminder email for "Docking stations for the sales desks": request number, description, requester, amount, waiting since, with a reminder to answer the approval email | Pass |
| 2 | Salma | Check the mailbox | Reminder email for "Office chairs for the workshop", with the same details | Pass |
| 3 | Youssef, Salma | My approvals | The waiting request shows the **Overdue** badge | Pass |

### TS-12 Read-only requests in the app

| | |
|---|---|
| **Requirements covered** | BR-02, NFR-03, NFR-06 |
| **Actors** | Emna (requester), Youssef (manager) |
| **Preconditions** | "Laptops for new sales staff" Closed (TS-09); "Docking stations for the sales desks" Submitted (prepared for TS-11) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Emna | Open "Laptops for new sales staff" (Closed) | Details, lines and history shown <br> No Edit / Submit / Delete / Revise button | Pass |
| 2 | Emna | Open "Docking stations for the sales desks" (Submitted) | No Edit / Submit / Delete button: a submitted request can no longer be changed | Pass |
| 3 | Youssef | Open the same request | Details and lines shown <br> No Edit / Submit / Delete button: only the requester can change a draft <br> The decision is made in the approval email | Pass |

### TS-13 Reports

| | |
|---|---|
| **Requirements covered** | FR-21, FR-22 |
| **Actors** | administrator, Youssef (Business Central) |
| **Preconditions** | "Laptops for new sales staff" Closed (TS-09) |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Administrator | Print the "Purchase Request" report for "Laptops for new sales staff" | Header (requester, department, dates, vendor, purchase order) <br> The line and total 5,750.00 <br> Two history entries | Pass |
| 2 | Youssef | Print "Purchase Requests by Department" | Only Sales requests, without drafts <br> Subtotals and a total | Pass |

### TS-14 Automated tests

| | |
|---|---|
| **Requirements covered** | BR-01–BR-09 |
| **Actors** | administrator (VS Code + Business Central) |
| **Preconditions** | main extension published; test app symbols downloaded |
| **Status** | Pass |

| # | Actor | Action | Expected result | Result |
|---|---|---|---|---|
| 1 | Administrator | Publish `nav/test` (F5) | AL Test Tool opens | Pass |
| 2 | Administrator | Get Test Codeunits by Range `50151..50154`; Run Tests | 19 successful, 0 failed | Pass |
| 3 | Administrator | Check the Purchase Requests list and Purchase Request User Setup | No test data left (`PRTEST-…` requests, `test.…@example.com` users) | Pass |

## 3. Summary

| Scenario | Status |
|---|---|
| TS-01 Role-based home screen | Pass |
| TS-02 Create and edit a draft | Pass |
| TS-03 Delete a draft | Pass |
| TS-04 Submit refused, error handling | Pass |
| TS-05 Manager approval ≤ 5,000 € | Pass |
| TS-06 Two-level approval > 5,000 € | Pass |
| TS-07 Rejected → revised → approved | Pass |
| TS-08 Purchase order | Pass |
| TS-09 Receipt closes the request | Pass |
| TS-10 Visibility by role | Pass |
| TS-11 Daily reminder | Pass |
| TS-12 Read-only requests in the app | Pass |
| TS-13 Reports | Pass |
| TS-14 Automated tests | Pass |
