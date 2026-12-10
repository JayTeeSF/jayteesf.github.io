# Getting Started with `hey_linux`

1. Write your UI in `.heyx` using `hey_native` (`UI.*` / React-like `<Screen>`, `<Toolbar>`, `<Grid>`, `<Card>`, `<Button>`, etc.).
2. Run `./bin/check` to validate specs and live C11 GPU Scene rendering.
3. Build a standalone Linux ELF binary:
   ```sh
   tools/hey-linux-app.sh --source examples/counter.heyx --name counter --out dist/
   ```
   Or cross-compile from macOS to Linux with `--target x86_64-linux-gnu` or `--target aarch64-linux-gnu` (requires a working `zig` toolchain).
