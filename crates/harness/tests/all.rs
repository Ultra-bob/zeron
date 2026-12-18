#[path = "acp.rs"]
mod acp;
#[path = "acp_tool_fixture.rs"]
mod acp_tool_fixture;
#[path = "claude.rs"]
mod claude;
#[path = "codex.rs"]
mod codex;
#[path = "codex_availability.rs"]
mod codex_availability;
#[path = "cursor.rs"]
mod cursor;
#[path = "cursor_shim.rs"]
mod cursor_shim;
#[path = "muse.rs"]
mod muse;
#[path = "muse_account_live.rs"]
mod muse_account_live;
#[path = "opencode.rs"]
mod opencode;
#[path = "pi_live.rs"]
mod pi_live;
#[path = "pi_rpc.rs"]
mod pi_rpc;
#[path = "real_acp_lifecycle.rs"]
mod real_acp_lifecycle;
#[path = "real_quiet_survey.rs"]
mod real_quiet_survey;

#[test]
fn every_test_file_is_built() {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let manifest = std::fs::read_to_string(dir.join("Cargo.toml")).unwrap();
    let bundle = include_str!("all.rs");
    let mut missing = Vec::new();
    for entry in std::fs::read_dir(dir.join("tests")).unwrap() {
        let entry = entry.unwrap();
        let name = entry.file_name().into_string().unwrap();
        let path = if entry.path().is_dir() {
            if !entry.path().join("main.rs").exists() {
                continue;
            }
            format!("tests/{name}/main.rs")
        } else if name.ends_with(".rs") && name != "all.rs" {
            if bundle.contains(&format!("#[path = \"{name}\"]")) {
                continue;
            }
            format!("tests/{name}")
        } else {
            continue;
        };
        if !manifest.contains(&format!("path = \"{path}\"")) {
            missing.push(path);
        }
    }
    assert!(
        missing.is_empty(),
        "autotests is off, so these test files are never built: add each to tests/all.rs, or give it its own [[test]] in Cargo.toml if it changes environment variables, the current directory or other process-wide state (its tests then fail only when bundled): {missing:?}"
    );
}
