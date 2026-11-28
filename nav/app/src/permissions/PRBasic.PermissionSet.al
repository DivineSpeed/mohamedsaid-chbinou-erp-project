/// <summary>
/// Common rights of every purchase request role (not assignable on its own).
/// Standard Business Central data (items, vendors, number series, purchase documents) comes from the
/// standard permission sets that the license assigns to every user.
/// </summary>
permissionset 50100 "PR-BASIC"
{
    Caption = 'Purchase requests - basic';
    Assignable = false;

    Permissions =
        table "PR Setup" = X,
        table "PR User Setup" = X,
        table "Purchase Request Header" = X,
        table "Purchase Request Line" = X,
        table "PR Approval Entry" = X,
        tabledata "PR Setup" = R,
        tabledata "PR User Setup" = R,
        tabledata "PR Approval Entry" = R,
        codeunit "PR Management" = X,
        codeunit "PR Event Subscribers" = X,
        page "Purchase Request List" = X,
        page "Purchase Request Card" = X,
        page "Purchase Request Subform" = X,
        page "PR Approval Entries" = X,
        page "PR Decision Dialog" = X,
        page "PR API Purchase Requests" = X,
        page "PR API Purchase Request Lines" = X,
        page "PR API User Setups" = X,
        page "PR API Approval Entries" = X,
        report "Purchase Request" = X;
}
