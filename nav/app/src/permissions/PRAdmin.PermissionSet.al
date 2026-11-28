/// <summary>Administrator and the flows' service account: setup, user roles and every request action.</summary>
permissionset 50104 "PR-ADMIN"
{
    Caption = 'Purchase requests - administrator';
    Assignable = true;
    IncludedPermissionSets = "PR-BASIC";

    Permissions =
        tabledata "PR Setup" = RIMD,
        tabledata "PR User Setup" = RIMD,
        tabledata "Purchase Request Header" = RIMD,
        tabledata "Purchase Request Line" = RIMD,
        tabledata "PR Approval Entry" = RI,
        page "PR Setup" = X,
        page "PR User Setup" = X,
        report "Purchase Requests by Dept." = X;
}
