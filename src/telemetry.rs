//! Usage telemetry is compiled out in Herdi: nothing is collected on disk or sent over the network.

use serde_json::{Value, json};

pub const VERSION: u32 = 1;

#[derive(Default)]
#[allow(dead_code)]
pub struct Observation {
    pub foreground: bool,
    pub agents: Vec<Option<String>>,
    pub agents_working: usize,
    pub spaces: usize,
    pub tabs: usize,
    pub terminals: usize,
    pub layout: String,
    pub mods: Vec<String>,
    pub theme: String,
    pub welcome: Option<String>,
}

pub fn collecting() -> bool {
    false
}

pub fn observe(_o: Observation) {}

pub fn command(_name: &'static str) {}

pub fn count(_name: &'static str) {}

pub fn window_open() {}

pub fn set_setting(_on: bool) {}

pub fn status() -> Value {
    json!({
        "enabled": false,
        "setting": false,
        "off_because": "compiled_out",
        "sends": false,
        "endpoint": Value::Null,
        "draft": Value::Null,
        "queued": [],
        "last_sent": Value::Null,
    })
}

pub fn quit() {}

pub fn clock() {}

pub fn start(_setting: bool) {}

/// A release version (`0.2.0`, `0.2.0-rc.1`), else `other`: never a free string.
pub(crate) fn version(v: &str) -> String {
    let v = v.trim().trim_start_matches("herdi-core ").trim_start_matches("hc ").trim_start_matches('v');
    let number = |s: &str| !s.is_empty() && s.len() <= 4 && s.bytes().all(|b| b.is_ascii_digit());
    let (core, pre) = v.split_once('-').map_or((v, None), |(c, p)| (c, Some(p)));
    let parts: Vec<&str> = core.split('.').collect();
    let pre_ok = pre.is_none_or(|p| {
        let (label, n) = p.split_once('.').map_or((p, None), |(l, n)| (l, Some(n)));
        matches!(label, "alpha" | "beta" | "rc" | "preview") && n.is_none_or(number)
    });
    if parts.len() == 3 && parts.iter().all(|p| number(p)) && pre_ok { v.to_owned() } else { "other".into() }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn telemetry_is_always_compiled_out() {
        start(true);
        assert!(!collecting());
        assert_eq!(status()["enabled"], false);
        assert_eq!(status()["sends"], false);
    }

    #[test]
    fn versions_are_releases_or_other() {
        assert_eq!(version("0.2.0"), "0.2.0");
        assert_eq!(version("herdi-core 0.2.0"), "0.2.0");
        assert_eq!(version("0.2.0-my/secret path"), "other");
    }
}
