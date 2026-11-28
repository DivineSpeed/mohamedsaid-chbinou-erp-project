/// <summary>
/// Department manager and finance director: read the requests they may see and record decisions
/// (normally through the approval flow; in Business Central as a fallback).
/// </summary>
permissionset 50102 "PR-APPROVER"
{
    Caption = 'Purchase requests - approver';
    Assignable = true;
    IncludedPermissionSets = "PR-BASIC";

    Permissions =
        tabledata "Purchase Request Header" = RM,
        tabledata "Purchase Request Line" = R,
        tabledata "PR Approval Entry" = RI,
        report "Purchase Requests by Dept." = X;
}
