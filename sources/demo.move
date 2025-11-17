module typed_acl::demo;

use typed_acl::roles::{Self, Roles};

const DEFAULT_VERSION: u8 = 1;

#[error(code = 1)]
const EInvalidVersion: vector<u8> = b"Invalid version.";

public struct Demo has key {
    id: UID,
    roles: Roles,
    version: u8,
}

fun init(ctx: &mut TxContext) {
    transfer::share_object(Demo {
        id: object::new(ctx),
        roles: roles::new(ctx),
        version: DEFAULT_VERSION,
    });
}

public(package) fun roles(demo: &Demo): &Roles {
    &demo.roles
}

public(package) fun roles_mut(demo: &mut Demo): &mut Roles {
    &mut demo.roles
}

public(package) fun assert_is_valid_version(demo: &Demo) {
    assert!(demo.version == DEFAULT_VERSION, EInvalidVersion);
}
