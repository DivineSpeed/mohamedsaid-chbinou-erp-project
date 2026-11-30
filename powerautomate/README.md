# Power Automate: purchase request flows

| File | Flow | Type | Started by |
|---|---|---|---|
| `PR-Approval.zip` | **PR - Approval** | approval | the **Submit** button in the app |
| `PR-RunRequestAction.zip` | **PR - Run request action** | action on a request | the **Revise** and **Create purchase order** buttons in the app |
| `PR-DecisionNotification.zip` | **PR - Decision notification** | notification (event-triggered) | a change to a purchase request in Business Central |
| `PR-DailyReminder.zip` | **PR - Daily reminder** | scheduled | every weekday at 08:00 (Paris time) |

The flows live in the service account's Power Platform developer environment, next to the app, and are owned by `svc.purchasing`. Business Central is called through the Dynamics 365 Business Central connector (environment `DEV`, company `CRONUS FR`, API `erpigl5/purchaseRequest/v1.0`). Every status change is made by a Business Central action (`submit`, `approve`, `reject`, `reopen`, `createPurchaseOrder`), never by setting the status directly. Emails are sent from the service account's mailbox ("Purchasing Notifications").

## Common design
- **Connections:** the flows run with the **service account's connections**. For the two flows started from the app this is set explicitly (flow details → *Run only users* → *Connections used*), because a flow started from Power Apps otherwise uses the connections of the person who pressed the button. The service account has the Admin role in Business Central.
- **Try / Catch:** the work is inside a `Try` scope. A `Catch` scope runs if `Try` fails or times out: it emails the administrator the request, Business Central's error message and a link to the failed run, and adds a row to the SharePoint list **Error Log** (`https://utm1987.sharepoint.com/sites/Purchasing`, columns Flow, Request No., Error, Run link).

### Flows started from the app
- **Trigger:** Power Apps (V2). The app passes the request's `id`.
- **Caller check:** the flow reads who pressed the button (`x-ms-user-email` header of the trigger) and looks up that user's role in `prUserSetups` before acting. Without this check, anyone able to start the flow could act through the service account.
- **Reply to the app:** every reply has the same four text outputs: `result` (`OK` or `Error`), `status`, `pono` (purchase order number), `message`. When the work fails while the app is still waiting, `Catch` replies with Business Central's message.

## PR - Run request action
Input: `RequestId`, `Action` (`reopen` or `createPurchaseOrder`).
1. Read the request and the caller's role.
2. **Allowed** if the caller is Admin, or `reopen` on their own request, or `createPurchaseOrder` by a Buyer. Otherwise reply "You are not allowed to do this on this request." and stop.
3. Run the matching Business Central action (`purchaseRequest-reopen` or `purchaseRequest-createPurchaseOrder`), read the request again, reply with its status and purchase order number.

## PR - Approval
Input: `RequestId`.
1. **Try submit:** read the request and the caller's role; allowed for the requester or an Admin; run `purchaseRequest-submit`; reply to the app at once ("Submitted for approval to …"). **Catch submit** replies with Business Central's message (for example "has no lines"), emails the administrator and logs the error.
2. **Try approvals** (only when the submit worked), a loop until the status is Approved, Rejected or Failed (at most 10 rounds, timeout 30 days):
   - read the request and start an approval (*Approve/Reject - First to respond*) for its **current approver**, with requester, department, amount and justification;
   - run `purchaseRequest-approve` or `purchaseRequest-reject` with the approver's email and comment (a rejection without comment is sent as "No reason given in the approval", because Business Central requires a reason);
   - read the new status. Business Central decides whether a second level is needed: above the finance threshold the status becomes Pending Finance with the finance director as current approver, and the loop asks again.
   - if a Business Central call fails, the round marks the status `Failed` and the loop stops instead of asking the approver again.
3. **Catch approvals** runs after the loop in every case: it ends quietly when the status is Approved or Rejected, otherwise it emails the administrator and logs the error.

## PR - Decision notification
Trigger: Business Central *When a record is modified (V3)* on `purchaseRequests`. The trigger only gives the record's id, so the flow reads the request first.
1. **Switch** on the status:
   - **Approved:** email the requester that the request is approved and will be ordered, then post a message in the Teams channel **Purchasing › Buyers** (request number, description, requester, department, amount) so the buyers know there is something to order.
   - **Rejected:** read the request's approval entries (`prApprovalEntries`) and email the requester the reason given by the approver (the latest entry), with a hint to revise and resubmit it in the app.
   - any other status: nothing.
2. Approvers do not need this flow: they are notified by the approval email of **PR - Approval** and by the daily reminder.

## PR - Daily reminder
Trigger: recurrence, Monday to Friday at 08:00 (Paris time).
1. List the purchase requests and keep those whose `reminderDue` is true. Business Central computes `reminderDue` (waiting for a decision longer than *Reminder After (days)* in PR Setup, 2 days); it is a calculated field, so the flow filters with a *Filter array* step.
2. For each of them, email the current approver: request number, description, requester, amount and the date it has been waiting since, with a reminder to answer the approval email.

## Tests (2026-11-29)
- **PR - Run request action:** `reopen` on an approved request (forced failure: Business Central refuses, email and Error Log row with the run link); a requester revises her own rejected request from the app; a buyer creates purchase orders from the app (purchase order number returned to the app).
- **PR - Approval:** submit of a request without lines (forced failure: reply with Business Central's message, email, Error Log row); 3,300 € request approved by the manager in the email (Approved, manager recorded as decider with his comment); 5,750 € request approved by the manager (Pending Finance), then by the finance director (Approved, two history entries); rejection without comment, revise, resubmit, approval.
- **PR - Decision notification:** approval → "approved" email to the requester; rejection with a reason → "rejected" email with that reason; forced failure (invalid record id) → email and Error Log row. *2026-11-30:* PR-00025 (320 €, Production) approved by the department manager → "approved" email to the requester and a post in *Purchasing › Buyers*.
- **PR - Daily reminder:** with *Reminder After (days)* set to 0 for the test, a waiting request produced a reminder to its approver; forced failure (invalid filter) → email and Error Log row.

## Import
Power Automate → *My flows* → *Import* → *Import Package (Legacy)* → choose the `.zip`, then select or create the connections (Business Central, Approvals, Office 365 Outlook, SharePoint) during import. After import: for the two flows started from the app, set *Run only users → Connections used* to the service account's connections, and add them to the app while signed in as the flow owner. Turn the two automated flows on.
