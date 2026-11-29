/// <summary>
/// All business rules of the purchase request process (BR-01 to BR-10).
/// Pages, API actions and flows call these procedures; nothing else changes a request's status.
/// </summary>
codeunit 50100 "PR Management"
{
    var
        NoLinesErr: Label 'Purchase request %1 has no lines. Add at least one item before submitting.', Comment = '%1 = request number';
        QuantityErr: Label 'Line %1 (item %2) must have a quantity greater than 0.', Comment = '%1 = line number, %2 = item number';
        NoApproverErr: Label 'No %1 is set up in Purchase Request User Setup for department %2.', Comment = '%1 = role, %2 = department code';
        NoFinanceDirectorErr: Label 'No Finance Director is set up in Purchase Request User Setup.';
        NotWaitingErr: Label 'Purchase request %1 is not waiting for a decision (status: %2).', Comment = '%1 = request number, %2 = status';
        NotCurrentApproverErr: Label '%1 is not the current approver of purchase request %2. The current approver is %3.', Comment = '%1 = email, %2 = request number, %3 = approver email';
        NotAllowedErr: Label 'You are not allowed to decide on behalf of %1.', Comment = '%1 = approver email';
        ReasonRequiredErr: Label 'Enter a reason to reject the purchase request.';
        NotRequesterErr: Label 'Only the requester (%1) can change purchase request %2.', Comment = '%1 = requester email, %2 = request number';
        NotBuyerErr: Label 'Only a buyer can do this on purchase request %1.', Comment = '%1 = request number';
        StatusLockedErr: Label 'Purchase request %1 cannot be changed while its status is %2.', Comment = '%1 = request number, %2 = status';
        NoAccessTok: Label '<no access>', Locked = true;

    /// <summary>Submits a Draft request for approval by the manager of its department (BR-01, BR-03).</summary>
    procedure Submit(var PurchaseRequest: Record "Purchase Request Header")
    var
        PurchaseRequestLine: Record "Purchase Request Line";
    begin
        PurchaseRequest.TestField(Status, PurchaseRequest.Status::Draft);
        CheckRequesterOrAdmin(PurchaseRequest);
        PurchaseRequest.TestField(Description);
        PurchaseRequest.TestField(Justification);
        PurchaseRequest.TestField("Department Code");

        PurchaseRequestLine.SetRange("Document No.", PurchaseRequest."No.");
        if not PurchaseRequestLine.FindSet() then
            Error(NoLinesErr, PurchaseRequest."No.");
        repeat
            PurchaseRequestLine.TestField("Item No.");
            if PurchaseRequestLine.Quantity <= 0 then
                Error(QuantityErr, PurchaseRequestLine."Line No.", PurchaseRequestLine."Item No.");
        until PurchaseRequestLine.Next() = 0;

        PurchaseRequest."Current Approver Email" := FindManager(PurchaseRequest."Department Code");
        PurchaseRequest.Status := PurchaseRequest.Status::Submitted;
        PurchaseRequest."Submitted At" := CurrentDateTime();
        PurchaseRequest.Modify();
    end;

    /// <summary>
    /// Records an approval by the current approver. After level 1, a total above the finance threshold
    /// sends the request to the finance director (BR-04); otherwise the request is Approved.
    /// ApproverEmail is the decider's email (passed by the flow); blank = the signed-in user.
    /// </summary>
    procedure Approve(var PurchaseRequest: Record "Purchase Request Header"; ApproverEmail: Text; DecisionComment: Text)
    var
        PRSetup: Record "PR Setup";
        DeciderEmail: Text[80];
        Level: Integer;
    begin
        Level := CheckDecisionAllowed(PurchaseRequest, ApproverEmail, DeciderEmail);
        InsertApprovalEntry(PurchaseRequest, Level, DeciderEmail, Enum::"PR Decision"::Approved, DecisionComment);

        if Level = 1 then begin
            PurchaseRequest.CalcFields("Total Amount");
            PRSetup.GetSetup();
            if PurchaseRequest."Total Amount" > PRSetup."Finance Threshold" then begin
                PurchaseRequest.Status := PurchaseRequest.Status::"Pending Finance";
                PurchaseRequest."Current Approver Email" := FindFinanceDirector();
                PurchaseRequest."Submitted At" := CurrentDateTime(); // waiting time restarts for level 2 (BR-09)
                PurchaseRequest.Modify();
                exit;
            end;
        end;

        PurchaseRequest.Status := PurchaseRequest.Status::Approved;
        PurchaseRequest."Current Approver Email" := '';
        PurchaseRequest.Modify();
    end;

    /// <summary>Records a rejection by the current approver; a reason is required (BR-05).</summary>
    procedure Reject(var PurchaseRequest: Record "Purchase Request Header"; ApproverEmail: Text; DecisionComment: Text)
    var
        DeciderEmail: Text[80];
        Level: Integer;
    begin
        if DelChr(DecisionComment, '<>', ' ') = '' then
            Error(ReasonRequiredErr);
        Level := CheckDecisionAllowed(PurchaseRequest, ApproverEmail, DeciderEmail);
        InsertApprovalEntry(PurchaseRequest, Level, DeciderEmail, Enum::"PR Decision"::Rejected, DecisionComment);

        PurchaseRequest.Status := PurchaseRequest.Status::Rejected;
        PurchaseRequest."Current Approver Email" := '';
        PurchaseRequest.Modify();
    end;

    /// <summary>Puts a Rejected request back to Draft so the requester can revise it (BR-05).</summary>
    procedure Reopen(var PurchaseRequest: Record "Purchase Request Header")
    begin
        PurchaseRequest.TestField(Status, PurchaseRequest.Status::Rejected);
        CheckRequesterOrAdmin(PurchaseRequest);
        PurchaseRequest.Status := PurchaseRequest.Status::Draft;
        PurchaseRequest."Submitted At" := 0DT;
        PurchaseRequest.Modify();
    end;

    /// <summary>Creates a Business Central purchase order from an Approved request (BR-06) and returns its number.</summary>
    procedure CreatePurchaseOrder(var PurchaseRequest: Record "Purchase Request Header"): Code[20]
    var
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        PurchaseRequestLine: Record "Purchase Request Line";
        LineNo: Integer;
    begin
        PurchaseRequest.TestField(Status, PurchaseRequest.Status::Approved);
        PurchaseRequest.TestField("Vendor No.");
        CheckBuyerOrAdmin(PurchaseRequest);

        PurchaseHeader.Init();
        PurchaseHeader."Document Type" := PurchaseHeader."Document Type"::Order;
        PurchaseHeader.Insert(true);
        PurchaseHeader.Validate("Buy-from Vendor No.", PurchaseRequest."Vendor No.");
        if PurchaseRequest."Department Code" <> '' then
            PurchaseHeader.Validate("Shortcut Dimension 1 Code", PurchaseRequest."Department Code");
        PurchaseHeader."Purch. Request No." := PurchaseRequest."No.";
        PurchaseHeader.Modify(true);

        PurchaseRequestLine.SetRange("Document No.", PurchaseRequest."No.");
        if PurchaseRequestLine.FindSet() then
            repeat
                LineNo += 10000;
                PurchaseLine.Init();
                PurchaseLine."Document Type" := PurchaseHeader."Document Type";
                PurchaseLine."Document No." := PurchaseHeader."No.";
                PurchaseLine."Line No." := LineNo;
                PurchaseLine.Validate(Type, PurchaseLine.Type::Item);
                PurchaseLine.Validate("No.", PurchaseRequestLine."Item No.");
                if PurchaseRequestLine."Unit of Measure Code" <> '' then
                    PurchaseLine.Validate("Unit of Measure Code", PurchaseRequestLine."Unit of Measure Code");
                PurchaseLine.Validate(Quantity, PurchaseRequestLine.Quantity);
                PurchaseLine.Validate("Direct Unit Cost", PurchaseRequestLine."Est. Unit Cost");
                PurchaseLine.Insert(true);
            until PurchaseRequestLine.Next() = 0;

        PurchaseRequest.Status := PurchaseRequest.Status::Ordered;
        PurchaseRequest."Purchase Order No." := PurchaseHeader."No.";
        PurchaseRequest.Modify();
        exit(PurchaseHeader."No.");
    end;

    /// <summary>Closes the Ordered request linked to a purchase order once that order is completely received (BR-07).</summary>
    procedure CloseIfCompletelyReceived(PurchaseHeader: Record "Purchase Header")
    var
        PurchaseRequest: Record "Purchase Request Header";
        PurchaseLine: Record "Purchase Line";
    begin
        if PurchaseHeader."Purch. Request No." = '' then
            exit;
        if not PurchaseRequest.Get(PurchaseHeader."Purch. Request No.") then
            exit;
        if PurchaseRequest.Status <> PurchaseRequest.Status::Ordered then
            exit;

        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchaseLine.SetFilter("Outstanding Quantity", '<>0');
        if not PurchaseLine.IsEmpty() then
            exit;

        PurchaseRequest.Status := PurchaseRequest.Status::Closed;
        PurchaseRequest.Modify();
    end;

    /// <summary>Who may change a request through pages or APIs (BR-02): its requester while Draft, a buyer while Approved.</summary>
    procedure CheckCanModify(PurchaseRequest: Record "Purchase Request Header")
    begin
        case PurchaseRequest.Status of
            PurchaseRequest.Status::Draft:
                CheckRequesterOrAdmin(PurchaseRequest);
            PurchaseRequest.Status::Approved:
                CheckBuyerOrAdmin(PurchaseRequest);
            else
                Error(StatusLockedErr, PurchaseRequest."No.", PurchaseRequest.Status);
        end;
    end;

    /// <summary>Only a Draft request can be deleted, by its requester (BR-02).</summary>
    procedure CheckCanDelete(PurchaseRequest: Record "Purchase Request Header")
    begin
        if PurchaseRequest.Status <> PurchaseRequest.Status::Draft then
            Error(StatusLockedErr, PurchaseRequest."No.", PurchaseRequest.Status);
        CheckRequesterOrAdmin(PurchaseRequest);
    end;

    /// <summary>Lines can be added, changed or deleted only while their request is Draft, by its requester (BR-02).</summary>
    procedure CheckCanChangeLines(DocumentNo: Code[20])
    var
        PurchaseRequest: Record "Purchase Request Header";
    begin
        if not PurchaseRequest.Get(DocumentNo) then
            exit;
        if PurchaseRequest.Status <> PurchaseRequest.Status::Draft then
            Error(StatusLockedErr, PurchaseRequest."No.", PurchaseRequest.Status);
        CheckRequesterOrAdmin(PurchaseRequest);
    end;

    /// <summary>
    /// Visibility of purchase requests for the signed-in user (BR-08). Returns false when the user sees everything (admin).
    /// Requesters (and users not set up) see their own requests, drafts included (RequesterEmailFilter).
    /// Others never see drafts (HideDrafts): managers the requests of their department (DepartmentFilter),
    /// the finance director and the buyer all requests. Only requesters and the admin can create requests,
    /// so no other role has drafts of its own.
    /// </summary>
    procedure GetVisibilityFilter(var RequesterEmailFilter: Text[80]; var DepartmentFilter: Code[20]; var HideDrafts: Boolean): Boolean
    var
        PRUserSetup: Record "PR User Setup";
    begin
        RequesterEmailFilter := '';
        DepartmentFilter := '';
        HideDrafts := false;
        if not GetCurrentUserSetup(PRUserSetup) then begin
            RequesterEmailFilter := GetCurrentUserEmail();
            if RequesterEmailFilter = '' then
                RequesterEmailFilter := NoAccessTok;
            exit(true);
        end;
        case PRUserSetup.Role of
            PRUserSetup.Role::Requester:
                begin
                    RequesterEmailFilter := PRUserSetup.Email;
                    exit(true);
                end;
            PRUserSetup.Role::Manager:
                begin
                    DepartmentFilter := PRUserSetup."Department Code";
                    if DepartmentFilter = '' then
                        DepartmentFilter := NoAccessTok;
                    HideDrafts := true;
                    exit(true);
                end;
            PRUserSetup.Role::Admin:
                exit(false);
        end;
        // Finance director, buyer: all requests except drafts.
        HideDrafts := true;
        exit(true);
    end;

    /// <summary>Applies BR-08 to a list of requests (filter group 2, so users cannot remove it).</summary>
    procedure ApplyVisibilityFilter(var PurchaseRequest: Record "Purchase Request Header")
    var
        RequesterEmailFilter: Text[80];
        DepartmentFilter: Code[20];
        HideDrafts: Boolean;
    begin
        if not GetVisibilityFilter(RequesterEmailFilter, DepartmentFilter, HideDrafts) then
            exit;
        PurchaseRequest.FilterGroup(2);
        if RequesterEmailFilter <> '' then
            PurchaseRequest.SetRange("Requester Email", RequesterEmailFilter);
        if DepartmentFilter <> '' then
            PurchaseRequest.SetRange("Department Code", DepartmentFilter);
        if HideDrafts then
            PurchaseRequest.SetFilter(Status, '<>%1', PurchaseRequest.Status::Draft);
        PurchaseRequest.FilterGroup(0);
    end;

    /// <summary>True when an approval reminder is due (BR-09): waiting for a decision longer than the reminder delay.</summary>
    procedure IsReminderDue(PurchaseRequest: Record "Purchase Request Header"): Boolean
    var
        PRSetup: Record "PR Setup";
        WaitingMs: BigInteger;
    begin
        if not (PurchaseRequest.Status in [PurchaseRequest.Status::Submitted, PurchaseRequest.Status::"Pending Finance"]) then
            exit(false);
        if PurchaseRequest."Submitted At" = 0DT then
            exit(false);
        PRSetup.GetSetup();
        WaitingMs := CurrentDateTime() - PurchaseRequest."Submitted At";
        exit(WaitingMs > PRSetup."Reminder After (days)" * 86400000L);
    end;

    /// <summary>Lowercase authentication email of the signed-in user.</summary>
    procedure GetCurrentUserEmail(): Text[80]
    var
        User: Record User;
    begin
        if User.Get(UserSecurityId()) then
            exit(CopyStr(LowerCase(User."Authentication Email"), 1, 80));
        exit('');
    end;

    /// <summary>Role of the signed-in user in PR User Setup; false if the user is not set up.</summary>
    procedure GetCurrentUserSetup(var PRUserSetup: Record "PR User Setup"): Boolean
    begin
        exit(PRUserSetup.Get(GetCurrentUserEmail()));
    end;

    procedure IsCurrentUserInRole(Role: Enum "PR Role"): Boolean
    var
        PRUserSetup: Record "PR User Setup";
    begin
        if not GetCurrentUserSetup(PRUserSetup) then
            exit(false);
        exit(PRUserSetup.Role = Role);
    end;

    local procedure CheckRequesterOrAdmin(PurchaseRequest: Record "Purchase Request Header")
    begin
        if GetCurrentUserEmail() = PurchaseRequest."Requester Email" then
            exit;
        if IsCurrentUserInRole(Enum::"PR Role"::Admin) then
            exit;
        Error(NotRequesterErr, PurchaseRequest."Requester Email", PurchaseRequest."No.");
    end;

    local procedure CheckBuyerOrAdmin(PurchaseRequest: Record "Purchase Request Header")
    begin
        if IsCurrentUserInRole(Enum::"PR Role"::Buyer) or IsCurrentUserInRole(Enum::"PR Role"::Admin) then
            exit;
        Error(NotBuyerErr, PurchaseRequest."No.");
    end;

    /// <summary>
    /// Checks who may decide and returns the level (1 or 2) and the email recorded as decider.
    /// ApproverEmail given (flow): it must be the current approver; only that user or an Admin (service account) may pass it.
    /// ApproverEmail blank (BC UI): the signed-in user must be the current approver, or an Admin deciding on their behalf
    /// (the history then records the Admin, who actually decided).
    /// </summary>
    local procedure CheckDecisionAllowed(PurchaseRequest: Record "Purchase Request Header"; ApproverEmail: Text; var DeciderEmail: Text[80]): Integer
    var
        Email: Text;
        CurrentUserEmail: Text[80];
    begin
        if not (PurchaseRequest.Status in [PurchaseRequest.Status::Submitted, PurchaseRequest.Status::"Pending Finance"]) then
            Error(NotWaitingErr, PurchaseRequest."No.", PurchaseRequest.Status);

        CurrentUserEmail := GetCurrentUserEmail();
        Email := LowerCase(DelChr(ApproverEmail, '<>', ' '));
        if Email = '' then begin
            if (CurrentUserEmail <> PurchaseRequest."Current Approver Email") and not IsCurrentUserInRole(Enum::"PR Role"::Admin) then
                Error(NotCurrentApproverErr, CurrentUserEmail, PurchaseRequest."No.", PurchaseRequest."Current Approver Email");
            DeciderEmail := CurrentUserEmail;
        end else begin
            if Email <> PurchaseRequest."Current Approver Email" then
                Error(NotCurrentApproverErr, Email, PurchaseRequest."No.", PurchaseRequest."Current Approver Email");
            if (Email <> CurrentUserEmail) and not IsCurrentUserInRole(Enum::"PR Role"::Admin) then
                Error(NotAllowedErr, Email);
            DeciderEmail := CopyStr(Email, 1, MaxStrLen(DeciderEmail));
        end;

        if PurchaseRequest.Status = PurchaseRequest.Status::Submitted then
            exit(1);
        exit(2);
    end;

    local procedure InsertApprovalEntry(PurchaseRequest: Record "Purchase Request Header"; Level: Integer; DeciderEmail: Text[80]; Decision: Enum "PR Decision"; DecisionComment: Text)
    var
        PRApprovalEntry: Record "PR Approval Entry";
    begin
        PRApprovalEntry.Init();
        PRApprovalEntry."Request No." := PurchaseRequest."No.";
        PRApprovalEntry.Level := Level;
        PRApprovalEntry."Approver Email" := DeciderEmail;
        PRApprovalEntry.Decision := Decision;
        PRApprovalEntry.Comment := CopyStr(DecisionComment, 1, MaxStrLen(PRApprovalEntry.Comment));
        PRApprovalEntry."Decision Date-Time" := CurrentDateTime();
        PRApprovalEntry.Insert();
    end;

    local procedure FindManager(DepartmentCode: Code[20]): Text[80]
    var
        PRUserSetup: Record "PR User Setup";
    begin
        PRUserSetup.SetRange(Role, PRUserSetup.Role::Manager);
        PRUserSetup.SetRange("Department Code", DepartmentCode);
        if not PRUserSetup.FindFirst() then
            Error(NoApproverErr, PRUserSetup.Role::Manager, DepartmentCode);
        exit(PRUserSetup.Email);
    end;

    local procedure FindFinanceDirector(): Text[80]
    var
        PRUserSetup: Record "PR User Setup";
    begin
        PRUserSetup.SetRange(Role, PRUserSetup.Role::"Finance Director");
        if not PRUserSetup.FindFirst() then
            Error(NoFinanceDirectorErr);
        exit(PRUserSetup.Email);
    end;
}
