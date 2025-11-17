module typed_acl::demo_role;

use typed_acl::auth::Auth;
use typed_acl::demo::Demo;

/// A demonstration of how you can just add roles by adding a new type.
/// Admin can call `typed_acl::admin::authorize<DemoRole>(addr)` generically.
public struct DemoRole() has drop;

/// Now in our functions, we do not need to check for version + ACL, as we already know
/// that this was checked in `auth.move` file (otherwise you wouldn't have an `Auth<DemoRole` witness)
public fun foo(demo: &mut Demo, _: &Auth<DemoRole>) {
    // todo: do a privileged action only available to `DemoRole`
}
