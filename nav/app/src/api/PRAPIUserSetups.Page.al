/// <summary>
/// Role and department of users (read-only). The app reads the caller's own row at startup;
/// only admins (the flows' service account) see every row.
/// GET /api/erpigl5/purchaseRequest/v1.0/companies({id})/prUserSetups
/// </summary>
page 50122 "PR API User Setups"
{
    PageType = API;
    APIPublisher = 'erpigl5';
    APIGroup = 'purchaseRequest';
    APIVersion = 'v1.0';
    EntityName = 'prUserSetup';
    EntitySetName = 'prUserSetups';
    EntityCaption = 'PR User Setup';
    EntitySetCaption = 'PR User Setups';
    SourceTable = "PR User Setup";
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
                field(email; Rec.Email) { Caption = 'Email'; }
                field(fullName; Rec."Full Name") { Caption = 'Full Name'; }
                field(role; Rec.Role) { Caption = 'Role'; }
                field(departmentCode; Rec."Department Code") { Caption = 'Department Code'; }
            }
        }
    }

    trigger OnOpenPage()
    var
        PRManagement: Codeunit "PR Management";
    begin
        if PRManagement.IsCurrentUserInRole(Enum::"PR Role"::Admin) then
            exit;
        Rec.FilterGroup(2);
        Rec.SetRange(Email, PRManagement.GetCurrentUserEmail());
        Rec.FilterGroup(0);
    end;
}
