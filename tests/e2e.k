import std;
import crypto_keychain from "..";

fn main() {
    var kc = crypto_keychain::Keychain { .. };
    assert(crypto_keychain::store_cred(kc, "kense-hub", "roy", "tok-abc"));

    var out = crypto_keychain::CredOut { .. };
    let rc_l = crypto_keychain::load_keychain(kc, "kense-hub", "roy", out);
    assert(rc_l == 1 && !out.ok && crypto_keychain::keychain_diagnostic(rc_l) == "keychain_locked");

    crypto_keychain::unlock(kc);
    assert(crypto_keychain::load_keychain(kc, "kense-hub", "roy", out) == 0 && out.ok && out.secret[..] == "tok-abc");

    // Lock clears access again
    crypto_keychain::lock(kc);
    assert(crypto_keychain::load_keychain(kc, "kense-hub", "roy", out) == 1 && !out.ok && out.secret[..] == "");

    // Invalid store/scope, missing cred, tampered MAC & diagnostics
    assert(!crypto_keychain::store_cred(kc, "", "u", "s"));
    crypto_keychain::unlock(kc);
    assert(crypto_keychain::load_keychain(kc, "", "roy", out) == 2);
    assert(crypto_keychain::load_keychain(kc, "kense-hub", "nobody", out) == 3);
    kc.entries[0].mac ^= 1;
    assert(crypto_keychain::load_keychain(kc, "kense-hub", "roy", out) == 4);
    assert(crypto_keychain::keychain_diagnostic(2) == "invalid_scope");
    assert(crypto_keychain::keychain_diagnostic(3) == "credential_not_found");
    assert(crypto_keychain::keychain_diagnostic(4) == "integrity_violation");
    print("E2E OK");
}
