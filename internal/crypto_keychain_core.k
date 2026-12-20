namespace crypto_keychain_core;

import std;

fn tag64(svc: const u8[:], acct: const u8[:], secret: const u8[:]) -> u64 {
    var h: u64 = 14695981039346656037;
    for i in svc.len { h = (h ^ (svc[i] as u64)) * 1099511628211; }
    h ^= 0xff;
    for i in acct.len { h = (h ^ (acct[i] as u64)) * 1099511628211; }
    h ^= 0x55;
    for i in secret.len { h = (h ^ (secret[i] as u64)) * 1099511628211; }
    return h;
}
