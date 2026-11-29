/// <summary>
/// Approval history (read-only), limited to the requests the caller may see (BR-08).
/// GET /api/erpigl5/purchaseRequest/v1.0/companies({id})/prApprovalEntries
/// </summary>
page 50123 "PR API Approval Entries"
{
    PageType = API;
    APIPublisher = 'erpigl5';
    APIGroup = 'purchaseRequest';
    APIVersion = 'v1.0';
    EntityName = 'prApprovalEntry';
    EntitySetName = 'prApprovalEntries';
    EntityCaption = 'PR Approval Entry';
    EntitySetCaption = 'PR Approval Entries';
    SourceTable = "PR Approval Entry";
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(entryNumber; Rec."Entry No.") { Caption = 'Entry No.'; }
                field(requestNumber; Rec."Request No.") { Caption = 'Request No.'; }
                field(level; Rec.Level) { Caption = 'Level'; }
                field(approverEmail; Rec."Approver Email") { Caption = 'Approver Email'; }
                field(decision; Rec.Decision) { Caption = 'Decision'; }
                field(comment; Rec.Comment) { Caption = 'Comment'; }
                field(decisionDateTime; Rec."Decision Date-Time") { Caption = 'Decision Date-Time'; }
            }
        }
    }

    trigger OnOpenPage()
    var
        PRManagement: Codeunit "PR Management";
        RequesterEmailFilter: Text[80];
        DepartmentFilter: Code[20];
        HideDrafts: Boolean;
    begin
        if not PRManagement.GetVisibilityFilter(RequesterEmailFilter, DepartmentFilter, HideDrafts) then
            exit;
        Rec.FilterGroup(2);
        if RequesterEmailFilter <> '' then
            Rec.SetRange("Request Requester Email", RequesterEmailFilter);
        if DepartmentFilter <> '' then
            Rec.SetRange("Request Department Code", DepartmentFilter);
        if HideDrafts then
            Rec.SetFilter("Request Status", '<>%1', Enum::"PR Status"::Draft);
        Rec.FilterGroup(0);
    end;
}
