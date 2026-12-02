# User guide: Purchase Request Management

How to use the **Purchase Requests** app, the approval emails and Business Central, role by role. For how the solution is built, see the [technical documentation](technical-doc.md).

## 1. The process

<p align="center">
  <img src="diagrams/02-bpmn-approval-process.svg" alt="Purchase request process" width="100%">
  <br>
  <em>Figure 1. Purchase request process</em>
</p>

The diagram has one lane per participant:
- **Requester:** creates the request and its lines, then submits it.
- **System (Business Central and Power Automate):** checks the request, sends it for approval, records each decision, reminds approvers who wait too long, and notifies the requester and the buyers.
- **Department manager:** reviews the request (level 1).
- **Finance director:** reviews it too when the amount is above 5,000 € (level 2).
- **Buyer:** chooses the vendor, creates the purchase order and posts the goods receipt, which closes the request.

A rejected request goes back to the requester, who can revise it and submit it again.

## 2. Who does what

<p align="center">
  <img src="diagrams/01-use-cases.svg" alt="Use cases" width="100%">
  <br>
  <em>Figure 2. Use cases</em>
</p>

| Role | Main tasks |
|---|---|
| Requester | create and edit draft requests and their lines, submit them, follow their status, revise a rejected request |
| Department manager | approve or reject the requests of their department (level 1), see the approval queue |
| Finance director | approve or reject requests above 5,000 € (level 2), see the approval queue |
| Buyer | create purchase orders from approved requests, post goods receipts |
| Administrator | configure the setup and numbering, manage users and roles |
| Scheduler (system) | sends the daily reminders for overdue approvals |

## 3. Getting started

1. Open the **Purchase Requests** app from the link shared with you, and sign in with your Microsoft 365 account.
2. The home screen greets you and shows your **role** and **department** in the header.
3. If the screen says *"Your account is not set up for purchase requests yet"*, ask the administrator to add you in Purchase Request User Setup.

<p align="center">
  <img src="images/home-not-set-up.png" alt="Message for a user who is not set up yet" width="80%">
  <br>
  <em>Figure 3. Message for a user who is not set up yet</em>
</p>

### 3.1 Request statuses

| Status | Meaning |
|---|---|
| Draft | being prepared by the requester; only the requester (and the administrator) can see it |
| Submitted | waiting for the department manager's decision |
| Pending Finance | approved by the manager, waiting for the finance director (amount above 5,000 €) |
| Approved | approved; waiting for the buyer to order it |
| Rejected | rejected by an approver, with a reason; the requester can revise it |
| Ordered | a purchase order has been created |
| Closed | the goods have been received |

### 3.2 Screens everyone uses

**Home**
- Three counters for your role (first row):

  | Role | Counters |
  |---|---|
  | Requester | My drafts · In approval · Rejected, to revise |
  | Manager | Waiting for my approval · In approval (department) · Approved |
  | Finance director | Waiting for my approval · In approval (all) · Approved |
  | Buyer | Approved, to order · Ordered, awaiting receipt · In approval |
  | Administrator | In approval · Approved, to order · Ordered, awaiting receipt |

- Three amounts (second row): *Value in approval*, *Value approved, not yet ordered*, *Requests created this month*.
- Buttons for your role: *View requests*, *New request*, *My approvals*, *Purchasing*, and *Refresh* to reload the figures.

<p align="center">
  <img src="images/home-requester.png" alt="Home screen of a requester" width="80%">
  <br>
  <em>Figure 4. Home screen of a requester</em>
</p>
<p align="center">
  <img src="images/home-manager.png" alt="Home of a manager" width="45%">
  <img src="images/home-finance.png" alt="Home of the finance director" width="45%">
  <img src="images/home-buyer.png" alt="Home of the buyer" width="45%">
  <img src="images/home-admin.png" alt="Home of the administrator" width="45%">
  <br>
  <em>Figure 5. Home screens of a manager, the finance director, the buyer and the administrator</em>
</p>

**Requests** (*View requests*)
- The requests you are allowed to see (see 3.3), with number, description, requester and department, status and total.
- *Search by number or description*, and a status filter.
- Select a request to open its detail.

<p align="center">
  <img src="images/requests-list.png" alt="Request list" width="80%">
  <br>
  <em>Figure 6. Request list</em>
</p>
<p align="center">
  <img src="images/list-filtered.png" alt="Request list filtered by status" width="80%">
  <br>
  <em>Figure 7. Request list filtered by status</em>
</p>

**Request detail**
- The request's information, its total and status, its lines and its approval history (who decided, when, at which level, with which comment).
- Buttons appear only when you can use them (for example *Edit*, *Submit* and *Delete* on your own draft).

<p align="center">
  <img src="images/request-detail.png" alt="Request detail with its approval history" width="80%">
  <br>
  <em>Figure 8. Request detail with its approval history</em>
</p>
<p align="center">
  <img src="images/read-only-closed.png" alt="A closed request: no action buttons" width="80%">
  <br>
  <em>Figure 9. A closed request: no action buttons</em>
</p>

### 3.3 What you can see

| Role | Sees |
|---|---|
| Requester | your own requests, drafts included |
| Manager | the requests of your department, once submitted |
| Finance director, buyer | all requests, once submitted |
| Administrator | all requests |

The same rule applies in Business Central and in the reports.

<p align="center">
  <img src="images/list-manager.png" alt="List of a manager" width="45%">
  <img src="images/list-admin.png" alt="List of the administrator" width="45%">
  <br>
  <em>Figure 10. What a manager sees (own department, no drafts) and what the administrator sees (everything)</em>
</p>

## 4. Requester

### 4.1 Create a request
1. Home → **New request**.
2. Fill in:
   - **Description** (required): what you need, for example "Monitors for the sales team".
   - **Justification** (required): why you need it.
   - **Needed by** (optional).
   - The **department** is filled in from your user setup.
3. Select **Create request**. The request is created as **Draft**.

<p align="center">
  <img src="images/request-new.png" alt="New request form" width="80%">
  <br>
  <em>Figure 11. New request form</em>
</p>

### 4.2 Add, change or delete lines
1. On the request, select **+ Add line**.
2. Choose the **item**; its details (stock, unit cost) appear on the right.
3. Enter the **quantity**. The **estimated unit cost** is pre-filled with the item's cost; change it if you have a quote.
4. Select **Save line**. The line amount and the request total are updated.
5. To change a line, select it, edit it and save; to remove it, select **Delete line** → **Confirm delete**.
6. Select **Done** to go back to the request.

<p align="center">
  <img src="images/line-edit.png" alt="Line editor" width="80%">
  <br>
  <em>Figure 12. Line editor</em>
</p>

### 4.3 Submit a request
1. Open your draft → **Submit**.
2. Business Central checks the request: it needs a justification and at least one line with a quantity above 0. If something is missing, a message tells you what to fix.
3. When it is accepted, the app shows *"Submitted for approval to …"* with your manager's name, and the status becomes **Submitted**.
4. From now on the request can no longer be changed.

<p align="center">
  <img src="images/request-submitted.png" alt="Request submitted" width="80%">
  <br>
  <em>Figure 13. Request submitted</em>
</p>
<p align="center">
  <img src="images/submit-error.png" alt="Submit refused: the request has no lines" width="80%">
  <br>
  <em>Figure 14. Submit refused: the request has no lines</em>
</p>

### 4.4 Follow a request
- Open it from **View requests**: the status and the approval history show where it is.
- You receive an email when it is **approved**, or **rejected** with the approver's reason.

<p align="center">
  <img src="images/rejected-email.png" alt="Rejection email" width="80%">
  <br>
  <em>Figure 15. Rejection email</em>
</p>
<p align="center">
  <img src="images/approved-email.png" alt="Approval email received by the requester" width="80%">
  <br>
  <em>Figure 16. Approval email received by the requester</em>
</p>

### 4.5 Revise a rejected request
1. Open the rejected request: the reason is in the approval history.
2. Select **Revise**: the request goes back to **Draft** and the rejection stays in the history.
3. Change what was asked (**Edit**, lines) and **Submit** it again.

<p align="center">
  <img src="images/rejected-revise.png" alt="Rejected request with the Revise button" width="80%">
  <br>
  <em>Figure 17. Rejected request with the Revise button</em>
</p>
<p align="center">
  <img src="images/revised-approved.png" alt="History of a request rejected, revised and approved" width="80%">
  <br>
  <em>Figure 18. History of a request rejected, revised and approved</em>
</p>

### 4.6 Delete a draft
1. Open your draft → **Delete** → **Confirm delete**.
2. Only drafts can be deleted; a submitted request stays in the history.

<p align="center">
  <img src="images/delete-confirm.png" alt="Deleting a draft" width="80%">
  <br>
  <em>Figure 19. Deleting a draft</em>
</p>

## 5. Department manager

### 5.1 Approve or reject
1. When one of your department's requests is submitted, you receive an **approval request** in **Outlook** and in **Teams**, with the requester, department, amount and justification.
2. Select **Approve** or **Reject** and add a comment.
   - A rejection should always say why: the requester receives your comment.
3. Your decision is recorded in the request's history under your name.
4. If the amount is above 5,000 €, the request then goes to the finance director; otherwise it is **Approved**.

<p align="center">
  <img src="images/approval-email.png" alt="Approval request in Outlook" width="80%">
  <br>
  <em>Figure 20. Approval request in Outlook</em>
</p>
<p align="center">
  <img src="images/approval-teams.png" alt="Approval request in Teams" width="80%">
  <br>
  <em>Figure 21. Approval request in Teams</em>
</p>
<p align="center">
  <img src="images/pending-finance.png" alt="Request waiting for the finance director after the manager's approval" width="80%">
  <br>
  <em>Figure 22. Request waiting for the finance director after the manager's approval</em>
</p>

### 5.2 My approvals
- Home → **My approvals** shows:
  - **Waiting for your decision:** the requests you have to decide on, with their level and amount; **Overdue** marks those waiting for more than 2 days.
  - **My recent decisions.**
- The decision itself is made in the approval email or in Teams (*Open Outlook* opens your mailbox).

<p align="center">
  <img src="images/my-approvals.png" alt="My approvals" width="80%">
  <br>
  <em>Figure 23. My approvals</em>
</p>

### 5.3 Reminders
- Every working day at 08:00, if a request has been waiting for your decision for more than 2 days, you receive a reminder email.

<p align="center">
  <img src="images/reminder-email.png" alt="Reminder email" width="80%">
  <br>
  <em>Figure 24. Reminder email</em>
</p>

## 6. Finance director

- You decide on requests **above 5,000 €**, after the department manager has approved them (level 2).
- The approval request, **My approvals** (marked *Level 2 · finance*) and the reminders work as for the manager (section 5).
- Your approval makes the request **Approved**; your rejection makes it **Rejected**.

<p align="center">
  <img src="images/approvals-finance.png" alt="Finance director's approval queue" width="80%">
  <br>
  <em>Figure 25. Finance director's approval queue</em>
</p>

## 7. Buyer

### 7.1 Know what to order
- When a request is approved, a message is posted in the Teams channel **Purchasing › Buyers**.
- Home → **Purchasing** lists the requests **Approved, to order**.

<p align="center">
  <img src="images/teams-buyers-post.png" alt="Teams post to the buyers" width="80%">
  <br>
  <em>Figure 26. Teams post to the buyers</em>
</p>

### 7.2 Create the purchase order
1. On **Purchasing**, select an approved request on the left.
2. Choose the **Vendor**.
3. Select **Create purchase order**.
4. The app shows *"Purchase order … created for PR-…"*; the request moves to the **Ordered** list with its order number and vendor, and its status becomes **Ordered**.
5. The purchase order in Business Central carries the vendor, the department, the request's lines and the request number (*Purch. Request No.*).

<p align="center">
  <img src="images/purchasing.png" alt="Purchasing screen" width="80%">
  <br>
  <em>Figure 27. Purchasing screen</em>
</p>
<p align="center">
  <img src="images/po-created.png" alt="Purchase order created" width="80%">
  <br>
  <em>Figure 28. Purchase order created</em>
</p>
<p align="center">
  <img src="images/purchase-order-bc.png" alt="Purchase order in Business Central" width="80%">
  <br>
  <em>Figure 29. Purchase order in Business Central</em>
</p>

### 7.3 Receive the goods
1. In Business Central, open the purchase order (Purchase Orders list).
2. When the goods arrive, select **Post** → **Receive**.
3. The request becomes **Closed** automatically.

<p align="center">
  <img src="images/request-closed-bc.png" alt="Request closed after the receipt" width="80%">
  <br>
  <em>Figure 30. Request closed after the receipt</em>
</p>
<p align="center">
  <img src="images/request-closed.png" alt="The closed request in the app" width="80%">
  <br>
  <em>Figure 31. The closed request in the app</em>
</p>

## 8. Administrator

Administration is done in **Business Central**:
- **Purchase Request Setup:** number series of the requests (`PR`), finance threshold (5,000 €), reminder delay (2 days).
- **Purchase Request User Setup:** one row per user: email, full name, role (Requester, Manager, Finance Director, Buyer, Admin) and department. A department's manager is the user with the role Manager in that department.
- **Users / permission sets:** give each user the permission set of their role (`PR-REQUESTER`, `PR-APPROVER`, `PR-BUYER`, `PR-ADMIN`).
- **Reports:** *Purchase Request* (one request with its lines and history) on the request card; *Purchase Requests by Department* (requests by department and status, with totals) on the request list.
- **Errors:** when a flow fails you receive an email with the error and a link to the run, and a row is added to the SharePoint list **Error Log** on the Purchasing site.

<p align="center">
  <img src="images/bc-pr-setup.png" alt="Purchase Request Setup" width="80%">
  <br>
  <em>Figure 32. Purchase Request Setup</em>
</p>
<p align="center">
  <img src="images/bc-user-setup.png" alt="Purchase Request User Setup" width="80%">
  <br>
  <em>Figure 33. Purchase Request User Setup</em>
</p>
<p align="center">
  <img src="images/error-log.png" alt="Error Log list" width="80%">
  <br>
  <em>Figure 34. Error Log list</em>
</p>

In the app, the administrator sees every request and every button.
