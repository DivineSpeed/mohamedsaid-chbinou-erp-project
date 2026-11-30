/// <summary>
/// Shared helpers for the purchase request tests: a fictional test department and users,
/// request builders and a way to give the signed-in user (who runs the tests) any role.
/// Everything is rolled back by the isolated test runner (codeunit 130450), so nothing stays in the company.
/// </summary>
codeunit 50150 "PR Test Library"
{
    var
        PRManagement: Codeunit "PR Management";
        DepartmentTok: Label 'PRTEST', Locked = true;
        OtherDepartmentTok: Label 'PRTEST2', Locked = true;
        ManagerEmailTok: Label 'test.manager@example.com', Locked = true;
        FinanceEmailTok: Label 'test.finance@example.com', Locked = true;
        OtherRequesterEmailTok: Label 'test.requester@example.com', Locked = true;
        RequestNoPrefixTok: Label 'PRTEST-', Locked = true;
        FirstRequestNoTok: Label 'PRTEST-0001', Locked = true;
        ItemNoTok: Label '1000', Locked = true; // demo item "Laptop 14-inch" (test dataset)
        VendorNoTok: Label '20000', Locked = true; // CRONUS vendor of the demo laptops

    /// <summary>Test department, a manager for it, a finance director, standard setup values; the signed-in user becomes Admin.</summary>
    procedure Initialize()
    var
        PRSetup: Record "PR Setup";
    begin
        CreateDepartment(DepartmentTok);
        CreateDepartment(OtherDepartmentTok);
        SetUser(ManagerEmailTok, Enum::"PR Role"::Manager, DepartmentTok);
        if FinanceDirectorEmail() = '' then
            SetUser(FinanceEmailTok, Enum::"PR Role"::"Finance Director", '');

        PRSetup.GetSetup();
        PRSetup."Finance Threshold" := 5000;
        PRSetup."Reminder After (days)" := 2;
        PRSetup.Modify();

        SetCurrentUserRole(Enum::"PR Role"::Admin, DepartmentTok);
    end;

    /// <summary>Gives the signed-in user (who runs the tests) a role and department in PR User Setup.</summary>
    procedure SetCurrentUserRole(NewRole: Enum "PR Role"; DepartmentCode: Code[20])
    begin
        SetUser(CurrentUserEmail(), NewRole, DepartmentCode);
    end;

    procedure CurrentUserEmail(): Text[80]
    begin
        exit(PRManagement.GetCurrentUserEmail());
    end;

    /// <summary>Creates a Draft request of the given requester in the test department.</summary>
    procedure CreateRequest(var PurchaseRequest: Record "Purchase Request Header"; RequesterEmail: Text[80])
    begin
        PurchaseRequest.Init();
        PurchaseRequest."No." := NextRequestNo();
        PurchaseRequest.Description := 'Automated test request';
        PurchaseRequest.Justification := 'Created by an automated test';
        PurchaseRequest."Requester Email" := RequesterEmail;
        PurchaseRequest."Requester Name" := 'Test requester';
        PurchaseRequest."Department Code" := DepartmentTok;
        PurchaseRequest.Insert(true);
    end;

    /// <summary>Creates a Draft request of the signed-in user.</summary>
    procedure CreateMyRequest(var PurchaseRequest: Record "Purchase Request Header")
    begin
        CreateRequest(PurchaseRequest, CurrentUserEmail());
    end;

    /// <summary>Adds a line for the demo item with the given quantity and estimated unit cost.</summary>
    procedure AddLine(PurchaseRequest: Record "Purchase Request Header"; Quantity: Decimal; UnitCost: Decimal)
    var
        LastLine: Record "Purchase Request Line";
        PurchaseRequestLine: Record "Purchase Request Line";
        LineNo: Integer;
    begin
        LastLine.SetRange("Document No.", PurchaseRequest."No.");
        if LastLine.FindLast() then
            LineNo := LastLine."Line No.";

        PurchaseRequestLine.Init();
        PurchaseRequestLine."Document No." := PurchaseRequest."No.";
        PurchaseRequestLine."Line No." := LineNo + 10000;
        PurchaseRequestLine.Validate("Item No.", ItemNoTok);
        PurchaseRequestLine.Validate(Quantity, Quantity);
        PurchaseRequestLine.Validate("Est. Unit Cost", UnitCost);
        PurchaseRequestLine.Insert(true);
    end;

    /// <summary>Creates a request of the signed-in user with one line of the given amount and submits it.</summary>
    procedure CreateSubmittedRequest(var PurchaseRequest: Record "Purchase Request Header"; Amount: Decimal)
    begin
        CreateMyRequest(PurchaseRequest);
        AddLine(PurchaseRequest, 1, Amount);
        PRManagement.Submit(PurchaseRequest);
    end;

    /// <summary>Creates a submitted request below the threshold and approves it as its manager.</summary>
    procedure CreateApprovedRequest(var PurchaseRequest: Record "Purchase Request Header")
    begin
        CreateSubmittedRequest(PurchaseRequest, 1000);
        PRManagement.Approve(PurchaseRequest, PurchaseRequest."Current Approver Email", 'Approved by an automated test');
    end;

    /// <summary>The finance director that PR Management will choose (first one in PR User Setup).</summary>
    procedure FinanceDirectorEmail(): Text[80]
    var
        PRUserSetup: Record "PR User Setup";
    begin
        PRUserSetup.SetRange(Role, PRUserSetup.Role::"Finance Director");
        if PRUserSetup.FindFirst() then
            exit(PRUserSetup.Email);
        exit('');
    end;

    procedure DepartmentCode(): Code[20]
    begin
        exit(DepartmentTok);
    end;

    procedure OtherDepartmentCode(): Code[20]
    begin
        exit(OtherDepartmentTok);
    end;

    procedure ManagerEmail(): Text[80]
    begin
        exit(ManagerEmailTok);
    end;

    procedure OtherRequesterEmail(): Text[80]
    begin
        exit(OtherRequesterEmailTok);
    end;

    procedure VendorNo(): Code[20]
    begin
        exit(VendorNoTok);
    end;

    local procedure SetUser(Email: Text[80]; NewRole: Enum "PR Role"; DepartmentCode: Code[20])
    var
        PRUserSetup: Record "PR User Setup";
    begin
        if PRUserSetup.Get(Email) then begin
            PRUserSetup.Role := NewRole;
            PRUserSetup."Department Code" := DepartmentCode;
            PRUserSetup.Modify();
            exit;
        end;
        PRUserSetup.Init();
        PRUserSetup.Email := Email;
        PRUserSetup."Full Name" := 'Test user';
        PRUserSetup.Role := NewRole;
        PRUserSetup."Department Code" := DepartmentCode;
        PRUserSetup.Insert();
    end;

    /// <summary>A department value of global dimension 1, so purchase orders can carry it.</summary>
    local procedure CreateDepartment(Code: Code[20])
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        DimensionValue: Record "Dimension Value";
    begin
        GeneralLedgerSetup.Get();
        GeneralLedgerSetup.TestField("Global Dimension 1 Code");
        if DimensionValue.Get(GeneralLedgerSetup."Global Dimension 1 Code", Code) then
            exit;
        DimensionValue.Init();
        DimensionValue."Dimension Code" := GeneralLedgerSetup."Global Dimension 1 Code";
        DimensionValue.Code := Code;
        DimensionValue.Name := 'Automated tests';
        DimensionValue."Global Dimension No." := 1;
        DimensionValue.Insert(true);
    end;

    local procedure NextRequestNo(): Code[20]
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        PurchaseRequest.SetFilter("No.", RequestNoPrefixTok + '*');
        if PurchaseRequest.FindLast() then
            exit(IncStr(PurchaseRequest."No."));
        exit(FirstRequestNoTok);
    end;
}
