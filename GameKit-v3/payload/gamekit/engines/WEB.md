# Browser game adapter

Identify the actual runtime, renderer, browser targets, package manager, lockfile, bundler and test scripts. Preserve the project's engine and animation loop. Check the CSS viewport against canvas backing dimensions and pointer coordinates. Test device pixel ratio, touch, resize, changing orientation and tiny windows. Keep a single owner for each input subscription and frame loop.

For a game driven by requestAnimationFrame, derive elapsed time from timestamps. A hidden tab can suspend animation. Reset or constrain catch-up on resume according to the simulation design. Keep fixed simulation steps separate from rendering where needed. Test 60 Hz, high refresh and a hidden tab transition. Verify pointer capture release, focus return, audio after a user gesture and low-power rendering.

Use a local build with disposable data. Observe console and network failures during a real interaction. Check both the development path and production asset base before attributing missing images to the renderer.

Reference: https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame
