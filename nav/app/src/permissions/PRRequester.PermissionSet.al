/// <summary>Requester: creates, edits and deletes their own Draft requests and submits them (rules in codeunit "PR Management").</summary>
permissionset 50101 "PR-REQUESTER"
{
    Caption = 'Purchase requests - requester';
    Assignable = true;
    IncludedPermissionSets = "PR-BASIC";

    Permissions =
        tabledata "Purchase Request Header" = RIMD,
        tabledata "Purchase Request Line" = RIMD;
}
