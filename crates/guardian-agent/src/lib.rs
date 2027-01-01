//! Guardian 3.0 agent: enrollment, the server connection, process enforcement,
//! the worker in the user session.

#![forbid(unsafe_code)]

mod agent;
pub mod config;
pub mod conn;
pub mod engine;
pub mod kills;
mod listener;
pub mod local;
pub mod local_whitelist;
pub mod store;
pub mod update;
pub mod worker;
pub mod works;
pub mod works_local;

pub use agent::{
    AGENT_VERSION, AgentError, AgentHandle, AgentOptions, AgentStatus, CAPABILITIES,
    LOCAL_CAPABILITIES, enroll, run, run_command,
};
pub use listener::LocalOptions;
