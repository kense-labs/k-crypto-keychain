namespace crypto_keychain;

import std;
import .internal.crypto_keychain_core;

struct CredEntry {
    service: u8[..31] = "",
    account: u8[..31] = "",
    secret:  u8[..63] = "",
    mac:     u64      = 0,
}

struct Keychain {
    locked:  bool         = true,
    entries: CredEntry[8] = [CredEntry { .. }; 8],
    count:   i64          = 0,
}

struct CredOut {
    secret: u8[..63] = "",
    ok:     bool     = false,
}

inline fn keychain_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "keychain_locked"; }
    if rc == 2 { return "invalid_scope"; }
    if rc == 3 { return "credential_not_found"; }
    return "integrity_violation";
}

inline fn unlock(kc: Keychain&) {
    kc.locked = false;
}

inline fn lock(kc: Keychain&) {
    kc.locked = true;
}

inline fn store_cred(kc: Keychain&, service: const u8[:], account: const u8[:], secret: const u8[:]) -> bool {
    if kc.count >= 8 || service.len == 0 || service.len > 31 || account.len == 0 || account.len > 31 || secret.len > 63 {
        return false;
    }
    let m = crypto_keychain_core::tag64(service, account, secret);
    kc.entries[(kc.count) & 7] = CredEntry { service: service, account: account, secret: secret, mac: m };
    kc.count += 1;
    return true;
}

inline fn load_keychain(kc: Keychain&, service: const u8[:], account: const u8[:], out: CredOut&) -> i64 {
    out = CredOut { .. };
    if kc.locked {
        return 1;
    }
    if service.len == 0 || account.len == 0 {
        return 2;
    }
    for i in kc.count {
        let e = kc.entries[(i) & 7];
        if e.service[..] == service && e.account[..] == account {
            if crypto_keychain_core::tag64(e.service[..], e.account[..], e.secret[..]) != e.mac {
                return 4;
            }
            out = CredOut { secret: e.secret[..], ok: true };
            return 0;
        }
    }
    return 3;
}
