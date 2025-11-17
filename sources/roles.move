module typed_acl::roles;

use std::type_name;
use sui::bag::{Self, Bag};

/// Tries to authorize a role that already exists.
#[error(code = 1)]
const ERoleAlreadyExists: vector<u8> = b"Role already exists";
/// Tries to authenticate to a role that is not authorized.
#[error(code = 2)]
const EUnauthorizedUser: vector<u8> = b"Unauthorized user";
/// Tries to deauthorize a role that does not exist.
#[error(code = 3)]
const ERoleNotExists: vector<u8> = b"Role does not exist";
/// Tries to deauthorize the last admin.
#[error(code = 4)]
const ELastAdminCannotBeRemoved: vector<u8> =
    b"Last admin cannot be removed. You have to authorize another admin before removing the last one.";

/// The `AdminRole` which has the ability to add/remove other roles.
public struct AdminRole() has drop;

/// We keep the roles struct generic, using a Bag to store the different roles.
///
/// This allows us to add more roles in the future without changing the Roles
/// struct.
///
/// The only core role is the `admin`, for which we also keep a count. This is to add an extra security
/// later preventing the last admin from ever being removed.
public struct Roles has store {
    data: Bag,
    admin_count: u64,
}

/// A role is a struct that contains the address that is authorized
/// to perform certain actions.
public struct Role<phantom R> has copy, drop, store {
    addr: address,
}

public(package) fun new(ctx: &mut TxContext): Roles {
    Roles {
        data: bag::new(ctx),
        admin_count: 0,
    }
}

/// Authorize a role. If the role is Admin, we also increment the admin count.
public(package) fun authorize<R: drop>(roles: &mut Roles, addr: address) {
    let role = Role<R> { addr };
    // we ignore type, as we don't wanna allow the same "role" (role <> address)
    // to be authorized twice with different setups.
    assert!(!roles.data.contains(role), ERoleAlreadyExists);

    if (is_admin_role<R>()) roles.admin_count = roles.admin_count + 1;

    roles.data.add(role, true)
}

/// Deauthorize a role.
public(package) fun deauthorize<R: drop>(roles: &mut Roles, addr: address) {
    let role = Role<R> { addr };
    assert!(roles.data.contains_with_type<_, bool>(role), ERoleNotExists);

    // We cannot remove the last "role".
    if (is_admin_role<R>()) {
        assert!(roles.admin_count > 1, ELastAdminCannotBeRemoved);
        roles.admin_count = roles.admin_count - 1;
    };

    roles.data.remove<_, bool>(role);
}

public(package) fun is_authorized<R: drop>(roles: &Roles, addr: address): bool {
    let role = Role<R> { addr };
    roles.data.contains(role)
}

public(package) fun assert_is_authorized<R: drop>(roles: &Roles, addr: address) {
    assert!(roles.is_authorized<R>(addr), EUnauthorizedUser);
}

public(package) fun addr<R: drop>(role: &Role<R>): address {
    role.addr
}

fun is_admin_role<R: drop>(): bool {
    type_name::with_defining_ids<AdminRole>() == type_name::with_defining_ids<R>()
}
