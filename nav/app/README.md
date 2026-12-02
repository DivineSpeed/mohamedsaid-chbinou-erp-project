# Business Central extension (AL)

The AL extension **Purchase Request Management** (publisher ERP-IGL5, version 1.0.0.0, object IDs 50100–50149, Business Central application 27 or later, runtime 16). It adds the purchase request tables, the business rules, the Business Central pages and reports, the API pages used by Power Apps and Power Automate, and the permission sets.

How the parts work together, the rules and where they are enforced: see the [technical documentation](../../docs/technical-doc.md#2-business-central-extension-navapp). The automated tests are in a separate extension: [`nav/test`](../test/README.md).

## Files

| File | What it is |
|---|---|
| `app.json` | the extension's identity, version, ID range and target Business Central version |
| `WebServices.xml` | publishes the Purchase Request List as the classic web service `PurchaseRequests` (OData V4 and SOAP) when the extension is installed |
| `.vscode/launch.json` | publishes the extension to the sandbox `DEV` and opens Business Central (F5) |

### `src/tables`
| File | Object | What it stores |
|---|---|---|
| `PRSetup.Table.al` | table 50100 *PR Setup* | the single setup record: number series of the requests, finance threshold, reminder delay |
| `PRUserSetup.Table.al` | table 50101 *PR User Setup* | one row per user: email, full name, role, department |
| `PurchaseRequestHeader.Table.al` | table 50102 *Purchase Request Header* | the request: number, description, justification, requester, department, dates, status, total, current approver, vendor, purchase order; numbering and the change/delete checks on insert, modify and delete |
| `PurchaseRequestLine.Table.al` | table 50103 *Purchase Request Line* | the request's lines: item, quantity, unit, estimated cost, line amount (description, unit and cost filled in from the item) |
| `PRApprovalEntry.Table.al` | table 50104 *PR Approval Entry* | the approval history: one entry per decision (level, approver, decision, comment, date-time) |
| `PRPurchaseHeader.TableExt.al` | table extension 50100 | adds *Purch. Request No.* to purchase orders |

### `src/enums`
| File | Object | Values |
|---|---|---|
| `PRStatus.Enum.al` | enum 50100 *PR Status* | Draft, Submitted, Pending Finance, Approved, Rejected, Ordered, Closed |
| `PRRole.Enum.al` | enum 50101 *PR Role* | Requester, Manager, Finance Director, Buyer, Admin |
| `PRDecision.Enum.al` | enum 50102 *PR Decision* | Approved, Rejected |

### `src/codeunits`
| File | Object | What it does |
|---|---|---|
| `PRManagement.Codeunit.al` | codeunit 50100 *PR Management* | all the business rules: submit, approve, reject, reopen, create the purchase order, close on receipt, who may change what, visibility by role, reminder due |
| `PREventSubscribers.Codeunit.al` | codeunit 50101 *PR Event Subscribers* | listens to Business Central's purchase posting: when the receipt of a linked purchase order is posted, closes the request |

### `src/pages`
| File | Object | What it shows |
|---|---|---|
| `PRSetup.Page.al` | page 50100 *PR Setup* | the setup record (administrator) |
| `PRUserSetup.Page.al` | page 50101 *PR User Setup* | the users' roles and departments (administrator) |
| `PurchaseRequestList.Page.al` | page 50102 *Purchase Request List* | the requests the user may see, with the two reports |
| `PurchaseRequestCard.Page.al` | page 50103 *Purchase Request Card* | one request with its lines; actions Submit, Approve, Reject, Reopen, Create Purchase Order, Print |
| `PurchaseRequestSubform.Page.al` | page 50104 *Purchase Request Subform* | the lines part of the card |
| `PRApprovalEntries.Page.al` | page 50105 *PR Approval Entries* | the approval history (read-only) |
| `PRDecisionDialog.Page.al` | page 50106 *PR Decision Dialog* | asks for the comment when approving or rejecting in Business Central |
| `PRPurchaseOrder.PageExt.al` | page extension 50100 | shows *Purch. Request No.* on the purchase order |

### `src/api`
API publisher `erpigl5`, group `purchaseRequest`, version `v1.0`.

| File | Object | Entity set | What it offers |
|---|---|---|---|
| `PRAPIPurchaseRequests.Page.al` | page 50120 | `purchaseRequests` | requests (read, create, update, delete), the actions `submit`, `approve`, `reject`, `reopen`, `createPurchaseOrder`, the field `reminderDue` |
| `PRAPIPurchaseRequestLines.Page.al` | page 50121 | `purchaseRequestLines` | request lines (read, create, update, delete) |
| `PRAPIUserSetups.Page.al` | page 50122 | `prUserSetups` | the caller's own role and department (read-only) |
| `PRAPIApprovalEntries.Page.al` | page 50123 | `prApprovalEntries` | the approval history (read-only) |

### `src/reports`
| File | Object | What it prints |
|---|---|---|
| `PurchaseRequest.Report.al` + `layouts/PurchaseRequest.rdl` | report 50100 *Purchase Request* | one request per page: header, lines, total, approval history |
| `PurchaseRequestsByDepartment.Report.al` + `layouts/PurchaseRequestsByDepartment.rdl` | report 50101 *Purchase Requests by Department* | requests grouped by department and status, with subtotals and a total |

### `src/permissions`
| File | Permission set | For |
|---|---|---|
| `PRBasic.PermissionSet.al` | `PR-BASIC` | common rights, included in the four others (not assigned on its own) |
| `PRRequester.PermissionSet.al` | `PR-REQUESTER` | requesters |
| `PRApprover.PermissionSet.al` | `PR-APPROVER` | department managers and the finance director |
| `PRBuyer.PermissionSet.al` | `PR-BUYER` | the buyer |
| `PRAdmin.PermissionSet.al` | `PR-ADMIN` | the administrator and the flows' service account |

## Build and publish

1. Open the folder `nav/app` in VS Code with the **AL Language** extension.
2. `Ctrl+Shift+P` → **AL: Download Symbols** (sign in to the target environment).
3. **F5**: compiles the extension, publishes it to the sandbox `DEV` (`.vscode/launch.json`) and opens Business Central. The web service is published at the same time.
4. Then import the configuration package: see [`nav/config`](../config/README.md).
