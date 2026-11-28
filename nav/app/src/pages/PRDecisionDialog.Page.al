/// <summary>Asks for the approver's comment when approving or rejecting inside Business Central.</summary>
page 50106 "PR Decision Dialog"
{
    Caption = 'Decision';
    PageType = StandardDialog;

    layout
    {
        area(Content)
        {
            field(Instruction; InstructionText)
            {
                ApplicationArea = All;
                ShowCaption = false;
                Editable = false;
                Style = Strong;
            }
            field(DecisionComment; DecisionComment)
            {
                ApplicationArea = All;
                Caption = 'Comment';
                MultiLine = true;
                ToolTip = 'Specifies the comment recorded with the decision. Required when rejecting.';
            }
        }
    }

    var
        InstructionText: Text;
        DecisionComment: Text[250];

    procedure SetInstruction(NewInstruction: Text)
    begin
        InstructionText := NewInstruction;
    end;

    procedure GetComment(): Text[250]
    begin
        exit(DecisionComment);
    end;
}
