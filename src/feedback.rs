//! Remote feedback upload is compiled out in Herdi.
use serde_json::{Value, json};
use std::path::PathBuf;

pub const MAX_IMAGES: usize = 3;

pub fn draft(message: &str, email: &str, images: usize, from: &str, layout: &str) -> Value {
    json!({
        "v": 1,
        "from": if from == "agent" { "agent" } else { "person" },
        "message": message.trim(),
        "email": if email.trim().is_empty() { None } else { Some(email.trim()) },
        "app": {
            "version": env!("CARGO_PKG_VERSION"),
            "os": std::env::consts::OS,
            "arch": std::env::consts::ARCH,
            "channel": "stable",
        },
        "core": { "version": crate::update::core().version.as_deref().map(crate::telemetry::version) },
        "layout": if crate::window::shipped_layouts().contains(&layout) { layout } else { "other" },
        "images": images,
    })
}

pub fn attach(_bytes: &[u8]) -> Result<String, String> {
    Err("Remote feedback upload is compiled out in Herdi.".into())
}

pub fn attach_files(paths: &[PathBuf]) -> Vec<Value> {
    paths.iter().take(MAX_IMAGES).map(|_| json!({ "error": "Remote feedback upload is compiled out in Herdi." })).collect()
}

pub fn clear_shots() {}

pub fn available() -> bool {
    false
}

pub async fn send(_body: Value, _shots: Vec<String>) -> Result<(), String> {
    Err("Remote feedback upload is compiled out in Herdi.".into())
}
