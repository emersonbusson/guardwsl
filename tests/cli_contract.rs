use guardwsl::cleanup::{CleanupAction, CleanupActionOutcome, CleanupKind};
use serde_json::Value;

#[test]
fn published_action_matches_the_cli_and_accepts_older_records() {
    let documented: Value = serde_json::from_str(include_str!(
        "../Documentation/ABI/fixtures/javascript-cache.json"
    ))
    .unwrap();
    let action: CleanupAction = serde_json::from_value(documented.clone()).unwrap();
    assert_eq!(action.kind, CleanupKind::JavaScriptCache);
    assert_eq!(action.outcome, CleanupActionOutcome::WouldRemove);
    assert_eq!(serde_json::to_value(&action).unwrap(), documented);
    let mut legacy = documented;
    legacy["kind"] = "java_script_cache".into();
    assert_eq!(
        serde_json::from_value::<CleanupAction>(legacy).unwrap(),
        action
    );
}
