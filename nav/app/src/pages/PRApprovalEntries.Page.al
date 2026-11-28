page 50105 "PR Approval Entries"
{
    Caption = 'Purchase Request Approval History';
    PageType = List;
    SourceTable = "PR Approval Entry";
    SourceTableView = sorting("Request No.", "Entry No.");
    UsageCategory = History;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Request No."; Rec."Request No.")
                {
                    ToolTip = 'Specifies the purchase request.';
                }
                field(Level; Rec.Level)
                {
                    ToolTip = 'Specifies the approval level: 1 = department manager, 2 = finance director.';
                }
                field("Approver Email"; Rec."Approver Email")
                {
                    ToolTip = 'Specifies who decided.';
                }
                field(Decision; Rec.Decision)
                {
                    ToolTip = 'Specifies the decision.';
                }
                field(Comment; Rec.Comment)
                {
                    ToolTip = 'Specifies the approver''s comment.';
                }
                field("Decision Date-Time"; Rec."Decision Date-Time")
                {
                    ToolTip = 'Specifies when the decision was made.';
                }
            }
        }
    }
}
