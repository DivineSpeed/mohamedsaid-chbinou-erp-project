enum 50100 "PR Status"
{
    Extensible = false;
    Caption = 'Purchase Request Status';

    value(0; Draft) { Caption = 'Draft'; }
    value(1; Submitted) { Caption = 'Submitted'; }
    value(2; "Pending Finance") { Caption = 'Pending Finance'; }
    value(3; Approved) { Caption = 'Approved'; }
    value(4; Rejected) { Caption = 'Rejected'; }
    value(5; Ordered) { Caption = 'Ordered'; }
    value(6; Closed) { Caption = 'Closed'; }
}
