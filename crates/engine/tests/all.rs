#[path = "adapter_chaos_live.rs"]
mod adapter_chaos_live;
#[path = "agent_commands.rs"]
mod agent_commands;
#[path = "agent_lifecycle.rs"]
mod agent_lifecycle;
#[path = "auth.rs"]
mod auth;
#[path = "big_remote_chats.rs"]
mod big_remote_chats;
#[path = "born_chat2_race.rs"]
mod born_chat2_race;
#[path = "cloud_attachments.rs"]
mod cloud_attachments;
#[path = "cloud_rpc.rs"]
mod cloud_rpc;
#[path = "cloud_side_chats.rs"]
mod cloud_side_chats;
#[path = "cloud_sleep_quiesce.rs"]
mod cloud_sleep_quiesce;
#[path = "codex_catalog.rs"]
mod codex_catalog;
#[path = "codex_login_resolution.rs"]
mod codex_login_resolution;
#[path = "create_chat_reply.rs"]
mod create_chat_reply;
#[path = "cursor_live.rs"]
mod cursor_live;
#[path = "delegation.rs"]
mod delegation;
#[path = "delete_ends_run.rs"]
mod delete_ends_run;
#[path = "device_routing.rs"]
mod device_routing;
#[path = "diff_sync_churn.rs"]
mod diff_sync_churn;
#[path = "e2e.rs"]
mod e2e;
#[path = "launch_agents.rs"]
mod launch_agents;
#[path = "local_import.rs"]
mod local_import;
#[path = "message_queue.rs"]
mod message_queue;
#[path = "plugin_services.rs"]
mod plugin_services;
#[path = "previews.rs"]
mod previews;
#[path = "project_action_commands.rs"]
mod project_action_commands;
#[path = "projectless.rs"]
mod projectless;
#[path = "provider_switch.rs"]
mod provider_switch;
#[path = "provider_switch_live.rs"]
mod provider_switch_live;
#[path = "queue_attachments.rs"]
mod queue_attachments;
#[path = "queue_order_live.rs"]
mod queue_order_live;
#[path = "queued_attachments.rs"]
mod queued_attachments;
#[path = "registry_writes_live.rs"]
mod registry_writes_live;
#[path = "relay_delivery.rs"]
mod relay_delivery;
#[path = "restart_hook.rs"]
mod restart_hook;
#[path = "restart_resume.rs"]
mod restart_resume;
#[path = "rich_composer_delivery.rs"]
mod rich_composer_delivery;
#[path = "run_recovery.rs"]
mod run_recovery;
#[path = "runtime_survival.rs"]
mod runtime_survival;
#[path = "session_publication.rs"]
mod session_publication;
#[path = "side_chats.rs"]
mod side_chats;
#[path = "steer_now.rs"]
mod steer_now;
#[path = "steer_now_live.rs"]
mod steer_now_live;
#[path = "steer_tool_live.rs"]
mod steer_tool_live;
#[path = "steering_live.rs"]
mod steering_live;
#[path = "sync_resources.rs"]
mod sync_resources;
#[path = "terminal_link_p2p.rs"]
mod terminal_link_p2p;
#[path = "terminal_query_order.rs"]
mod terminal_query_order;
#[path = "transcript_salvage.rs"]
mod transcript_salvage;
#[path = "unarchive_on_send.rs"]
mod unarchive_on_send;
#[path = "voice_runtime.rs"]
mod voice_runtime;
#[path = "warm_start.rs"]
mod warm_start;
#[path = "workspace_files.rs"]
mod workspace_files;
#[path = "workspace_sync.rs"]
mod workspace_sync;
#[path = "worktree_on_run.rs"]
mod worktree_on_run;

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
