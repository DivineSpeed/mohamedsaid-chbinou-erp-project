pageextension 50100 "PR Purchase Order" extends "Purchase Order"
{
    layout
    {
        addlast(General)
        {
            field("Purch. Request No."; Rec."Purch. Request No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the purchase request this order was created from.';
            }
        }
    }
}
