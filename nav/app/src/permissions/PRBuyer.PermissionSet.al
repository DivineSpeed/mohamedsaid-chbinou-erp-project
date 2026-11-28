/// <summary>Buyer: chooses the vendor of approved requests, creates purchase orders and posts receipts.</summary>
permissionset 50103 "PR-BUYER"
{
    Caption = 'Purchase requests - buyer';
    Assignable = true;
    IncludedPermissionSets = "PR-BASIC";

    Permissions =
        tabledata "Purchase Request Header" = RM,
        tabledata "Purchase Request Line" = R;
}
