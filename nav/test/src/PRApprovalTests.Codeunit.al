/// <summary>BR-03 (manager decides level 1), BR-04 (finance director above the threshold), BR-05 (reject, revise) and FR-11 (history).</summary>
codeunit 50152 "PR Approval Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Library: Codeunit "PR Test Library";
        PRManagement: Codeunit "PR Management";
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Submit_SendsRequestToDepartmentManager()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a complete draft request of the test department
        Library.Initialize();
        Library.CreateMyRequest(PurchaseRequest);
        Library.AddLine(PurchaseRequest, 2, 300);

        // [WHEN] it is submitted
        PRManagement.Submit(PurchaseRequest);

        // [THEN] it waits for the manager of its department (BR-03)
        Assert.AreEqual(Format(PurchaseRequest.Status::Submitted), Format(PurchaseRequest.Status), 'Status after submit');
        Assert.AreEqual(Library.ManagerEmail(), PurchaseRequest."Current Approver Email", 'Current approver after submit');
        Assert.AreNotEqual(0DT, PurchaseRequest."Submitted At", 'Submitted At should be set');
    end;

    [Test]
    procedure Approve_AtThreshold_IsApprovedByManagerAlone()
    var
        PurchaseRequest: Record "Purchase Request Header";
        PRApprovalEntry: Record "PR Approval Entry";
    begin
        // [GIVEN] a submitted request of exactly 5,000 (the threshold)
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 5000);

        // [WHEN] the manager approves
        PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'OK');

        // [THEN] it is approved: level 2 is needed only strictly above the threshold (BR-04)
        Assert.AreEqual(Format(PurchaseRequest.Status::Approved), Format(PurchaseRequest.Status), 'Status after level 1 at 5,000');
        Assert.AreEqual('', PurchaseRequest."Current Approver Email", 'No approver left');
        PRApprovalEntry.SetRange("Request No.", PurchaseRequest."No.");
        Assert.RecordCount(PRApprovalEntry, 1);
    end;

    [Test]
    procedure Approve_AboveThreshold_NeedsFinanceDirector()
    var
        PurchaseRequest: Record "Purchase Request Header";
        PRApprovalEntry: Record "PR Approval Entry";
    begin
        // [GIVEN] a submitted request of 5,000.01 (just above the threshold)
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 5000.01);

        // [WHEN] the manager approves [THEN] it goes to the finance director (BR-04)
        PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'OK for my department');
        Assert.AreEqual(Format(PurchaseRequest.Status::"Pending Finance"), Format(PurchaseRequest.Status), 'Status after level 1');
        Assert.AreEqual(Library.FinanceDirectorEmail(), PurchaseRequest."Current Approver Email", 'Approver for level 2');

        // [WHEN] the finance director approves [THEN] it is approved
        PRManagement.Approve(PurchaseRequest, Library.FinanceDirectorEmail(), 'Budget OK');
        Assert.AreEqual(Format(PurchaseRequest.Status::Approved), Format(PurchaseRequest.Status), 'Status after level 2');

        // [THEN] both decisions are in the history, with level and decider (FR-11)
        PRApprovalEntry.SetRange("Request No.", PurchaseRequest."No.");
        Assert.RecordCount(PRApprovalEntry, 2);
        PRApprovalEntry.FindFirst();
        Assert.AreEqual(1, PRApprovalEntry.Level, 'First entry level');
        Assert.AreEqual(Library.ManagerEmail(), PRApprovalEntry."Approver Email", 'First entry decider');
        PRApprovalEntry.FindLast();
        Assert.AreEqual(2, PRApprovalEntry.Level, 'Second entry level');
        Assert.AreEqual(Library.FinanceDirectorEmail(), PRApprovalEntry."Approver Email", 'Second entry decider');
    end;

    [Test]
    procedure Reject_WithoutReason_IsRefused()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a submitted request
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 800);
        Commit(); // an error inside asserterror rolls back to the last commit; the isolated runner still undoes it all at the end

        // [WHEN] the manager rejects it without a reason [THEN] Business Central refuses (BR-05)
        asserterror PRManagement.Reject(PurchaseRequest, Library.ManagerEmail(), '  ');
        Assert.ExpectedError('Enter a reason');

        PurchaseRequest.Get(PurchaseRequest."No.");
        Assert.AreEqual(Format(PurchaseRequest.Status::Submitted), Format(PurchaseRequest.Status), 'Status unchanged');
    end;

    [Test]
    procedure Rejected_IsRevisedResubmittedAndApproved()
    var
        PurchaseRequest: Record "Purchase Request Header";
        PRApprovalEntry: Record "PR Approval Entry";
    begin
        // [GIVEN] a submitted request rejected by the manager with a reason
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 1500);
        PRManagement.Reject(PurchaseRequest, Library.ManagerEmail(), 'Please split the order');
        Assert.AreEqual(Format(PurchaseRequest.Status::Rejected), Format(PurchaseRequest.Status), 'Status after reject');

        // [WHEN] the requester reopens it [THEN] it is a draft again and can be changed (BR-05)
        PRManagement.Reopen(PurchaseRequest);
        Assert.AreEqual(Format(PurchaseRequest.Status::Draft), Format(PurchaseRequest.Status), 'Status after reopen');
        Library.AddLine(PurchaseRequest, 1, 200);

        // [WHEN] it is submitted again and approved [THEN] it is approved
        PRManagement.Submit(PurchaseRequest);
        PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'Fine now');
        Assert.AreEqual(Format(PurchaseRequest.Status::Approved), Format(PurchaseRequest.Status), 'Status after resubmit and approve');

        // [THEN] the history keeps the rejection with its reason, then the approval (FR-11)
        PRApprovalEntry.SetRange("Request No.", PurchaseRequest."No.");
        Assert.RecordCount(PRApprovalEntry, 2);
        PRApprovalEntry.FindFirst();
        Assert.AreEqual(Format(PRApprovalEntry.Decision::Rejected), Format(PRApprovalEntry.Decision), 'First decision');
        Assert.AreEqual('Please split the order', PRApprovalEntry.Comment, 'Rejection reason');

        // [THEN] an approved request cannot be reopened
        asserterror PRManagement.Reopen(PurchaseRequest);
        Assert.ExpectedError('Rejected');
    end;

    [Test]
    procedure Decision_ByAnotherUser_IsRefused()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a request waiting for the test manager
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 600);
        Commit(); // an error inside asserterror rolls back to the last commit; the isolated runner still undoes it all at the end

        // [WHEN] someone names an approver who is not the current one [THEN] refused
        asserterror PRManagement.Approve(PurchaseRequest, Library.OtherRequesterEmail(), 'Not my request to decide');
        Assert.ExpectedError('is not the current approver');

        // [WHEN] a requester decides in their own name, or on behalf of the manager [THEN] refused
        Library.SetCurrentUserRole(Enum::"PR Role"::Requester, Library.DepartmentCode());
        Commit(); // keep the requester role through both asserterror statements
        asserterror PRManagement.Approve(PurchaseRequest, '', 'Approving myself');
        Assert.ExpectedError('is not the current approver');
        asserterror PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'Pretending to be the manager');
        Assert.ExpectedError('not allowed to decide on behalf of');
    end;
}
