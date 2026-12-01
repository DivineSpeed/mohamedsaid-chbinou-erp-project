# Business Central configuration package

`PR-CONFIG` holds the setup data the solution needs in Business Central (company CRONUS FR), exported from the sandbox `DEV`.

| File | What it is |
|---|---|
| `PR-CONFIG.rapidstart` | the package, to import into Business Central |
| `PR-CONFIG.xlsx` | the same data as an Excel workbook, to read it without Business Central |

## Contents

| Table | Records |
|---|---|
| 27 Item | the four demo items `1000`–`1003` (laptop, monitor, docking station, office chair) |
| 233 Item Journal Batch | the batch `ARTICLE` / `PR-INIT` used to post their opening stock |
| 308 No. Series, 309 No. Series Line | the number series `PR` (PR-00001…PR-99999) |
| 349 Dimension Value | the values of the department dimension `DÉPARTEMENT` (including `VENTES` and `FABR`) |
| 50100 Purchase Request Setup | number series `PR`, finance threshold 5,000, reminder after 2 days |
| 50101 Purchase Request User Setup | the demo users with their role and department |

Each table is filtered to these records only. The other sheets of the workbook (questionnaires, templates, package filters…) are the standard configuration tables that Business Central adds to every export.

## Import

1. Business Central → **Configuration Packages** → **Import Package** → `PR-CONFIG.rapidstart`.
2. Open the package and select **Apply Package**.
3. Post the opening stock of the four items with the item journal batch `PR-INIT`.

The number series line keeps its *Last No. Used* from the sandbox; for a fresh start, clear it before applying the package. The users must exist in the tenant and in Business Central before their rows are useful.
