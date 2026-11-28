table 50100 "PR Setup"
{
    Caption = 'Purchase Request Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Request Nos."; Code[20])
        {
            Caption = 'Request Nos.';
            TableRelation = "No. Series";
        }
        field(3; "Finance Threshold"; Decimal)
        {
            Caption = 'Finance Threshold';
            AutoFormatType = 1;
            MinValue = 0;
            InitValue = 5000;
        }
        field(4; "Reminder After (days)"; Integer)
        {
            Caption = 'Reminder After (days)';
            MinValue = 0;
            InitValue = 2;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }

    /// <summary>Returns the single setup record, creating it with default values if it does not exist yet.</summary>
    procedure GetSetup()
    begin
        if not Get() then begin
            Init();
            Insert();
        end;
    end;
}
