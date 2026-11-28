// Phase 0 smoke test: a custom API page, used to check that Power Apps / Power Automate
// can read our own endpoints through the Business Central connector.
// Endpoint: /api/erpigl5/purchaseRequest/v1.0/companies({id})/testVendors
// Temporary (Phase 0 smoke test): moved to ID 50149 in #5, removed in #7.
page 50149 "PR Test Vendor API"
{
    PageType = API;
    APIPublisher = 'erpigl5';
    APIGroup = 'purchaseRequest';
    APIVersion = 'v1.0';
    EntityName = 'testVendor';
    EntitySetName = 'testVendors';
    EntityCaption = 'Test Vendor';
    EntitySetCaption = 'Test Vendors';
    SourceTable = Vendor;
    ODataKeyFields = SystemId;
    DelayedInsert = true;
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
                field(number; Rec."No.") { Caption = 'No.'; }
                field(displayName; Rec.Name) { Caption = 'Name'; }
                field(city; Rec.City) { Caption = 'City'; }
                field(email; Rec."E-Mail") { Caption = 'Email'; }
            }
        }
    }
}
