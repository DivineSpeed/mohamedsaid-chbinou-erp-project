page 50102 "Purchase Request List"
{
    Caption = 'Purchase Requests';
    PageType = List;
    SourceTable = "Purchase Request Header";
    CardPageId = "Purchase Request Card";
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Requests)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the purchase request.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what is requested.';
                }
                field("Requester Name"; Rec."Requester Name")
                {
                    ToolTip = 'Specifies who created the request.';
                }
                field("Department Code"; Rec."Department Code")
                {
                    ToolTip = 'Specifies the department the request is for.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the status of the request.';
                    StyleExpr = StatusStyle;
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ToolTip = 'Specifies the estimated total of the request lines.';
                }
                field("Request Date"; Rec."Request Date")
                {
                    ToolTip = 'Specifies when the request was created.';
                }
                field("Needed-by Date"; Rec."Needed-by Date")
                {
                    ToolTip = 'Specifies when the goods are needed.';
                }
                field("Current Approver Email"; Rec."Current Approver Email")
                {
                    ToolTip = 'Specifies who must decide on the request now.';
                }
                field("Purchase Order No."; Rec."Purchase Order No.")
                {
                    ToolTip = 'Specifies the purchase order created from the request.';
                }
            }
        }
    }

    actions
    {
        area(Reporting)
        {
            action(PrintRequests)
            {
                ApplicationArea = All;
                Caption = 'Print Requests';
                Image = Print;
                RunObject = report "Purchase Request";
                ToolTip = 'Print the selected purchase requests.';
            }
            action(ByDepartment)
            {
                ApplicationArea = All;
                Caption = 'Purchase Requests by Department';
                Image = Report;
                RunObject = report "Purchase Requests by Dept.";
                ToolTip = 'View purchase requests grouped by department and status, with amounts.';
            }
        }
        area(Promoted)
        {
            group(Category_Report)
            {
                Caption = 'Reports';
                actionref(PrintRequests_Promoted; PrintRequests) { }
                actionref(ByDepartment_Promoted; ByDepartment) { }
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnOpenPage()
    var
        PRManagement: Codeunit "PR Management";
    begin
        PRManagement.ApplyVisibilityFilter(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Approved, Rec.Status::Ordered, Rec.Status::Closed:
                StatusStyle := 'Favorable';
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';
            Rec.Status::Submitted, Rec.Status::"Pending Finance":
                StatusStyle := 'Ambiguous';
            else
                StatusStyle := 'Standard';
        end;
    end;
}
