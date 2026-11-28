tableextension 50100 "PR Purchase Header" extends "Purchase Header"
{
    fields
    {
        field(50100; "Purch. Request No."; Code[20])
        {
            Caption = 'Purch. Request No.';
            DataClassification = CustomerContent;
            TableRelation = "Purchase Request Header";
            Editable = false;
        }
    }
}
