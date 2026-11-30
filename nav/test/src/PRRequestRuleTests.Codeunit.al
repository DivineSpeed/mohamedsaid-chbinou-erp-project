/// <summary>BR-01 (what a request needs before it is submitted) and BR-02 (who may change a request, and when).</summary>
codeunit 50151 "PR Request Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Library: Codeunit "PR Test Library";
        PRManagement: Codeunit "PR Management";
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Submit_WithoutLines_IsRefused()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a draft request without lines
        Library.Initialize();
        Library.CreateMyRequest(PurchaseRequest);

        // [WHEN] it is submitted [THEN] Business Central refuses (BR-01)
        asserterror PRManagement.Submit(PurchaseRequest);
        Assert.ExpectedError('has no lines');
    end;

    [Test]
    procedure Submit_WithZeroQuantity_IsRefused()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a draft request with a line of quantity 0
        Library.Initialize();
        Library.CreateMyRequest(PurchaseRequest);
        Library.AddLine(PurchaseRequest, 0, 100);

        // [WHEN] it is submitted [THEN] Business Central refuses (BR-01)
        asserterror PRManagement.Submit(PurchaseRequest);
        Assert.ExpectedError('must have a quantity greater than 0');
    end;

    [Test]
    procedure Submit_WithoutJustification_IsRefused()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a draft request with a line but no justification
        Library.Initialize();
        Library.CreateMyRequest(PurchaseRequest);
        Library.AddLine(PurchaseRequest, 1, 100);
        PurchaseRequest.Justification := '';
        PurchaseRequest.Modify();

        // [WHEN] it is submitted [THEN] Business Central refuses (BR-01)
        asserterror PRManagement.Submit(PurchaseRequest);
        Assert.ExpectedError('Justification');
    end;

    [Test]
    procedure SubmittedRequest_CannotBeChangedOrDeleted()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a submitted request
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 500);
        Commit(); // an error inside asserterror rolls back to the last commit; the isolated runner still undoes it all at the end

        // [WHEN] its header is changed, a line is added or it is deleted [THEN] Business Central refuses (BR-02)
        PurchaseRequest.Description := 'Changed after submit';
        asserterror PurchaseRequest.Modify(true);
        Assert.ExpectedError('cannot be changed while its status is Submitted');

        asserterror Library.AddLine(PurchaseRequest, 1, 100);
        Assert.ExpectedError('cannot be changed while its status is Submitted');

        asserterror PurchaseRequest.Delete(true);
        Assert.ExpectedError('cannot be changed while its status is Submitted');
    end;

    [Test]
    procedure Requester_CanChangeOnlyOwnDraft()
    var
        OwnRequest: Record "Purchase Request Header";
        OtherRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a draft of another requester, and the signed-in user is a requester
        Library.Initialize();
        Library.CreateRequest(OtherRequest, Library.OtherRequesterEmail());
        Library.SetCurrentUserRole(Enum::"PR Role"::Requester, Library.DepartmentCode());
        Commit(); // keep the data and the role through the asserterror statements below

        // [WHEN] the user changes, submits or deletes the other draft [THEN] Business Central refuses (BR-02)
        OtherRequest.Description := 'Changed by someone else';
        asserterror OtherRequest.Modify(true);
        Assert.ExpectedError('Only the requester');

        asserterror PRManagement.Submit(OtherRequest);
        Assert.ExpectedError('Only the requester');

        asserterror OtherRequest.Delete(true);
        Assert.ExpectedError('Only the requester');

        // [THEN] the user's own draft can be changed, given lines and deleted
        Library.CreateMyRequest(OwnRequest);
        OwnRequest.Description := 'Changed by its requester';
        OwnRequest.Modify(true);
        Library.AddLine(OwnRequest, 2, 100);
        OwnRequest.Delete(true);
        Assert.IsFalse(OwnRequest.Get(OwnRequest."No."), 'The requester should be able to delete their own draft.');
    end;
}
