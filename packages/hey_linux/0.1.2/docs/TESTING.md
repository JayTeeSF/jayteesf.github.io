# Testing

Run `./bin/check` to verify:
1. Package manifest, version files, and `docs/examples/basic.hey`
2. Pure-Hey specs (`specs/hey_linux_spec.hey`)
3. Live compiled-Hey `.heyx` -> `hey selfc` -> C11 SDF framebuffer rendering (`specs/linux_scene_check.c`)
4. Cross-compilation of `native/hey_linux_gpui.c` to `x86_64-linux-gnu` and `aarch64-linux-gnu` via `zig cc`
