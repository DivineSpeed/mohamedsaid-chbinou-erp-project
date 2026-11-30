# Automated tests (AL test app)

A separate AL extension, **Purchase Request Management Tests** (IDs 50150–50199), that tests the business rules of the main extension (`nav/app`). It depends on the main extension and on Microsoft's **Test Runner** and **Library Assert**, so the test code never ships with the real extension.

The end-to-end scenarios through Power Apps and Power Automate (approval emails, notifications, reminders, error log) are covered by the manual scenarios in [`docs/test-scenarios.md`](../../docs/test-scenarios.md).

## Coverage (19 tests)

| Codeunit | Tests | Rules |
|---|---|---|
| 50151 PR Request Rule Tests | Submit refused without lines, with a quantity of 0, without a justification · a submitted request cannot be changed, given lines or deleted · a requester can change only their own draft | BR-01, BR-02 |
| 50152 PR Approval Tests | Submit sends the request to the department manager · 5,000 € is approved by the manager alone · 5,000.01 € also needs the finance director, with both decisions in the history · reject needs a reason · rejected → reopened → resubmitted → approved · a decision by someone other than the current approver is refused | BR-03, BR-04, BR-05, FR-11 |
| 50153 PR Purchasing Tests | A purchase order needs an approved request, a vendor and a buyer · the order gets the vendor, the request number, the department and the lines · posting the receipt closes the request | BR-06, FR-14, BR-07 |
| 50154 PR Visibility Reminder Tests | What a requester, a manager (own and other department), the finance director, the buyer and the admin can see · a reminder is due after the delay, not before and not once decided | BR-08, BR-09 |

`50150 PR Test Library` holds the shared helpers.

## How the tests work

- **No data is left behind.** The tests run with the isolated runner (codeunit 130450 "Test Runner - Isol. Codeunit"), which rolls back every change of a test codeunit when it ends, including committed ones.
- **Their own fictional data:** department values `PRTEST` / `PRTEST2`, users `test.manager@example.com`, `test.requester@example.com` (and `test.finance@example.com` if no finance director exists), requests numbered `PRTEST-0001…` (the `PR` number series is not used).
- **Roles:** a test gives the user who runs it the role it needs (requester, manager, finance director, buyer, admin) in Purchase Request User Setup; the change is rolled back.
- **Dataset used:** item `1000` (Laptop 14-inch) and vendor `20000` from the configured company; the receipt test posts a real receipt through Business Central's standard posting codeunit (rolled back).
- Each `asserterror` that is followed by more steps comes after a `Commit()`: an error rolls the database back to the last commit, and the isolated runner still undoes everything at the end.

## Run the tests

1. Open the folder `nav/test` in VS Code with the AL extension and run **AL: Download Symbols** (the main extension must already be published to the environment).
2. Press **F5** (`.vscode/launch.json`, sandbox `DEV`): the test app is published and Business Central opens the **AL Test Tool** (page 130451).
3. Keep **Test Runner Codeunit** = **130450 Test Runner - Isol. Codeunit**.
4. **Get Test Codeunits by Range** → `50151..50154`, then **Run Tests**.
5. Expected: every line **Success**; Successful Tests 19, Failed Tests 0.

The user who runs the tests needs an authentication email and permission to post purchase documents (an administrator in the sandbox).
