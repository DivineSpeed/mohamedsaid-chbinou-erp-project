page 50104 "Purchase Request Subform"
{
    Caption = 'Lines';
    PageType = ListPart;
    SourceTable = "Purchase Request Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    ToolTip = 'Specifies the item to purchase.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the item.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    ToolTip = 'Specifies how many units are requested.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit of measure.';
                }
                field("Est. Unit Cost"; Rec."Est. Unit Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the estimated cost of one unit. Defaults to the unit cost of the item.';
                }
                field("Line Amount"; Rec."Line Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the estimated amount of the line.';
                }
            }
        }
    }
}
