#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use guardian_core::update::{UpdateError, Version, verify_manifest};

/// `fixtures/agent-update.txt(.sig)` was made by `scripts/agent-update.sh` with
/// the real release key (OpenSSL): the compiled public key and the signing
/// script agree.
#[test]
fn a_manifest_signed_by_the_release_script_verifies() {
    let m = include_bytes!("fixtures/agent-update.txt");
    let sig = include_bytes!("fixtures/agent-update.txt.sig");
    let man = verify_manifest(m, sig, Version(3, 0, 1)).unwrap();
    assert_eq!(man.for_platform("windows-x86").unwrap().len(), 2);
    let mut bad = m.to_vec();
    bad[30] ^= 1;
    assert_eq!(
        verify_manifest(&bad, sig, Version(3, 0, 1)),
        Err(UpdateError::BadSignature)
    );
}
