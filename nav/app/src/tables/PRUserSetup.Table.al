table 50101 "PR User Setup"
{
    Caption = 'Purchase Request User Setup';
    DataClassification = CustomerContent;
    LookupPageId = "PR User Setup";
    DrillDownPageId = "PR User Setup";

    fields
    {
        field(1; Email; Text[80])
        {
            Caption = 'Email';
            ExtendedDatatype = EMail;
            NotBlank = true;

            trigger OnValidate()
            begin
                Email := CopyStr(LowerCase(DelChr(Email, '<>', ' ')), 1, MaxStrLen(Email));
            end;
        }
        field(2; "Full Name"; Text[100])
        {
            Caption = 'Full Name';
        }
        field(3; Role; Enum "PR Role")
        {
            Caption = 'Role';
        }
        field(4; "Department Code"; Code[20])
        {
            Caption = 'Department Code';
            CaptionClass = '1,1,1';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1), Blocked = const(false));
        }
    }

    keys
    {
        key(PK; Email) { Clustered = true; }
        key(RoleDepartment; Role, "Department Code") { }
    }
}
