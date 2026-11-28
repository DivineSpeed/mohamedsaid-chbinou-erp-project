page 50101 "PR User Setup"
{
    Caption = 'Purchase Request User Setup';
    PageType = List;
    SourceTable = "PR User Setup";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Users)
            {
                field(Email; Rec.Email)
                {
                    ToolTip = 'Specifies the user''s sign-in email address.';
                }
                field("Full Name"; Rec."Full Name")
                {
                    ToolTip = 'Specifies the user''s name.';
                }
                field(Role; Rec.Role)
                {
                    ToolTip = 'Specifies the user''s role in the purchase request process.';
                }
                field("Department Code"; Rec."Department Code")
                {
                    ToolTip = 'Specifies the user''s department. Required for requesters and managers.';
                }
            }
        }
    }
}
