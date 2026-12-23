//! Agent self-update: which release an agent installs, from where, and how it
//! proves the files are genuine.
//!
//! A release (`.github/workflows/release.yml`) carries the agent and worker for
//! each platform as separate assets plus `agent-update.txt`, a manifest listing
//! their SHA-256 and size, and `agent-update.txt.sig`, an ed25519 signature of
//! the manifest made with the release key (a GitHub secret). The public half,
//! [`RELEASE_PUBLIC_KEY`], is compiled into the agent: a file is installed only
//! if the signed manifest names it with that hash.
//!
//! Manifest (UTF-8 lines, `#` comments ignored):
//! ```text
//! guardian-agent-update 1
//! version 3.0.1
//! file linux-x86_64 guardian-agent <sha256 hex> <size> guardian-agent-linux-x86_64
//! file linux-x86_64 guardian-worker <sha256 hex> <size> guardian-worker-linux-x86_64
//! ```
//! A `file` line is: platform, installed name, SHA-256, size in bytes, asset name.

use ed25519_dalek::{Signature, VerifyingKey};

/// The GitHub repository releases come from.
pub const REPO: &str = "nazdravan/guardian";
/// The public key that signs `agent-update.txt` (raw ed25519, 32 bytes).
pub const RELEASE_PUBLIC_KEY: [u8; 32] = [
    0x66, 0x9f, 0x63, 0xd9, 0xc2, 0xa8, 0x4f, 0x0e, 0xe4, 0x0d, 0xf6, 0x8e, 0x1d, 0x03, 0x14, 0xf1,
    0x29, 0x41, 0x5d, 0xad, 0x2f, 0x93, 0x58, 0x34, 0x09, 0xe2, 0xfc, 0x38, 0x73, 0x91, 0xda, 0xda,
];
/// Name of the manifest asset.
pub const MANIFEST_ASSET: &str = "agent-update.txt";
/// Name of the signature asset.
pub const SIGNATURE_ASSET: &str = "agent-update.txt.sig";
/// Name of the server's manifest asset (its own file: agents refuse a manifest
/// that names files they do not know). Same format, first line
/// `guardian-server-update 1`, so neither manifest passes for the other.
pub const SERVER_MANIFEST_ASSET: &str = "server-update.txt";
/// Name of the server's signature asset.
pub const SERVER_SIGNATURE_ASSET: &str = "server-update.txt.sig";
const AGENT_HEADER: &str = "guardian-agent-update 1";
const SERVER_HEADER: &str = "guardian-server-update 1";
/// Largest manifest accepted.
pub const MAX_MANIFEST: usize = 16 * 1024;
/// Largest binary accepted.
pub const MAX_FILE: u64 = 128 * 1024 * 1024;

/// Why an update was refused.
#[derive(Debug, Clone, PartialEq, Eq, thiserror::Error)]
pub enum UpdateError {
    /// The version text is not `MAJOR.MINOR.PATCH`.
    #[error("{0:?} is not a version (MAJOR.MINOR.PATCH)")]
    BadVersion(String),
    /// The signature does not match the release key.
    #[error("the release signature is not valid")]
    BadSignature,
    /// The manifest cannot be read.
    #[error("the release manifest is invalid: {0}")]
    BadManifest(String),
    /// The manifest is for another version.
    #[error("the release manifest is for {found}, not {wanted}")]
    WrongVersion {
        /// Asked for.
        wanted: String,
        /// In the manifest.
        found: String,
    },
    /// Nothing for this computer's platform.
    #[error("the release has no files for {0}")]
    NoPlatform(String),
    /// A downloaded file does not match the manifest.
    #[error("{0} does not match the signed release (size or SHA-256)")]
    Mismatch(String),
}

/// A release version, compared numerically.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Version(pub u32, pub u32, pub u32);

impl Version {
    /// `3.0.1` (a leading `v` is allowed).
    pub fn parse(s: &str) -> Result<Version, UpdateError> {
        let bad = || UpdateError::BadVersion(s.to_string());
        let t = s.trim();
        let t = t.strip_prefix('v').unwrap_or(t);
        let mut it = t.split('.');
        let mut n = || -> Result<u32, UpdateError> {
            let p = it.next().ok_or_else(bad)?;
            if p.is_empty() || p.len() > 6 || !p.bytes().all(|b| b.is_ascii_digit()) {
                return Err(bad());
            }
            p.parse().map_err(|_| bad())
        };
        let v = Version(n()?, n()?, n()?);
        if it.next().is_some() {
            return Err(bad());
        }
        Ok(v)
    }
}

impl std::fmt::Display for Version {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}.{}.{}", self.0, self.1, self.2)
    }
}

/// This build's platform name in the manifest: `linux-x86_64`,
/// `windows-x86_64`, `windows-x86` (others have no releases).
pub fn this_platform() -> &'static str {
    match (std::env::consts::OS, std::env::consts::ARCH) {
        ("windows", "x86") => "windows-x86",
        ("windows", _) => "windows-x86_64",
        ("linux", "aarch64") => "linux-aarch64",
        ("linux", _) => "linux-x86_64",
        (os, _) => os,
    }
}

/// Where a release asset is downloaded from.
pub fn asset_url(version: Version, asset: &str) -> String {
    format!("https://github.com/{REPO}/releases/download/{version}/{asset}")
}

/// One file of a release for one platform.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ManifestFile {
    /// `linux-x86_64`, …
    pub platform: String,
    /// The name it is installed under (`guardian-agent`, `guardian-worker.exe`).
    pub name: String,
    /// SHA-256, lowercase hex.
    pub sha256: String,
    /// Size in bytes.
    pub size: u64,
    /// The release asset.
    pub asset: String,
}

/// A signed release manifest.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Manifest {
    /// Its version.
    pub version: Version,
    /// Every file.
    pub files: Vec<ManifestFile>,
}

impl Manifest {
    /// The files for `platform`.
    pub fn for_platform(&self, platform: &str) -> Result<Vec<&ManifestFile>, UpdateError> {
        let v: Vec<_> = self
            .files
            .iter()
            .filter(|f| f.platform == platform)
            .collect();
        if v.is_empty() {
            return Err(UpdateError::NoPlatform(platform.to_string()));
        }
        Ok(v)
    }
}

/// A plain file name: no path separators, no `..`, printable ASCII.
fn plain_name(s: &str) -> bool {
    !s.is_empty()
        && s.len() <= 100
        && s != "."
        && s != ".."
        && s.bytes()
            .all(|b| b.is_ascii_alphanumeric() || b"._-".contains(&b))
}

/// Parses an agent manifest (after its signature was checked).
pub fn parse_manifest(text: &str) -> Result<Manifest, UpdateError> {
    parse_with(AGENT_HEADER, text)
}

fn parse_with(header: &str, text: &str) -> Result<Manifest, UpdateError> {
    let bad = |m: &str| UpdateError::BadManifest(m.to_string());
    let mut lines = text
        .lines()
        .map(str::trim)
        .filter(|l| !l.is_empty() && !l.starts_with('#'));
    if lines.next() != Some(header) {
        return Err(bad("unknown format"));
    }
    let mut version = None;
    let mut files = Vec::new();
    for l in lines {
        let parts: Vec<&str> = l.split_whitespace().collect();
        match parts.as_slice() {
            ["version", v] => version = Some(Version::parse(v)?),
            ["file", platform, name, sha, size, asset] => {
                if !plain_name(platform) || !plain_name(name) || !plain_name(asset) {
                    return Err(bad("bad file name"));
                }
                if sha.len() != 64 || !sha.bytes().all(|b| b.is_ascii_hexdigit()) {
                    return Err(bad("bad sha256"));
                }
                let size: u64 = size.parse().map_err(|_| bad("bad size"))?;
                if size == 0 || size > MAX_FILE {
                    return Err(bad("bad size"));
                }
                files.push(ManifestFile {
                    platform: platform.to_string(),
                    name: name.to_string(),
                    sha256: sha.to_ascii_lowercase(),
                    size,
                    asset: asset.to_string(),
                });
            }
            _ => return Err(bad("unknown line")),
        }
    }
    Ok(Manifest {
        version: version.ok_or_else(|| bad("no version"))?,
        files,
    })
}

/// Checks the signature with `key` and parses the manifest; it must be for
/// `wanted`.
pub fn verify_manifest_with(
    key: &[u8; 32],
    manifest: &[u8],
    signature: &[u8],
    wanted: Version,
) -> Result<Manifest, UpdateError> {
    verify_with(AGENT_HEADER, key, manifest, signature, wanted)
}

/// [`verify_manifest_with`] for the server's manifest.
pub fn verify_server_manifest_with(
    key: &[u8; 32],
    manifest: &[u8],
    signature: &[u8],
    wanted: Version,
) -> Result<Manifest, UpdateError> {
    verify_with(SERVER_HEADER, key, manifest, signature, wanted)
}

fn verify_with(
    header: &str,
    key: &[u8; 32],
    manifest: &[u8],
    signature: &[u8],
    wanted: Version,
) -> Result<Manifest, UpdateError> {
    if manifest.len() > MAX_MANIFEST {
        return Err(UpdateError::BadManifest("too large".into()));
    }
    let key = VerifyingKey::from_bytes(key).map_err(|_| UpdateError::BadSignature)?;
    let sig = Signature::from_slice(signature).map_err(|_| UpdateError::BadSignature)?;
    key.verify_strict(manifest, &sig)
        .map_err(|_| UpdateError::BadSignature)?;
    let text =
        std::str::from_utf8(manifest).map_err(|_| UpdateError::BadManifest("not UTF-8".into()))?;
    let m = parse_with(header, text)?;
    if m.version != wanted {
        return Err(UpdateError::WrongVersion {
            wanted: wanted.to_string(),
            found: m.version.to_string(),
        });
    }
    Ok(m)
}

/// [`verify_manifest_with`] the release key.
pub fn verify_manifest(
    manifest: &[u8],
    signature: &[u8],
    wanted: Version,
) -> Result<Manifest, UpdateError> {
    verify_manifest_with(&RELEASE_PUBLIC_KEY, manifest, signature, wanted)
}

#[cfg(test)]
mod tests {
    use super::*;
    use ed25519_dalek::{Signer, SigningKey};

    const M: &str = "guardian-agent-update 1\n# built by CI\nversion 3.0.1\n\
        file linux-x86_64 guardian-agent 9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08 4 guardian-agent-linux-x86_64\n\
        file windows-x86 guardian-agent.exe 9F86D081884C7D659A2FEAA0C55AD015A3BF4F1B2B0B822CD15D6C15B0F00A08 4 guardian-agent-windows-x86.exe\n";

    #[test]
    fn versions() {
        assert_eq!(Version::parse("3.0.1"), Ok(Version(3, 0, 1)));
        assert_eq!(Version::parse("v3.10.0"), Ok(Version(3, 10, 0)));
        assert!(Version::parse("3.0").is_err());
        assert!(Version::parse("3.0.1-rc1").is_err());
        assert!(Version::parse("first_release").is_err());
        assert!(Version(3, 10, 0) > Version(3, 9, 9));
        assert_eq!(Version(3, 0, 1).to_string(), "3.0.1");
    }

    #[test]
    fn manifest_parses() {
        let m = parse_manifest(M).unwrap();
        assert_eq!(m.version, Version(3, 0, 1));
        let w = m.for_platform("windows-x86").unwrap();
        assert_eq!(w[0].name, "guardian-agent.exe");
        assert_eq!(
            w[0].sha256,
            "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
        );
        assert_eq!(
            m.for_platform("windows-x86_64"),
            Err(UpdateError::NoPlatform("windows-x86_64".into()))
        );
        assert!(parse_manifest("guardian-agent-update 2\nversion 3.0.1\n").is_err());
        assert!(
            parse_manifest(&M.replace("guardian-agent-linux-x86_64", "../../etc/passwd")).is_err()
        );
        assert!(parse_manifest(&M.replace(" guardian-agent ", " ../guardian-agent ")).is_err());
        assert!(parse_manifest("guardian-agent-update 1\n").is_err());
    }

    #[test]
    fn only_a_signed_manifest_for_the_wanted_version_passes() {
        let k = SigningKey::from_bytes(&[7; 32]);
        let pk = k.verifying_key().to_bytes();
        let sig = k.sign(M.as_bytes()).to_bytes();
        assert!(verify_manifest_with(&pk, M.as_bytes(), &sig, Version(3, 0, 1)).is_ok());
        assert_eq!(
            verify_manifest_with(&pk, M.as_bytes(), &sig, Version(3, 0, 2)),
            Err(UpdateError::WrongVersion {
                wanted: "3.0.2".into(),
                found: "3.0.1".into()
            })
        );
        let tampered = M.replace("3.0.1", "3.0.2");
        assert_eq!(
            verify_manifest_with(&pk, tampered.as_bytes(), &sig, Version(3, 0, 2)),
            Err(UpdateError::BadSignature)
        );
        let other = SigningKey::from_bytes(&[8; 32])
            .sign(M.as_bytes())
            .to_bytes();
        assert_eq!(
            verify_manifest_with(&pk, M.as_bytes(), &other, Version(3, 0, 1)),
            Err(UpdateError::BadSignature)
        );
        assert_eq!(
            verify_manifest(M.as_bytes(), &sig, Version(3, 0, 1)),
            Err(UpdateError::BadSignature),
            "a test key is not the release key"
        );
    }

    #[test]
    fn the_agent_and_server_manifests_do_not_pass_for_each_other() {
        use ed25519_dalek::{Signer, SigningKey};
        let key = SigningKey::from_bytes(&[7; 32]);
        let public = key.verifying_key().to_bytes();
        let v = Version(3, 0, 1);
        let agent = b"guardian-agent-update 1\nversion 3.0.1\n";
        let server = b"guardian-server-update 1\nversion 3.0.1\n";
        let (a, s) = (key.sign(agent).to_bytes(), key.sign(server).to_bytes());
        assert!(verify_manifest_with(&public, agent, &a, v).is_ok());
        assert!(verify_server_manifest_with(&public, server, &s, v).is_ok());
        assert!(verify_manifest_with(&public, server, &s, v).is_err());
        assert!(verify_server_manifest_with(&public, agent, &a, v).is_err());
        assert_eq!(
            verify_server_manifest_with(&public, server, &a, v),
            Err(UpdateError::BadSignature)
        );
    }

    #[test]
    fn the_compiled_key_is_a_valid_point() {
        assert!(VerifyingKey::from_bytes(&RELEASE_PUBLIC_KEY).is_ok());
    }

    #[test]
    fn urls() {
        assert_eq!(
            asset_url(Version(3, 0, 1), MANIFEST_ASSET),
            "https://github.com/nazdravan/guardian/releases/download/3.0.1/agent-update.txt"
        );
    }
}
