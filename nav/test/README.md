# Automated tests (AL test app)

A separate AL extension, **Purchase Request Management Tests** (IDs 50150–50199), that tests the business rules of the main extension (`nav/app`). It depends on the main extension and on Microsoft's **Test Runner** and **Library Assert**, so the test code never ships with the real extension.

The end-to-end scenarios through Power Apps and Power Automate (approval emails, notifications, reminders, error log) are covered by the manual scenarios in [`docs/test-scenarios.md`](../../docs/test-scenarios.md).

## Files

| File | Codeunit | What it contains |
|---|---|---|
| `app.json` | — | the test app's identity and its dependencies (main extension, Test Runner, Library Assert) |
| `.vscode/launch.json` | — | publishes the test app to the `DEV` sandbox and opens the AL Test Tool |
| `src/PRTestLibrary.Codeunit.al` | 50150 | shared helpers used by every test (no tests itself) |
| `src/PRRequestRuleTests.Codeunit.al` | 50151 | 5 tests: what a request needs before it is submitted, who may change it |
| `src/PRApprovalTests.Codeunit.al` | 50152 | 6 tests: the approval levels, rejection and revision, who may decide |
| `src/PRPurchasingTests.Codeunit.al` | 50153 | 3 tests: purchase order creation and closing on receipt |
| `src/PRVisibilityReminderTests.Codeunit.al` | 50154 | 5 tests: who sees which requests, when a reminder is due |

## The tests

Each test follows the same pattern, written as comments in the code: **GIVEN** a starting situation, **WHEN** an action is done, **THEN** the expected result is checked.

### 50150 PR Test Library (helpers)
- **Initialize:** creates the test departments, a test manager and (if none exists) a test finance director, sets the threshold to 5,000 € and the reminder delay to 2 days, and makes the user who runs the tests an administrator.
- **SetCurrentUserRole:** gives the user who runs the tests another role (requester, manager, finance director, buyer) for one test.
- **CreateRequest, CreateMyRequest, AddLine:** create a draft request and its lines.
- **CreateSubmittedRequest, CreateApprovedRequest:** create a request that is already submitted, or already approved.

### 50151 PR Request Rule Tests (BR-01, BR-02)
| Test | Checks that… |
|---|---|
| `Submit_WithoutLines_IsRefused` | a request without lines cannot be submitted |
| `Submit_WithZeroQuantity_IsRefused` | a request with a quantity of 0 cannot be submitted |
| `Submit_WithoutJustification_IsRefused` | a request without a justification cannot be submitted |
| `SubmittedRequest_CannotBeChangedOrDeleted` | once submitted, a request cannot be changed, given new lines or deleted |
| `Requester_CanChangeOnlyOwnDraft` | a requester cannot change, submit or delete another person's draft, but can change, complete and delete their own |

### 50152 PR Approval Tests (BR-03, BR-04, BR-05, FR-11)
| Test | Checks that… |
|---|---|
| `Submit_SendsRequestToDepartmentManager` | a submitted request waits for the manager of its department |
| `Approve_AtThreshold_IsApprovedByManagerAlone` | a request of exactly 5,000 € is approved by the manager alone (the threshold is "strictly above") |
| `Approve_AboveThreshold_NeedsFinanceDirector` | a request of 5,000.01 € goes to the finance director after the manager, and both decisions are in the history with their level and decider |
| `Reject_WithoutReason_IsRefused` | a rejection without a reason is refused and the request stays waiting |
| `Rejected_IsRevisedResubmittedAndApproved` | a rejected request can be reopened, changed, submitted again and approved; the history keeps the rejection and its reason; an approved request cannot be reopened |
| `Decision_ByAnotherUser_IsRefused` | nobody can decide in the name of an approver who is not the current one, and a requester cannot approve a request |

### 50153 PR Purchasing Tests (BR-06, FR-14, BR-07)
| Test | Checks that… |
|---|---|
| `CreatePO_NeedsApprovedRequestVendorAndBuyer` | a purchase order is refused for a request that is not approved, that has no vendor, or when the user is not a buyer |
| `CreatePO_ByBuyer_CreatesLinkedPurchaseOrder` | the buyer's purchase order has the vendor, the request number, the department and the same lines (quantities and costs), and the request becomes Ordered |
| `PostedReceipt_ClosesRequest` | posting the receipt of the purchase order closes the request |

### 50154 PR Visibility Reminder Tests (BR-08, BR-09)
| Test | Checks that… |
|---|---|
| `Visibility_Requester_SeesOnlyOwnRequests` | a requester sees only their own requests |
| `Visibility_Manager_SeesOwnDepartmentWithoutDrafts` | a manager sees the submitted requests of their department, not its drafts, and nothing of another department |
| `Visibility_FinanceBuyerAdmin` | the finance director and the buyer see all requests except drafts; the administrator sees everything |
| `Reminder_IsDueAfterTheDelay` | a request waiting for 3 days (level 1 or level 2) is due for a reminder |
| `Reminder_IsNotDueBeforeTheDelayOrWhenDecided` | no reminder for a request waiting 1 day, or for a request that is already decided |

## How the tests work

- **No data is left behind.** The tests run with the isolated runner (codeunit 130450 "Test Runner - Isol. Codeunit"), which rolls back every change of a test codeunit when it ends, including committed ones.
- **Their own fictional data:** department values `PRTEST` / `PRTEST2`, users `test.manager@example.com`, `test.requester@example.com` (and `test.finance@example.com` if no finance director exists), requests numbered `PRTEST-0001…` (the `PR` number series is not used).
- **Roles:** a test gives the user who runs it the role it needs in Purchase Request User Setup; the change is rolled back.
- **Dataset used:** item `1000` (Laptop 14-inch) and vendor `20000` from the configured company; the receipt test posts a real receipt through Business Central's standard posting codeunit (rolled back).
- Each `asserterror` that is followed by more steps comes after a `Commit()`: an error rolls the database back to the last commit, and the isolated runner still undoes everything at the end.

## Run the tests

1. Open the folder `nav/test` in VS Code with the AL extension and run **AL: Download Symbols** (the main extension must already be published to the environment).
2. Press **F5** (`.vscode/launch.json`, sandbox `DEV`): the test app is published and Business Central opens the **AL Test Tool** (page 130451).
3. Keep **Test Runner Codeunit** = **130450 Test Runner - Isol. Codeunit**.
4. **Get Test Codeunits by Range** → `50151..50154`, then **Run Tests**.
5. Expected: every line **Success**; Successful Tests 19, Failed Tests 0.

The user who runs the tests needs an authentication email and permission to post purchase documents (an administrator in the sandbox).
