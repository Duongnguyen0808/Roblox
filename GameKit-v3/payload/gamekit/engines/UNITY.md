# Unity adapter

Confirm the Editor version in ProjectSettings/ProjectVersion.txt, installed packages in Packages/manifest.json and the lockfile where present. Inspect an existing scene and the project's renderer, input system, UI technology and target build profile. Resolve package versions against the installed Editor documentation.

Keep asset and .meta file together. Preserve GUIDs. Use the editor to move assets where possible. Determine whether a change belongs to a prefab, variant or scene instance. A shared material can change many scenes. Avoid bulk reserialization. Leave generated Library and Temp artifacts alone.

For a UI issue, test its active Canvas scale or UI Toolkit panel settings, safe area, focus and pointer behavior in the chosen scene. For movement, identify the physics step and interpolation owner. For a gameplay rule, run existing Edit Mode tests when suitable and Play Mode tests for scene interactions. Use a development player on the target device for profiling. Check the exact set of changed prefab overrides and asset dependencies before delivering. Record any editor-only work still unsaved.

Reference: https://docs.unity3d.com/6000.0/Documentation/Manual/AssetMetadata.html
