# Power Apps: Purchase Requests (canvas app, tablet)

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

## Import
- **Whole app:** make.powerapps.com → Apps → Import canvas app → `PurchaseRequests.msapp`, then add the connections above.
- **One screen:** open the `.pa.yaml` file, copy its content, then in Studio's Tree view right-click → Paste. Delete the existing screen with the same name first.

## Conventions
- Controls are prefixed by type and screen: `scr` screen, `lbl` label, `btn` button, `gal` gallery, `con` container, `rec` rectangle, `ico` icon, `txt` text input, `dd` dropdown (e.g. `lblHomeTitle`, `galReqList`).
- Variables: `gbl…` global (`Set`), `loc…` screen context (`UpdateContext` / `Navigate`), `col…` collections.
- Business rules are not duplicated in the app: Business Central checks every change (status, ownership, visibility by role).
