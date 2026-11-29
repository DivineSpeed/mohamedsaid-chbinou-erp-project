table 50104 "PR Approval Entry"
{
    Caption = 'Purchase Request Approval Entry';
    DataClassification = CustomerContent;
    LookupPageId = "PR Approval Entries";
    DrillDownPageId = "PR Approval Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Request No."; Code[20])
        {
            Caption = 'Request No.';
            TableRelation = "Purchase Request Header";
            Editable = false;
        }
        field(3; Level; Integer)
        {
            Caption = 'Level';
            MinValue = 1;
            MaxValue = 2;
            Editable = false;
        }
        field(4; "Approver Email"; Text[80])
        {
            Caption = 'Approver Email';
            ExtendedDatatype = EMail;
            Editable = false;
        }
        field(5; Decision; Enum "PR Decision")
        {
            Caption = 'Decision';
            Editable = false;
        }
        field(6; Comment; Text[250])
        {
            Caption = 'Comment';
            Editable = false;
        }
        field(7; "Decision Date-Time"; DateTime)
        {
            Caption = 'Decision Date-Time';
            Editable = false;
        }
        field(20; "Request Requester Email"; Text[80])
        {
            Caption = 'Request Requester Email';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header"."Requester Email" where("No." = field("Request No.")));
        }
        field(21; "Request Department Code"; Code[20])
        {
            Caption = 'Request Department Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header"."Department Code" where("No." = field("Request No.")));
        }
        field(22; "Request Status"; Enum "PR Status")
        {
            Caption = 'Request Status';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header".Status where("No." = field("Request No.")));
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(RequestKey; "Request No.", "Entry No.") { }
    }
}
