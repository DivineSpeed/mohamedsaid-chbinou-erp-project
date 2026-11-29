// App.OnStart (typed in Studio: select App in the Tree view, property OnStart). Not pasteable as YAML.
// Who is signed in, and their role and department from Business Central (PR User Setup).
// The prUserSetups API returns only the caller's own row for non-admin users.
// BC sends enum names with spaces encoded ("Finance_x0020_Director"), hence the Substitute.
Set(gblUserEmail, Lower(User().Email));
Set(gblUserSetup, LookUp('prUserSetups (erpigl5/purchaseRequest/v1.0)', Email = gblUserEmail));
Set(gblRole, If(IsBlank(gblUserSetup), "", Substitute(Text(gblUserSetup.Role), "_x0020_", " ")));
Set(gblDepartment, gblUserSetup.'Department Code');

// Theme (same palette as the diagrams and reports)
Set(gblColorPrimary, RGBA(14, 107, 117, 1));
Set(gblColorPrimaryLight, RGBA(227, 241, 242, 1));
Set(gblColorInk, RGBA(28, 35, 48, 1));
Set(gblColorMuted, RGBA(93, 102, 117, 1));
Set(gblColorBorder, RGBA(213, 218, 225, 1));
Set(gblColorBg, RGBA(245, 247, 250, 1));
Set(gblColorDanger, RGBA(179, 38, 30, 1));
Set(gblColorSuccess, RGBA(11, 110, 60, 1));
Set(gblColorWarning, RGBA(176, 110, 0, 1))
