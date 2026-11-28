/// <summary>Printable purchase request: header, lines with total, and approval history (FR-21).</summary>
report 50100 "Purchase Request"
{
    Caption = 'Purchase Request';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = PurchaseRequestRDLC;

    dataset
    {
        dataitem(Header; "Purchase Request Header")
        {
            RequestFilterFields = "No.", Status;
            column(CompanyName; CompanyProperty.DisplayName()) { }
            column(PR_No; "No.") { }
            column(PR_Description; Description) { }
            column(PR_Justification; Justification) { }
            column(PR_RequesterName; "Requester Name") { }
            column(PR_RequesterEmail; "Requester Email") { }
            column(PR_Department; "Department Code") { }
            column(PR_RequestDate; Format("Request Date")) { }
            column(PR_NeededBy; Format("Needed-by Date")) { }
            column(PR_Status; Format(Status)) { }
            column(PR_TotalAmount; "Total Amount") { }
            column(PR_Vendor; "Vendor No.") { }
            column(PR_PurchaseOrder; "Purchase Order No.") { }

            dataitem(PRLine; "Purchase Request Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.");
                column(Line_No; "Line No.") { }
                column(Line_ItemNo; "Item No.") { }
                column(Line_Description; Description) { }
                column(Line_Quantity; Quantity) { }
                column(Line_UoM; "Unit of Measure Code") { }
                column(Line_UnitCost; "Est. Unit Cost") { }
                column(Line_Amount; "Line Amount") { }
            }
            dataitem(PREntry; "PR Approval Entry")
            {
                DataItemLink = "Request No." = field("No.");
                DataItemTableView = sorting("Request No.", "Entry No.");
                column(Entry_No; "Entry No.") { }
                column(Entry_Level; Level) { }
                column(Entry_Approver; "Approver Email") { }
                column(Entry_Decision; Format(Decision)) { }
                column(Entry_Comment; Comment) { }
                column(Entry_DateTime; Format("Decision Date-Time")) { }
            }

            trigger OnPreDataItem()
            begin
                PRManagement.ApplyVisibilityFilter(Header);
            end;

            trigger OnAfterGetRecord()
            begin
                CalcFields("Total Amount");
            end;
        }
    }

    rendering
    {
        layout(PurchaseRequestRDLC)
        {
            Type = RDLC;
            LayoutFile = './src/reports/layouts/PurchaseRequest.rdl';
            Caption = 'Purchase Request (RDLC)';
        }
    }

    var
        PRManagement: Codeunit "PR Management";
}
