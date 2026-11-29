table 50103 "Purchase Request Line"
{
    Caption = 'Purchase Request Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            TableRelation = "Purchase Request Header";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(3; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item where(Blocked = const(false));

            trigger OnValidate()
            var
                Item: Record Item;
            begin
                if "Item No." = '' then begin
                    Description := '';
                    "Unit of Measure Code" := '';
                    "Est. Unit Cost" := 0;
                end else begin
                    Item.Get("Item No.");
                    Description := Item.Description;
                    "Unit of Measure Code" := Item."Base Unit of Measure";
                    "Est. Unit Cost" := Item."Unit Cost";
                end;
                UpdateLineAmount();
            end;
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(5; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;
            MinValue = 0;

            trigger OnValidate()
            begin
                UpdateLineAmount();
            end;
        }
        field(6; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
            TableRelation = "Item Unit of Measure".Code where("Item No." = field("Item No."));
        }
        field(7; "Est. Unit Cost"; Decimal)
        {
            Caption = 'Est. Unit Cost';
            AutoFormatType = 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                UpdateLineAmount();
            end;
        }
        field(8; "Line Amount"; Decimal)
        {
            Caption = 'Line Amount';
            AutoFormatType = 1;
            Editable = false;
        }
        field(20; "Request Requester Email"; Text[80])
        {
            Caption = 'Request Requester Email';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header"."Requester Email" where("No." = field("Document No.")));
        }
        field(21; "Request Department Code"; Code[20])
        {
            Caption = 'Request Department Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header"."Department Code" where("No." = field("Document No.")));
        }
        field(22; "Request Status"; Enum "PR Status")
        {
            Caption = 'Request Status';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Purchase Request Header".Status where("No." = field("Document No.")));
        }
    }

    keys
    {
        key(PK; "Document No.", "Line No.") { Clustered = true; SumIndexFields = "Line Amount"; }
    }

    trigger OnInsert()
    begin
        PRManagement.CheckCanChangeLines("Document No.");
    end;

    trigger OnModify()
    begin
        PRManagement.CheckCanChangeLines("Document No.");
    end;

    trigger OnDelete()
    begin
        PRManagement.CheckCanChangeLines("Document No.");
    end;

    var
        PRManagement: Codeunit "PR Management";

    local procedure UpdateLineAmount()
    begin
        "Line Amount" := Round(Quantity * "Est. Unit Cost");
    end;
}
