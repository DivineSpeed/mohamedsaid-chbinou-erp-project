# Power Apps: Purchase Requests (canvas app)

| File | What it is |
|---|---|
| `PurchaseRequests.msapp` | The app exported from Power Apps Studio (File → Save as → This computer) |
| `src/App.OnStart.fx` | The app's `OnStart` formula: signed-in user's role and department from Business Central, colour palette |
| `src/scr*.pa.yaml` | One file per screen, in Power Apps code view format (Power Fx YAML) |

## Data sources
Dynamics 365 Business Central connector, environment `DEV`, company `CRONUS FR`:
- API category `erpigl5/purchaseRequest/v1.0`: `purchaseRequests`, `purchaseRequestLines`, `prUserSetups`, `prApprovalEntries`
- API category `v2.0`: `items`, `vendors`

The app runs in the service account's Power Platform developer environment and is shared with the demo users.

**Flows used by the app** (see `../powerautomate/`): `PR - Approval` (Submit button) and `PR - Run request action` (Revise and Create purchase order buttons). Business Central actions can only be called from a flow, not from Power Apps directly.

## Import
- **Whole app:** make.powerapps.com → Apps → Import canvas app → `PurchaseRequests.msapp`, then add the connections above.
- **One screen:** open the `.pa.yaml` file, copy its content, then in Studio's Tree view right-click → Paste. Delete the existing screen with the same name first.
- **After pasting a screen with a combo box** (`cmbLineItem`, `cmbPurchVendor`): select it → Fields → Edit → Layout **Double**, Primary text **No.**, Secondary text **Display Name**. This display setting is not part of the screen code, and without it the list shows empty rows.
