//! Guardian core: OS-independent, network-independent logic.

#![forbid(unsafe_code)]

pub mod codes;
pub mod enforce;
pub mod feature;
pub mod keys;
pub mod local;
pub mod policy;
pub mod protected;
pub mod random;
pub mod site;
pub mod trusted;
pub mod update;
pub mod whitelist;
pub mod works;
