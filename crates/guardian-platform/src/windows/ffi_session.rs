//! WTS session lookup, `CreateProcessAsUserW`, the user's Documents folder and
//! reading files with the user's rights (the only `unsafe` for sessions).
#![allow(unsafe_code)]

use std::os::windows::ffi::OsStrExt;

use windows::Win32::Foundation::{CloseHandle, HANDLE};
use windows::Win32::Security::{
    DuplicateTokenEx, ImpersonateLoggedOnUser, RevertToSelf, SecurityImpersonation,
    TOKEN_ALL_ACCESS, TokenPrimary,
};
use windows::Win32::System::Com::CoTaskMemFree;
use windows::Win32::System::Environment::{CreateEnvironmentBlock, DestroyEnvironmentBlock};
use windows::Win32::System::RemoteDesktop::{
    ProcessIdToSessionId, WTS_CURRENT_SERVER_HANDLE, WTSFreeMemory, WTSGetActiveConsoleSessionId,
    WTSQuerySessionInformationW, WTSQueryUserToken, WTSUserName,
};
use windows::Win32::System::Threading::{
    CREATE_NO_WINDOW, CREATE_UNICODE_ENVIRONMENT, CreateProcessAsUserW, PROCESS_INFORMATION,
    STARTUPINFOW,
};
use windows::Win32::UI::Shell::{FOLDERID_Documents, KF_FLAG_DONT_VERIFY, SHGetKnownFolderPath};
use windows::core::{PCWSTR, PWSTR};

struct Handle(HANDLE);

impl Drop for Handle {
    fn drop(&mut self) {
        if !self.0.is_invalid() {
            // SAFETY: a handle from a successful call, closed once.
            let _ = unsafe { CloseHandle(self.0) };
        }
    }
}

/// The session at the physical console, if any.
pub fn active_console_session() -> Option<u32> {
    // SAFETY: no arguments.
    let id = unsafe { WTSGetActiveConsoleSessionId() };
    (id != u32::MAX).then_some(id)
}

/// The session `pid` runs in; `None` if the process is gone.
pub fn process_session(pid: u32) -> Option<u32> {
    let mut session = 0u32;
    // SAFETY: `session` is a valid out-pointer for the duration of the call.
    unsafe { ProcessIdToSessionId(pid, &mut session) }.ok()?;
    Some(session)
}

/// The user logged in to `session`, if any.
pub fn session_user(session: u32) -> Option<String> {
    let mut buf = PWSTR::null();
    let mut bytes = 0u32;
    // SAFETY: out-pointers are valid; the buffer is freed with WTSFreeMemory below.
    unsafe {
        WTSQuerySessionInformationW(
            Some(WTS_CURRENT_SERVER_HANDLE),
            session,
            WTSUserName,
            &mut buf,
            &mut bytes,
        )
    }
    .ok()?;
    if buf.is_null() {
        return None;
    }
    // SAFETY: on success `buf` is a NUL-terminated wide string owned by WTS.
    let name = unsafe { buf.to_string() }.ok();
    // SAFETY: frees the buffer allocated by WTSQuerySessionInformationW.
    unsafe { WTSFreeMemory(buf.0.cast()) };
    name.filter(|n| !n.is_empty())
}

fn wide(s: &str) -> Vec<u16> {
    std::ffi::OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

fn user_token(session: u32) -> windows::core::Result<Handle> {
    let mut token = HANDLE::default();
    // SAFETY: needs SeTcbPrivilege (LocalSystem); `token` is a valid out-pointer.
    unsafe { WTSQueryUserToken(session, &mut token)? };
    Ok(Handle(token))
}

/// The Documents folder of the user of `session` (wherever they moved it).
pub fn documents(session: u32) -> windows::core::Result<String> {
    let token = user_token(session)?;
    // SAFETY: a live token; the returned string is freed below.
    let p =
        unsafe { SHGetKnownFolderPath(&FOLDERID_Documents, KF_FLAG_DONT_VERIFY, Some(token.0))? };
    // SAFETY: on success `p` is a NUL-terminated wide string.
    let path = unsafe { p.to_string() };
    // SAFETY: allocated by SHGetKnownFolderPath, freed once.
    unsafe { CoTaskMemFree(Some(p.0.cast_const().cast())) };
    path.map_err(|_| windows::core::Error::from(windows::Win32::Foundation::ERROR_INVALID_NAME))
}

/// Back to the service's own rights, also when the closure panics.
struct Reverted;

impl Drop for Reverted {
    fn drop(&mut self) {
        // SAFETY: no arguments; ends the impersonation of this thread.
        if let Err(e) = unsafe { RevertToSelf() } {
            // The thread goes back to a pool: it must not keep a student's
            // identity. The service manager starts the agent again.
            tracing::error!("cannot end the impersonation: {e}");
            std::process::abort();
        }
    }
}

/// Runs `f` on this thread with the rights of the user of `session`.
pub fn as_session_user(session: u32, f: &mut dyn FnMut()) -> windows::core::Result<()> {
    let token = user_token(session)?;
    // SAFETY: a live token of a logged-in user; undone by `Reverted`.
    unsafe { ImpersonateLoggedOnUser(token.0)? };
    let _back = Reverted;
    f();
    Ok(())
}

/// Starts `command_line` as the user of `session` on `winsta0\default`; its PID.
pub fn spawn_as_session_user(session: u32, command_line: &str) -> windows::core::Result<u32> {
    let user_token = user_token(session)?;
    let mut primary = HANDLE::default();
    // SAFETY: duplicates a live token into a primary token.
    unsafe {
        DuplicateTokenEx(
            user_token.0,
            TOKEN_ALL_ACCESS,
            None,
            SecurityImpersonation,
            TokenPrimary,
            &mut primary,
        )?
    };
    let primary = Handle(primary);
    let mut env: *mut core::ffi::c_void = std::ptr::null_mut();
    // SAFETY: `env` receives a block freed with DestroyEnvironmentBlock below.
    unsafe { CreateEnvironmentBlock(&mut env, Some(primary.0), false)? };
    let mut desktop = wide(r"winsta0\default");
    let mut cmd = wide(command_line);
    let si = STARTUPINFOW {
        cb: u32::try_from(std::mem::size_of::<STARTUPINFOW>()).unwrap_or(0),
        lpDesktop: PWSTR(desktop.as_mut_ptr()),
        ..Default::default()
    };
    let mut pi = PROCESS_INFORMATION::default();
    // SAFETY: all buffers live until the call returns; `cmd` is mutable as required.
    let r = unsafe {
        CreateProcessAsUserW(
            Some(primary.0),
            PCWSTR::null(),
            Some(PWSTR(cmd.as_mut_ptr())),
            None,
            None,
            false,
            CREATE_UNICODE_ENVIRONMENT | CREATE_NO_WINDOW,
            Some(env.cast_const()),
            PCWSTR::null(),
            &si,
            &mut pi,
        )
    };
    // SAFETY: the block came from CreateEnvironmentBlock.
    let _ = unsafe { DestroyEnvironmentBlock(env) };
    r?;
    let pid = pi.dwProcessId;
    drop(Handle(pi.hThread));
    drop(Handle(pi.hProcess));
    Ok(pid)
}
