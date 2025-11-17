module typed_acl::auth;

use typed_acl::demo::Demo;

/// The Auth can be used as a witness to authorize
/// ATTENTION: This only works for SINGLETON objects. If you need type safety (e.g. for multi-currency) without
/// singletons, you should leverage types, so Auth would look like `Auth<T, R>`,
/// and again that assumes `T` is singleton.
public struct Auth<phantom R>(address) has drop;

/// Get an authorization proof in a PTB.
public fun new<R: drop>(demo: &mut Demo, ctx: &mut TxContext): Auth<R> {
    demo.assert_is_valid_version();

    demo.roles().assert_is_authorized<R>(ctx.sender());

    Auth<R>(ctx.sender())
}

/// Get the address of the authorized user.
public fun addr<R: drop>(auth: &Auth<R>): address {
    auth.0
}
