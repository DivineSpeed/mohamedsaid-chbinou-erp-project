page 50103 "Purchase Request Card"
{
    Caption = 'Purchase Request';
    PageType = Document;
    SourceTable = "Purchase Request Header";
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of the purchase request.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = IsDraft;
                    ShowMandatory = true;
                    ToolTip = 'Specifies what is requested.';
                }
                field(Justification; Rec.Justification)
                {
                    ApplicationArea = All;
                    Editable = IsDraft;
                    MultiLine = true;
                    ShowMandatory = true;
                    ToolTip = 'Specifies why the goods are needed.';
                }
                field("Department Code"; Rec."Department Code")
                {
                    ApplicationArea = All;
                    Editable = IsDraft;
                    ShowMandatory = true;
                    ToolTip = 'Specifies the department the request is for.';
                }
                field("Needed-by Date"; Rec."Needed-by Date")
                {
                    ApplicationArea = All;
                    Editable = IsDraft;
                    ToolTip = 'Specifies when the goods are needed.';
                }
                field("Requester Name"; Rec."Requester Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the request.';
                }
                field("Requester Email"; Rec."Requester Email")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the email address of the requester.';
                }
                field("Request Date"; Rec."Request Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the request was created.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the request.';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the estimated total of the request lines.';
                }
            }
            part(Lines; "Purchase Request Subform")
            {
                ApplicationArea = All;
                Caption = 'Lines';
                SubPageLink = "Document No." = field("No.");
                Editable = IsDraft;
                UpdatePropagation = Both;
            }
            group(Approval)
            {
                Caption = 'Approval';
                field("Current Approver Email"; Rec."Current Approver Email")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who must decide on the request now.';
                }
                field("Submitted At"; Rec."Submitted At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the request was submitted for approval.';
                }
            }
            group(Purchasing)
            {
                Caption = 'Purchasing';
                field("Vendor No."; Rec."Vendor No.")
                {
                    ApplicationArea = All;
                    Editable = IsApproved;
                    ToolTip = 'Specifies the vendor chosen by the buyer for the purchase order.';
                }
                field("Purchase Order No."; Rec."Purchase Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase order created from the request.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(ApprovalEntries)
            {
                ApplicationArea = All;
                Caption = 'Approval History';
                Image = Approvals;
                RunObject = page "PR Approval Entries";
                RunPageLink = "Request No." = field("No.");
                ToolTip = 'View the approval decisions recorded for this request.';
            }
        }
        area(Promoted)
        {
            actionref(ApprovalEntries_Promoted; ApprovalEntries) { }
        }
    }

    var
        IsDraft: Boolean;
        IsApproved: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        IsDraft := Rec.Status = Rec.Status::Draft;
        IsApproved := Rec.Status = Rec.Status::Approved;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        IsDraft := true;
        IsApproved := false;
    end;
}
