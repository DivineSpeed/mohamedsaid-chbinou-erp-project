table 50102 "Purchase Request Header"
{
    Caption = 'Purchase Request';
    DataClassification = CustomerContent;
    LookupPageId = "Purchase Request List";
    DrillDownPageId = "Purchase Request List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            Editable = false;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; Justification; Text[250])
        {
            Caption = 'Justification';
        }
        field(4; "Requester Email"; Text[80])
        {
            Caption = 'Requester Email';
            ExtendedDatatype = EMail;
            Editable = false;
        }
        field(5; "Requester Name"; Text[100])
        {
            Caption = 'Requester Name';
            Editable = false;
        }
        field(6; "Department Code"; Code[20])
        {
            Caption = 'Department Code';
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1), Blocked = const(false));
        }
        field(7; "Request Date"; Date)
        {
            Caption = 'Request Date';
            Editable = false;
        }
        field(8; "Needed-by Date"; Date)
        {
            Caption = 'Needed-by Date';
        }
        field(9; Status; Enum "PR Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(10; "Total Amount"; Decimal)
        {
            Caption = 'Total Amount';
            AutoFormatType = 1;
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = sum("Purchase Request Line"."Line Amount" where("Document No." = field("No.")));
        }
        field(11; "Current Approver Email"; Text[80])
        {
            Caption = 'Current Approver Email';
            ExtendedDatatype = EMail;
            Editable = false;
        }
        field(12; "Submitted At"; DateTime)
        {
            Caption = 'Submitted At';
            Editable = false;
        }
        field(13; "Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
            TableRelation = Vendor;

            trigger OnValidate()
            begin
                if "Vendor No." <> '' then
                    TestField(Status, Status::Approved);
            end;
        }
        field(14; "Purchase Order No."; Code[20])
        {
            Caption = 'Purchase Order No.';
            Editable = false;
            TableRelation = "Purchase Header"."No." where("Document Type" = const(Order));
        }
        field(15; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            Editable = false;
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(StatusKey; Status, "Department Code") { }
        key(RequesterKey; "Requester Email", Status) { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Description, Status) { }
        fieldgroup(Brick; "No.", Description, "Requester Name", Status, "Total Amount") { }
    }

    trigger OnInsert()
    var
        PRSetup: Record "PR Setup";
        NoSeries: Codeunit "No. Series";
    begin
        if "No." = '' then begin
            PRSetup.GetSetup();
            PRSetup.TestField("Request Nos.");
            "No. Series" := PRSetup."Request Nos.";
            "No." := NoSeries.GetNextNo("No. Series");
        end;
        InitRequester();
        if "Request Date" = 0D then
            "Request Date" := Today(); // real creation date, not the (demo) work date
        Status := Status::Draft;
    end;

    trigger OnModify()
    var
        PRManagement: Codeunit "PR Management";
    begin
        // Status changes are made by codeunit "PR Management" with Modify() (no trigger);
        // edits from pages and APIs run this check (BR-02).
        PRManagement.CheckCanModify(Rec);
    end;

    trigger OnDelete()
    var
        PurchaseRequestLine: Record "Purchase Request Line";
        PRManagement: Codeunit "PR Management";
    begin
        PRManagement.CheckCanDelete(Rec);
        PurchaseRequestLine.SetRange("Document No.", "No.");
        PurchaseRequestLine.DeleteAll(true);
    end;

    /// <summary>Fills the requester from the signed-in user and defaults the department from PR User Setup.</summary>
    local procedure InitRequester()
    var
        User: Record User;
        PRUserSetup: Record "PR User Setup";
    begin
        if "Requester Email" <> '' then
            exit;
        if not User.Get(UserSecurityId()) then
            exit;
        "Requester Email" := CopyStr(LowerCase(User."Authentication Email"), 1, MaxStrLen("Requester Email"));
        "Requester Name" := CopyStr(User."Full Name", 1, MaxStrLen("Requester Name"));
        if ("Department Code" = '') and PRUserSetup.Get("Requester Email") then
            "Department Code" := PRUserSetup."Department Code";
    end;
}
