//! "Collect works" over the school network: lists the signed-in user's
//! Documents for a console and hands out the files of that list in pieces.
//! Whether the console may ask at all is decided before ([`crate::local`]).

use std::fs::File;
use std::io::{Read, Seek, SeekFrom};
use std::path::PathBuf;

use guardian_platform::documents::{self, DocFile};
use guardian_platform::{Platform, UserSession};
use guardian_proto::v1::{
    LocalRefused, LocalReply, LocalRequest, WorksChunk, WorksFile, WorksList, local_reply,
    local_request,
};
use prost::Message as _;

/// Bytes of a file in one reply (a frame holds 64 KiB).
pub const CHUNK: usize = 60_000;
/// Bytes of the list in one reply.
const PAGE: usize = 50_000;

/// The list a console got on this connection and the file it is reading.
#[derive(Debug, Default)]
pub struct Session {
    listed: Option<Listed>,
}

#[derive(Debug)]
struct Listed {
    user: UserSession,
    root: PathBuf,
    files: Vec<DocFile>,
    skipped: u32,
    open: Option<(u32, File)>,
}

fn refuse(code: &str, message: impl Into<String>) -> local_reply::Kind {
    local_reply::Kind::Refused(LocalRefused {
        code: code.into(),
        message: message.into(),
    })
}

fn failed(message: impl Into<String>) -> local_reply::Kind {
    refuse("failed", message)
}

impl Session {
    /// Answers one works request. Blocks on the disk.
    pub fn answer(&mut self, platform: &dyn Platform, req: &LocalRequest) -> LocalReply {
        let kind = match &req.kind {
            Some(local_request::Kind::WorksList(r)) => self.list(platform, r.start),
            Some(local_request::Kind::WorksRead(r)) => self.read(platform, r.index, r.offset),
            _ => refuse("bad_request", "Malformed request."),
        };
        LocalReply {
            request_id: req.id.clone(),
            kind: Some(kind),
        }
    }

    fn list(&mut self, platform: &dyn Platform, start: u32) -> local_reply::Kind {
        if start == 0 {
            self.listed = None;
            match scan(platform) {
                Ok(l) => self.listed = Some(l),
                Err(k) => return k,
            }
        }
        let Some(l) = &self.listed else {
            return refuse("bad_request", "Nothing was listed yet.");
        };
        let mut out = WorksList {
            user: l.user.user.clone(),
            files: Vec::new(),
            total: u32::try_from(l.files.len()).unwrap_or(u32::MAX),
            skipped: l.skipped,
        };
        let mut size = 0;
        let from = usize::try_from(start).unwrap_or(usize::MAX);
        for f in l.files.iter().skip(from) {
            let w = WorksFile {
                path: f.parts.join("/"),
                size: f.size,
                modified_unix: f.modified_unix,
            };
            size += w.encoded_len() + 8;
            if size > PAGE {
                break;
            }
            out.files.push(w);
        }
        local_reply::Kind::WorksList(out)
    }

    fn read(&mut self, platform: &dyn Platform, index: u32, offset: u64) -> local_reply::Kind {
        let Some(l) = &mut self.listed else {
            return refuse("bad_request", "Nothing was listed yet.");
        };
        let found = usize::try_from(index).ok().and_then(|i| l.files.get(i));
        let Some(entry) = found else {
            return refuse("bad_request", "No such file in the list.");
        };
        if l.open.as_ref().is_none_or(|(i, _)| *i != index) {
            l.open = None;
            let mut got = Err(std::io::ErrorKind::Other.into());
            let (root, uid) = (&l.root, l.user.uid);
            let r = platform.as_user(&l.user, &mut || {
                got = documents::open(root, &entry.parts, uid);
            });
            if let Err(e) = r {
                return failed(e.to_string());
            }
            match got {
                Ok(f) => l.open = Some((index, f)),
                Err(e) => return failed(e.to_string()),
            }
        }
        let Some((_, f)) = &mut l.open else {
            return failed("not open");
        };
        let mut data = Vec::with_capacity(CHUNK);
        let limit = u64::try_from(CHUNK).unwrap_or(u64::MAX);
        let r = f
            .seek(SeekFrom::Start(offset))
            .and_then(|_| f.take(limit).read_to_end(&mut data));
        if let Err(e) = r {
            l.open = None;
            return failed(e.to_string());
        }
        let last = data.len() < CHUNK;
        if last {
            l.open = None;
        }
        local_reply::Kind::WorksChunk(WorksChunk { data, last })
    }
}

fn scan(platform: &dyn Platform) -> Result<Listed, local_reply::Kind> {
    let user = match platform.active_session() {
        Ok(Some(s)) => s,
        Ok(None) => return Err(refuse("no_user", "Nobody is signed in.")),
        Err(e) => return Err(failed(format!("cannot find the signed-in user: {e}"))),
    };
    let root = platform.documents_dir(&user).map_err(|e| {
        failed(format!(
            "cannot find the Documents folder of {}: {e}",
            user.user
        ))
    })?;
    let mut got = Ok(documents::Listing::default());
    platform
        .as_user(&user, &mut || got = documents::list(&root, user.uid))
        .map_err(|e| failed(format!("cannot act as {}: {e}", user.user)))?;
    let listing = got.map_err(|e| failed(format!("cannot read {}: {e}", root.display())))?;
    tracing::info!(
        "collecting works: {} files in {} for a console",
        listing.files.len(),
        root.display()
    );
    Ok(Listed {
        user,
        root,
        files: listing.files,
        skipped: listing.skipped,
        open: None,
    })
}
