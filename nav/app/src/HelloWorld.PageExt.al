// Phase 0 smoke test: proves that publishing from VS Code to the sandbox works.
// To be removed once the real objects exist.
pageextension 50100 "PR Hello Customer List" extends "Customer List"
{
    trigger OnOpenPage()
    begin
        Message('Purchase Request Management extension is installed.');
    end;
}
