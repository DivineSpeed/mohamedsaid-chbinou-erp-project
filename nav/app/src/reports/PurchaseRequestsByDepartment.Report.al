/// <summary>Purchase requests grouped by department, with status and amounts, subtotals per department and a grand total (FR-22).</summary>
report 50101 "Purchase Requests by Dept."
{
    Caption = 'Purchase Requests by Department';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = ByDepartmentRDLC;

    dataset
    {
        dataitem(Header; "Purchase Request Header")
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "Department Code", Status, "Request Date";
            column(CompanyName; CompanyProperty.DisplayName()) { }
            column(ReportFilters; FilterText) { }
            column(PR_No; "No.") { }
            column(PR_Description; Description) { }
            column(PR_RequesterName; "Requester Name") { }
            column(PR_Department; DepartmentCode) { }
            column(PR_DepartmentName; DepartmentName) { }
            column(PR_Status; Format(Status)) { }
            column(PR_RequestDate; Format("Request Date")) { }
            column(PR_TotalAmount; "Total Amount") { }

            trigger OnPreDataItem()
            begin
                FilterText := Header.GetFilters();
                PRManagement.ApplyVisibilityFilter(Header);
            end;

            trigger OnAfterGetRecord()
            var
                DimensionValue: Record "Dimension Value";
            begin
                CalcFields("Total Amount");
                DepartmentCode := "Department Code";
                DepartmentName := '';
                if DepartmentCode = '' then
                    DepartmentCode := NoDepartmentTok
                else begin
                    DimensionValue.SetRange("Global Dimension No.", 1);
                    DimensionValue.SetRange(Code, "Department Code");
                    if DimensionValue.FindFirst() then
                        DepartmentName := DimensionValue.Name;
                end;
            end;
        }
    }

    rendering
    {
        layout(ByDepartmentRDLC)
        {
            Type = RDLC;
            LayoutFile = './src/reports/layouts/PurchaseRequestsByDepartment.rdl';
            Caption = 'Purchase Requests by Department (RDLC)';
        }
    }

    var
        PRManagement: Codeunit "PR Management";
        FilterText: Text;
        DepartmentCode: Code[20];
        DepartmentName: Text[50];
        NoDepartmentTok: Label '(none)';
}
