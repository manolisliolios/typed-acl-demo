module typed_acl::admin;

use typed_acl::auth::Auth;
use typed_acl::demo::Demo;
use typed_acl::roles::AdminRole;

public fun authorize_role<R: drop>(demo: &mut Demo, _: &Auth<AdminRole>, addr: address) {
    demo.roles_mut().authorize<R>(addr);
}

public fun deauthorize_role<R: drop>(demo: &mut Demo, _: &Auth<AdminRole>, addr: address) {
    demo.roles_mut().deauthorize<R>(addr);
}
