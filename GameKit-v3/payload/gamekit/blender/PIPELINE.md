# Background Blender workflow

Use the Blender application with its bundled Python. A normal Python installation cannot be assumed to contain bpy. No Blender MCP add-on is needed. Run reviewed local scripts with a separate background process in a disposable output directory. Never run arbitrary downloaded Python or open untrusted .blend files with auto-execution enabled.

## Windows

From the installed project root, use PowerShell. If operating in the extracted distribution, first enter payload. The batch file finds BLENDER_EXE, then blender.exe on PATH, then the usual Program Files location. If needed set the variable for the current terminal to the actual executable path.

~~~powershell
.\gamekit\blender\RunBlender.cmd check
.\gamekit\blender\RunBlender.cmd build
~~~

Each build creates a new subfolder of gamekit/.local and leaves prior results alone. The check loads bpy and the glTF exporter. The build produces a static sample with an embedded atlas and a fresh import audit. To create a different model, make a task-specific generator and separate output folder. A successful stall build alone does not satisfy a request to make another asset.

## Direct commands

Use an actual executable path and an empty output folder. The following also work with Blender on PATH under Linux or macOS.

~~~sh
blender --background --factory-startup --python-exit-code 1 --python gamekit/blender/build.py -- gamekit/.local/trial-01
blender --background --factory-startup --python-exit-code 1 --python gamekit/blender/verify.py -- gamekit/.local/trial-01/HarborStall.glb
~~~

## Production checklist

- Inventory the reference, ownership, footprint, gameplay camera and interaction region. Choose one silhouette and a material palette. Preserve the original. Never overwrite another artist's source.
- Keep a reusable generator or editable .blend. For this example, build.py is the parametric source, the .blend stores the resulting mesh, and only the selected mesh enters the GLB. The scene also contains preview lights and a floor. Export the selected object only when re-exporting by hand.
- Prefer a self-contained GLB for static props. FBX is an alternative for a pipeline already tested with rigs. Check axis, transforms, UVs, texture packing and the correct import unit. Bake procedural shader details to supported textures where necessary. Test rigs, weights and animation clips separately.
- Render front and three-quarter views, inspect at gameplay scale and revise visible flaws before delivery. Compare with an existing asset when available. The sample uses a single painted color atlas and constant roughness. It is not a full normal/roughness/metalness texture set. Add those maps only when they materially improve the target view.
- Run verify.py in a fresh process on a new GLB. It checks header, local embedding, preview exclusions, UVs, finite coordinates and per-mesh static triangle count. HarborStall has additional sample assertions. This lightweight checker does not validate manifold topology, all glTF features, avatar rules, rights, collisions or performance.
- Inspect the live connection and actual permissions before integration. For a published test game, authorized Studio MCP Open Cloud asset upload can use a user-approved folder and scope. Verify current tool support and authorization first. Do not change permissions, bypass folder restrictions, publish or spend on your own. If no applicable upload capability exists, leave the ready GLB and give the single manual import step.
- Confirm the correct place, Scale Unit, pivot, texture appearance, anchoring and interaction after import. Inspect on mobile before scaling. A Blender render is local evidence. It cannot establish Studio fidelity or mobile performance. Update the handoff with which steps were actually run.
