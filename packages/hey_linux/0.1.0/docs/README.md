# hey_linux 0.1.0

Zero-Rust Linux desktop GPU Scene host for `hey_native`.

- Consumes `hey_native`'s flat `hey-gpu-scene-v1` draw list (`CLIP_PUSH`/`CLIP_POP`, `QUAD`, `TEXT_RUN`, `IMAGE`, `PATH`).
- Accepts `.heyx`, `.gpux`, and `.hey` apps directly via `tools/hey-linux-app.sh`.
- Cross-compiles cleanly to `x86_64-linux-gnu` and `aarch64-linux-gnu` via `zig cc` with zero Rust and zero JS engine.
