#[path = "archived_list.rs"]
mod archived_list;
#[path = "chat_drop.rs"]
mod chat_drop;
#[path = "chat_paste.rs"]
mod chat_paste;
#[path = "chat_window.rs"]
mod chat_window;
#[path = "cli.rs"]
mod cli;
#[path = "composer_tray.rs"]
mod composer_tray;
#[path = "design_lint.rs"]
mod design_lint;
#[path = "dictation.rs"]
mod dictation;
#[path = "full_screen_titlebar.rs"]
mod full_screen_titlebar;
#[path = "hover_cards.rs"]
mod hover_cards;
#[path = "leftovers.rs"]
mod leftovers;
#[path = "mention_ellipsis_a11y.rs"]
mod mention_ellipsis_a11y;
#[path = "onboarding_continue_ink.rs"]
mod onboarding_continue_ink;
#[path = "pointer_cursor.rs"]
mod pointer_cursor;
#[path = "scroll_torture.rs"]
mod scroll_torture;
#[path = "sidebar_row_ink.rs"]
mod sidebar_row_ink;
#[path = "streaming_cost.rs"]
mod streaming_cost;
#[path = "streaming_veil_replay.rs"]
mod streaming_veil_replay;
#[path = "submenu_corridor.rs"]
mod submenu_corridor;
#[path = "syntax.rs"]
mod syntax;
#[path = "thought_streaming.rs"]
mod thought_streaming;
#[path = "ui_errors.rs"]
mod ui_errors;
#[path = "v0327_luau_stability.rs"]
mod v0327_luau_stability;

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
