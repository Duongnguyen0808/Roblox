# Godot adapter

Find project.godot and verify the major and minor version, input actions, main scene, autoloads and renderer. For a reused scene, identify the owning .tscn, inherited overrides, external resources and runtime-spawned children. Preserve tracked UID files. Keep generated .godot data out of source edits.

Prefer a small isolated scene to test the affected node. Use Control anchors and containers for layouts. Check whether a parent container overrides child sizing. Follow the existing event and signal lifecycle. Test re-entry to detect duplicate subscriptions. Use physics processing for physics-driven decisions and delta-based motion where the API expects it. Verify input actions and jump release at several frame rates. Check the remote tree while running, then reload the scene from disk.

Confirm the exact engine and export preset before invoking a build. Use a headless test only if the project supplies a supported path. A headless result cannot establish visual quality.

References: https://docs.godotengine.org/en/stable/tutorials/scripting/scene_tree.html and https://github.com/godotengine/godot-demo-projects
