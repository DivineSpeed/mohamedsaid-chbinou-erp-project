page 50100 "PR Setup"
{
    Caption = 'Purchase Request Setup';
    PageType = Card;
    SourceTable = "PR Setup";
    UsageCategory = Administration;
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Numbering)
            {
                Caption = 'Numbering';
                field("Request Nos."; Rec."Request Nos.")
                {
                    ToolTip = 'Specifies the number series used for new purchase requests.';
                }
            }
            group(Approval)
            {
                Caption = 'Approval';
                field("Finance Threshold"; Rec."Finance Threshold")
                {
                    ToolTip = 'Specifies the amount above which a purchase request also needs the finance director''s approval.';
                }
                field("Reminder After (days)"; Rec."Reminder After (days)")
                {
                    ToolTip = 'Specifies after how many days without a decision the approver receives a reminder.';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        Rec.GetSetup();
    end;
}
