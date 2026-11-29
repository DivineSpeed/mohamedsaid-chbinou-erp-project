# Power Automate: purchase request flows

| File | Flow | Started by |
|---|---|---|
| `PR-Approval.zip` | **PR - Approval** | the **Submit** button in the app |
| `PR-RunRequestAction.zip` | **PR - Run request action** | the **Revise** and **Create purchase order** buttons in the app |

The flows live in the service account's Power Platform developer environment, next to the app, and are owned by `svc.purchasing`. Business Central is called through the Dynamics 365 Business Central connector (environment `DEV`, company `CRONUS FR`, API `erpigl5/purchaseRequest/v1.0`). Every status change is made by a Business Central action (`submit`, `approve`, `reject`, `reopen`, `createPurchaseOrder`), never by setting the status directly.

## Common design
- **Trigger:** Power Apps (V2). The app passes the request's `id`.
- **Connections:** the flows run with the **service account's connections** for every user (flow details → *Run only users* → *Connections used*). The service account has the Admin role in Business Central.
- **Caller check:** the flow reads who pressed the button (`x-ms-user-email` header of the trigger) and looks up that user's role in `prUserSetups` before acting. Without this check, anyone able to start the flow could act through the service account.
- **Try / Catch:** the work is inside a `Try` scope. A `Catch` scope runs if `Try` fails or times out. It answers the app with Business Central's message (when the app is still waiting), emails the administrator the request, the error and a link to the failed run, and adds a row to the SharePoint list **Error Log** (`https://utm1987.sharepoint.com/sites/Purchasing`, columns Flow, Request No., Error, Run link).
- **Reply to the app:** every reply has the same four text outputs: `result` (`OK` or `Error`), `status`, `pono` (purchase order number), `message`.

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

## Tests (2026-11-29)
- Forced failures: `reopen` on an approved request (Business Central refuses, email and Error Log row with the run link); submit of a request without lines (reply with Business Central's message, email, Error Log row).
- Requester revises her own rejected request from the app; buyer creates a purchase order from the app (purchase order number returned to the app).
- 3,300 € request: manager approves in the email, request Approved with the manager as decider and his comment.
- 5,750 € request: manager approves (Pending Finance), finance director approves, request Approved with two history entries.
- Rejection without comment, revise, resubmit, approval.

## Import
Power Automate → *My flows* → *Import* → *Import Package (Legacy)* → choose the `.zip`, then select or create the connections (Business Central, Approvals, Office 365 Outlook, SharePoint) during import. After import: set *Run only users → Connections used* to the service account's connections, and add the flows to the app while signed in as the flow owner.
