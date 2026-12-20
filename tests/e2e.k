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
    print("E2E OK");
}
