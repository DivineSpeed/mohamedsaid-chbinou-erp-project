/// <summary>BR-08 (who sees which requests, enforced in Business Central) and BR-09 (when a reminder is due).</summary>
codeunit 50154 "PR Visibility Reminder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Library: Codeunit "PR Test Library";
        PRManagement: Codeunit "PR Management";
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Visibility_Requester_SeesOnlyOwnRequests()
    var
        OwnDraft: Record "Purchase Request Header";
        OtherDraft: Record "Purchase Request Header";
        OtherSubmitted: Record "Purchase Request Header";
    begin
        // [GIVEN] the user's own draft, another requester's draft and another requester's submitted request
        Library.Initialize();
        CreateRequests(OwnDraft, OtherDraft, OtherSubmitted);

        // [WHEN] the user is a requester [THEN] only their own request is visible (BR-08)
        Library.SetCurrentUserRole(Enum::"PR Role"::Requester, Library.DepartmentCode());
        Assert.IsTrue(IsVisible(OwnDraft."No."), 'Requester: own draft');
        Assert.IsFalse(IsVisible(OtherDraft."No."), 'Requester: other draft');
        Assert.IsFalse(IsVisible(OtherSubmitted."No."), 'Requester: other submitted request');
    end;

    [Test]
    procedure Visibility_Manager_SeesOwnDepartmentWithoutDrafts()
    var
        OwnDraft: Record "Purchase Request Header";
        OtherDraft: Record "Purchase Request Header";
        OtherSubmitted: Record "Purchase Request Header";
    begin
        // [GIVEN] the three requests of the test department
        Library.Initialize();
        CreateRequests(OwnDraft, OtherDraft, OtherSubmitted);

        // [WHEN] the user manages that department [THEN] submitted requests are visible, drafts are not (BR-08)
        Library.SetCurrentUserRole(Enum::"PR Role"::Manager, Library.DepartmentCode());
        Assert.IsTrue(IsVisible(OtherSubmitted."No."), 'Manager: submitted request of the department');
        Assert.IsFalse(IsVisible(OtherDraft."No."), 'Manager: draft of the department');

        // [WHEN] the user manages another department [THEN] nothing of this department is visible
        Library.SetCurrentUserRole(Enum::"PR Role"::Manager, Library.OtherDepartmentCode());
        Assert.IsFalse(IsVisible(OtherSubmitted."No."), 'Manager of another department');
    end;

    [Test]
    procedure Visibility_FinanceBuyerAdmin()
    var
        OwnDraft: Record "Purchase Request Header";
        OtherDraft: Record "Purchase Request Header";
        OtherSubmitted: Record "Purchase Request Header";
    begin
        // [GIVEN] the three requests
        Library.Initialize();
        CreateRequests(OwnDraft, OtherDraft, OtherSubmitted);

        // [THEN] finance director and buyer see all requests except drafts (BR-08)
        Library.SetCurrentUserRole(Enum::"PR Role"::"Finance Director", '');
        Assert.IsTrue(IsVisible(OtherSubmitted."No."), 'Finance director: submitted request');
        Assert.IsFalse(IsVisible(OtherDraft."No."), 'Finance director: draft');

        Library.SetCurrentUserRole(Enum::"PR Role"::Buyer, '');
        Assert.IsTrue(IsVisible(OtherSubmitted."No."), 'Buyer: submitted request');
        Assert.IsFalse(IsVisible(OtherDraft."No."), 'Buyer: draft');

        // [THEN] the admin sees everything, drafts included
        Library.SetCurrentUserRole(Enum::"PR Role"::Admin, Library.DepartmentCode());
        Assert.IsTrue(IsVisible(OtherSubmitted."No."), 'Admin: submitted request');
        Assert.IsTrue(IsVisible(OtherDraft."No."), 'Admin: draft');
    end;

    [Test]
    procedure Reminder_IsDueAfterTheDelay()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] reminder delay 2 days, requests waiting for 3 days at level 1 and level 2
        Library.Initialize();
        PurchaseRequest.Init();
        PurchaseRequest."Submitted At" := CurrentDateTime() - DaysInMs(3);

        // [THEN] a reminder is due (BR-09)
        PurchaseRequest.Status := PurchaseRequest.Status::Submitted;
        Assert.IsTrue(PRManagement.IsReminderDue(PurchaseRequest), 'Submitted 3 days ago');
        PurchaseRequest.Status := PurchaseRequest.Status::"Pending Finance";
        Assert.IsTrue(PRManagement.IsReminderDue(PurchaseRequest), 'Pending finance for 3 days');
    end;

    [Test]
    procedure Reminder_IsNotDueBeforeTheDelayOrWhenDecided()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] reminder delay 2 days
        Library.Initialize();
        PurchaseRequest.Init();

        // [THEN] no reminder for a request waiting 1 day (BR-09)
        PurchaseRequest.Status := PurchaseRequest.Status::Submitted;
        PurchaseRequest."Submitted At" := CurrentDateTime() - DaysInMs(1);
        Assert.IsFalse(PRManagement.IsReminderDue(PurchaseRequest), 'Submitted 1 day ago');

        // [THEN] no reminder for a request that is no longer waiting, however old
        PurchaseRequest.Status := PurchaseRequest.Status::Approved;
        PurchaseRequest."Submitted At" := CurrentDateTime() - DaysInMs(3);
        Assert.IsFalse(PRManagement.IsReminderDue(PurchaseRequest), 'Approved request');
    end;

    local procedure CreateRequests(var OwnDraft: Record "Purchase Request Header"; var OtherDraft: Record "Purchase Request Header"; var OtherSubmitted: Record "Purchase Request Header")
    begin
        Library.CreateMyRequest(OwnDraft);
        Library.CreateRequest(OtherDraft, Library.OtherRequesterEmail());
        Library.CreateRequest(OtherSubmitted, Library.OtherRequesterEmail());
        Library.AddLine(OtherSubmitted, 1, 100);
        PRManagement.Submit(OtherSubmitted);
    end;

    /// <summary>True when the request passes the visibility filter of the signed-in user (the filter used by the API pages and the BC list).</summary>
    local procedure IsVisible(RequestNo: Code[20]): Boolean
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        PRManagement.ApplyVisibilityFilter(PurchaseRequest);
        PurchaseRequest.SetRange("No.", RequestNo);
        exit(not PurchaseRequest.IsEmpty());
    end;

    local procedure DaysInMs(Days: Integer): BigInteger
    begin
        exit(Days * 86400000L);
    end;
}
