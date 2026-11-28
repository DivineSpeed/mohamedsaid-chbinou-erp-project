/// <summary>Reacts to standard Business Central events.</summary>
codeunit 50101 "PR Event Subscribers"
{
    /// <summary>After a purchase order is posted with a receipt, close its purchase request if the order is completely received (BR-07).</summary>
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPostPurchaseDoc', '', false, false)]
    local procedure CloseRequestOnReceipt(var PurchaseHeader: Record "Purchase Header"; PurchRcpHdrNo: Code[20])
    var
        PRManagement: Codeunit "PR Management";
    begin
        if PurchRcpHdrNo = '' then
            exit;
        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Order then
            exit;
        PRManagement.CloseIfCompletelyReceived(PurchaseHeader);
    end;
}
