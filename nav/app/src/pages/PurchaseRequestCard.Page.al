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
        area(Processing)
        {
            action(Submit)
            {
                ApplicationArea = All;
                Caption = 'Submit';
                Image = SendApprovalRequest;
                Visible = IsDraft;
                ToolTip = 'Send the request to the manager of its department for approval.';

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                    PRManagement.Submit(Rec);
                    CurrPage.Update(false);
                    Message(SubmittedMsg, Rec."No.", Rec."Current Approver Email");
                end;
            }
            action(Approve)
            {
                ApplicationArea = All;
                Caption = 'Approve';
                Image = Approve;
                Visible = IsWaitingForDecision;
                ToolTip = 'Approve the request as its current approver.';

                trigger OnAction()
                var
                    DecisionComment: Text[250];
                begin
                    if not AskComment(ApproveInstructionTxt, DecisionComment) then
                        exit;
                    PRManagement.Approve(Rec, '', DecisionComment);
                    CurrPage.Update(false);
                    Message(DecisionMsg, Rec."No.", Rec.Status);
                end;
            }
            action(Reject)
            {
                ApplicationArea = All;
                Caption = 'Reject';
                Image = Reject;
                Visible = IsWaitingForDecision;
                ToolTip = 'Reject the request as its current approver. A reason is required.';

                trigger OnAction()
                var
                    DecisionComment: Text[250];
                begin
                    if not AskComment(RejectInstructionTxt, DecisionComment) then
                        exit;
                    PRManagement.Reject(Rec, '', DecisionComment);
                    CurrPage.Update(false);
                    Message(DecisionMsg, Rec."No.", Rec.Status);
                end;
            }
            action(Reopen)
            {
                ApplicationArea = All;
                Caption = 'Revise';
                Image = ReOpen;
                Visible = IsRejected;
                ToolTip = 'Put the rejected request back to Draft so that it can be changed and submitted again.';

                trigger OnAction()
                begin
                    PRManagement.Reopen(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(CreatePurchaseOrder)
            {
                ApplicationArea = All;
                Caption = 'Create Purchase Order';
                Image = MakeOrder;
                Visible = IsApproved;
                ToolTip = 'Create a purchase order for the chosen vendor from the request lines.';

                trigger OnAction()
                var
                    PurchaseOrderNo: Code[20];
                begin
                    CurrPage.SaveRecord();
                    PurchaseOrderNo := PRManagement.CreatePurchaseOrder(Rec);
                    CurrPage.Update(false);
                    Message(OrderCreatedMsg, PurchaseOrderNo, Rec."No.");
                end;
            }
        }
        area(Reporting)
        {
            action(PrintRequest)
            {
                ApplicationArea = All;
                Caption = 'Print';
                Image = Print;
                ToolTip = 'Print the purchase request with its lines and approval history.';

                trigger OnAction()
                var
                    PurchaseRequest: Record "Purchase Request Header";
                begin
                    PurchaseRequest.SetRange("No.", Rec."No.");
                    Report.RunModal(Report::"Purchase Request", true, false, PurchaseRequest);
                end;
            }
        }
        area(Navigation)
        {
            action(PurchaseOrder)
            {
                ApplicationArea = All;
                Caption = 'Purchase Order';
                Image = Document;
                Enabled = HasPurchaseOrder;
                ToolTip = 'Open the purchase order created from this request.';

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                begin
                    PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, Rec."Purchase Order No.");
                    Page.Run(Page::"Purchase Order", PurchaseHeader);
                end;
            }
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
            group(Category_Process)
            {
                Caption = 'Process';
                actionref(Submit_Promoted; Submit) { }
                actionref(Approve_Promoted; Approve) { }
                actionref(Reject_Promoted; Reject) { }
                actionref(Reopen_Promoted; Reopen) { }
                actionref(CreatePurchaseOrder_Promoted; CreatePurchaseOrder) { }
            }
            group(Category_Report)
            {
                Caption = 'Print';
                actionref(PrintRequest_Promoted; PrintRequest) { }
            }
            group(Category_Navigate)
            {
                Caption = 'Related';
                actionref(ApprovalEntries_Promoted; ApprovalEntries) { }
                actionref(PurchaseOrder_Promoted; PurchaseOrder) { }
            }
        }
    }

    var
        PRManagement: Codeunit "PR Management";
        IsDraft: Boolean;
        IsApproved: Boolean;
        IsRejected: Boolean;
        IsWaitingForDecision: Boolean;
        HasPurchaseOrder: Boolean;
        SubmittedMsg: Label 'Purchase request %1 was submitted. Waiting for %2.', Comment = '%1 = request number, %2 = approver email';
        DecisionMsg: Label 'Purchase request %1 is now %2.', Comment = '%1 = request number, %2 = status';
        OrderCreatedMsg: Label 'Purchase order %1 was created from purchase request %2.', Comment = '%1 = order number, %2 = request number';
        ApproveInstructionTxt: Label 'Approve this purchase request. You can add a comment.';
        RejectInstructionTxt: Label 'Reject this purchase request. Enter the reason.';

    trigger OnAfterGetCurrRecord()
    begin
        SetActionState();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        IsDraft := true;
        IsApproved := false;
        IsRejected := false;
        IsWaitingForDecision := false;
        HasPurchaseOrder := false;
    end;

    local procedure SetActionState()
    begin
        IsDraft := Rec.Status = Rec.Status::Draft;
        IsApproved := Rec.Status = Rec.Status::Approved;
        IsRejected := Rec.Status = Rec.Status::Rejected;
        IsWaitingForDecision := Rec.Status in [Rec.Status::Submitted, Rec.Status::"Pending Finance"];
        HasPurchaseOrder := Rec."Purchase Order No." <> '';
    end;

    local procedure AskComment(Instruction: Text; var DecisionComment: Text[250]): Boolean
    var
        PRDecisionDialog: Page "PR Decision Dialog";
    begin
        PRDecisionDialog.SetInstruction(Instruction);
        if PRDecisionDialog.RunModal() <> Action::OK then
            exit(false);
        DecisionComment := PRDecisionDialog.GetComment();
        exit(true);
    end;
}
