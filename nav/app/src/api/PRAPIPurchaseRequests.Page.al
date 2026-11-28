/// <summary>
/// Purchase requests for Power Apps and Power Automate.
/// GET/POST/PATCH/DELETE /api/erpigl5/purchaseRequest/v1.0/companies({id})/purchaseRequests
/// Bound actions: Microsoft.NAV.submit, .approve, .reject, .reopen, .createPurchaseOrder
/// Rows are limited to what the caller may see (BR-08); every change goes through codeunit "PR Management".
/// </summary>
page 50120 "PR API Purchase Requests"
{
    PageType = API;
    APIPublisher = 'erpigl5';
    APIGroup = 'purchaseRequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequest';
    EntitySetName = 'purchaseRequests';
    EntityCaption = 'Purchase Request';
    EntitySetCaption = 'Purchase Requests';
    SourceTable = "Purchase Request Header";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; Editable = false; }
                field(number; Rec."No.") { Caption = 'No.'; Editable = false; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(justification; Rec.Justification) { Caption = 'Justification'; }
                field(departmentCode; Rec."Department Code") { Caption = 'Department Code'; }
                field(neededByDate; Rec."Needed-by Date") { Caption = 'Needed-by Date'; }
                field(requesterEmail; Rec."Requester Email") { Caption = 'Requester Email'; Editable = false; }
                field(requesterName; Rec."Requester Name") { Caption = 'Requester Name'; Editable = false; }
                field(requestDate; Rec."Request Date") { Caption = 'Request Date'; Editable = false; }
                field(status; Rec.Status) { Caption = 'Status'; Editable = false; }
                field(totalAmount; Rec."Total Amount") { Caption = 'Total Amount'; Editable = false; }
                field(currentApproverEmail; Rec."Current Approver Email") { Caption = 'Current Approver Email'; Editable = false; }
                field(submittedAt; Rec."Submitted At") { Caption = 'Submitted At'; Editable = false; }
                field(reminderDue; ReminderDue) { Caption = 'Reminder Due'; Editable = false; }
                field(vendorNumber; Rec."Vendor No.") { Caption = 'Vendor No.'; }
                field(purchaseOrderNumber; Rec."Purchase Order No.") { Caption = 'Purchase Order No.'; Editable = false; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date'; Editable = false; }
                part(purchaseRequestLines; "PR API Purchase Request Lines")
                {
                    Caption = 'Lines';
                    EntityName = 'purchaseRequestLine';
                    EntitySetName = 'purchaseRequestLines';
                    SubPageLink = "Document No." = field("No.");
                }
            }
        }
    }

    var
        PRManagement: Codeunit "PR Management";
        ReminderDue: Boolean;

    trigger OnOpenPage()
    begin
        PRManagement.ApplyVisibilityFilter(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        ReminderDue := PRManagement.IsReminderDue(Rec);
    end;

    /// <summary>Submits the request for approval (BR-01, BR-03).</summary>
    [ServiceEnabled]
    procedure submit(var ActionContext: WebServiceActionContext)
    begin
        PRManagement.Submit(Rec);
        SetUpdated(ActionContext);
    end;

    /// <summary>Approves as approverEmail (blank = caller). Level 2 is decided by Business Central (BR-04).</summary>
    [ServiceEnabled]
    procedure approve(var ActionContext: WebServiceActionContext; approverEmail: Text; comment: Text)
    begin
        PRManagement.Approve(Rec, approverEmail, comment);
        SetUpdated(ActionContext);
    end;

    /// <summary>Rejects as approverEmail (blank = caller); comment is required (BR-05).</summary>
    [ServiceEnabled]
    procedure reject(var ActionContext: WebServiceActionContext; approverEmail: Text; comment: Text)
    begin
        PRManagement.Reject(Rec, approverEmail, comment);
        SetUpdated(ActionContext);
    end;

    /// <summary>Puts a rejected request back to Draft (BR-05).</summary>
    [ServiceEnabled]
    procedure reopen(var ActionContext: WebServiceActionContext)
    begin
        PRManagement.Reopen(Rec);
        SetUpdated(ActionContext);
    end;

    /// <summary>Creates the purchase order for the chosen vendor (BR-06).</summary>
    [ServiceEnabled]
    procedure createPurchaseOrder(var ActionContext: WebServiceActionContext)
    begin
        PRManagement.CreatePurchaseOrder(Rec);
        SetUpdated(ActionContext);
    end;

    local procedure SetUpdated(var ActionContext: WebServiceActionContext)
    begin
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"PR API Purchase Requests");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}
