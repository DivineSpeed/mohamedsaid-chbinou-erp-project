/// <summary>
/// Purchase request lines (also reachable as purchaseRequests({id})/purchaseRequestLines).
/// GET/POST/PATCH/DELETE /api/erpigl5/purchaseRequest/v1.0/companies({id})/purchaseRequestLines
/// Changes are allowed only on Draft requests by their requester (table triggers, BR-02); rows follow BR-08.
/// </summary>
page 50121 "PR API Purchase Request Lines"
{
    PageType = API;
    APIPublisher = 'erpigl5';
    APIGroup = 'purchaseRequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequestLine';
    EntitySetName = 'purchaseRequestLines';
    EntityCaption = 'Purchase Request Line';
    EntitySetCaption = 'Purchase Request Lines';
    SourceTable = "Purchase Request Line";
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
                field(documentNumber; Rec."Document No.") { Caption = 'Document No.'; }
                field(lineNumber; Rec."Line No.") { Caption = 'Line No.'; }
                field(itemNumber; Rec."Item No.") { Caption = 'Item No.'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantity; Rec.Quantity) { Caption = 'Quantity'; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(estimatedUnitCost; Rec."Est. Unit Cost") { Caption = 'Est. Unit Cost'; }
                field(lineAmount; Rec."Line Amount") { Caption = 'Line Amount'; Editable = false; }
            }
        }
    }

    var
        PRManagement: Codeunit "PR Management";

    trigger OnOpenPage()
    var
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

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        LastLine: Record "Purchase Request Line";
    begin
        if Rec."Line No." = 0 then begin
            LastLine.SetRange("Document No.", Rec."Document No.");
            if LastLine.FindLast() then
                Rec."Line No." := LastLine."Line No." + 10000
            else
                Rec."Line No." := 10000;
        end;
        exit(true);
    end;
}
