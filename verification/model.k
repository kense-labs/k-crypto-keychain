import std;
import crypto_keychain from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for unlocked in 2 {
        for svc_ok in 2 {
            for acct_ok in 2 {
                for tamper in 2 {
                    var kc = crypto_keychain::Keychain { .. };
                    assert(crypto_keychain::store_cred(kc, "svc", "usr", "pw9"));
                    if unlocked == 1 { crypto_keychain::unlock(kc); }
                    if tamper == 1 { kc.entries[0].mac ^= 1; }
                    let svc = if svc_ok == 1 { "svc" } else { "other" };
                    let acct = if acct_ok == 1 { "usr" } else { "ghost" };
                    let expected = unlocked == 1 && svc_ok == 1 && acct_ok == 1 && tamper == 0;
                    var out = crypto_keychain::CredOut { .. };
                    let rc = crypto_keychain::load_keychain(kc, svc, acct, out);
                    let actual = rc == 0;
                    let post = if expected { out.ok && out.secret[..] == "pw9" } else { !out.ok && out.secret[..] == "" && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
