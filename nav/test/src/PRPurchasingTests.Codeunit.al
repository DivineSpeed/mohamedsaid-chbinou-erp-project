/// <summary>BR-06 (purchase order only from an approved request, with a vendor, by a buyer), FR-14 and BR-07 (receipt closes the request).</summary>
codeunit 50153 "PR Purchasing Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Library: Codeunit "PR Test Library";
        PRManagement: Codeunit "PR Management";
        Assert: Codeunit "Library Assert";

    [Test]
    procedure CreatePO_NeedsApprovedRequestVendorAndBuyer()
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        // [GIVEN] a request that is only submitted [WHEN] a PO is created [THEN] refused (BR-06)
        Library.Initialize();
        Library.CreateSubmittedRequest(PurchaseRequest, 1000);
        Commit(); // an error inside asserterror rolls back to the last commit; the isolated runner still undoes it all at the end
        asserterror PRManagement.CreatePurchaseOrder(PurchaseRequest);
        Assert.ExpectedError('Approved');

        // [GIVEN] the request is approved but has no vendor [THEN] refused
        PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'OK');
        Commit();
        asserterror PRManagement.CreatePurchaseOrder(PurchaseRequest);
        Assert.ExpectedError('Vendor No.');

        // [GIVEN] a vendor is chosen, but the user is a requester [THEN] refused
        PurchaseRequest.Validate("Vendor No.", Library.VendorNo());
        PurchaseRequest.Modify(true);
        Library.SetCurrentUserRole(Enum::"PR Role"::Requester, Library.DepartmentCode());
        Commit();
        asserterror PRManagement.CreatePurchaseOrder(PurchaseRequest);
        Assert.ExpectedError('Only a buyer');
    end;

    [Test]
    procedure CreatePO_ByBuyer_CreatesLinkedPurchaseOrder()
    var
        PurchaseRequest: Record "Purchase Request Header";
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        PurchaseOrderNo: Code[20];
    begin
        // [GIVEN] an approved request with two lines and a vendor
        Library.Initialize();
        Library.CreateMyRequest(PurchaseRequest);
        Library.AddLine(PurchaseRequest, 2, 300);
        Library.AddLine(PurchaseRequest, 1, 150);
        PRManagement.Submit(PurchaseRequest);
        PRManagement.Approve(PurchaseRequest, Library.ManagerEmail(), 'OK');
        PurchaseRequest.Validate("Vendor No.", Library.VendorNo());
        PurchaseRequest.Modify(true);

        // [WHEN] the buyer creates the purchase order
        Library.SetCurrentUserRole(Enum::"PR Role"::Buyer, '');
        PurchaseOrderNo := PRManagement.CreatePurchaseOrder(PurchaseRequest);

        // [THEN] the request is Ordered and keeps the order number (FR-14)
        Assert.AreEqual(Format(PurchaseRequest.Status::Ordered), Format(PurchaseRequest.Status), 'Status after PO');
        Assert.AreEqual(PurchaseOrderNo, PurchaseRequest."Purchase Order No.", 'PO number on the request');

        // [THEN] the order has the vendor, the request number, the department and the same lines
        PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, PurchaseOrderNo);
        Assert.AreEqual(Library.VendorNo(), PurchaseHeader."Buy-from Vendor No.", 'Vendor on the PO');
        Assert.AreEqual(PurchaseRequest."No.", PurchaseHeader."Purch. Request No.", 'Request number on the PO');
        Assert.AreEqual(Library.DepartmentCode(), PurchaseHeader."Shortcut Dimension 1 Code", 'Department on the PO');

        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseOrderNo);
        Assert.RecordCount(PurchaseLine, 2);
        PurchaseLine.FindFirst();
        Assert.AreEqual(2.0, PurchaseLine.Quantity, 'Quantity of the first PO line');
        Assert.AreEqual(300.0, PurchaseLine."Direct Unit Cost", 'Unit cost of the first PO line');
    end;

    [Test]
    procedure PostedReceipt_ClosesRequest()
    var
        PurchaseRequest: Record "Purchase Request Header";
        PurchaseHeader: Record "Purchase Header";
        PurchPost: Codeunit "Purch.-Post";
        PurchaseOrderNo: Code[20];
    begin
        // [GIVEN] an ordered request
        Library.Initialize();
        Library.CreateApprovedRequest(PurchaseRequest);
        PurchaseRequest.Validate("Vendor No.", Library.VendorNo());
        PurchaseRequest.Modify(true);
        PurchaseOrderNo := PRManagement.CreatePurchaseOrder(PurchaseRequest);

        // [WHEN] the receipt of its purchase order is posted
        PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, PurchaseOrderNo);
        PurchaseHeader.Receive := true;
        PurchaseHeader.Invoice := false;
        PurchPost.SetSuppressCommit(true);
        PurchPost.Run(PurchaseHeader);

        // [THEN] the request is closed automatically (BR-07)
        PurchaseRequest.Get(PurchaseRequest."No.");
        Assert.AreEqual(Format(PurchaseRequest.Status::Closed), Format(PurchaseRequest.Status), 'Status after receipt');
    end;
}
