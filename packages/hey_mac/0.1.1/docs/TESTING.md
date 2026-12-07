# Testing

Run `bin/check` to validate `hey-package.json`, `VERSION`, `specs/manifest_spec.hey`, header lockstep with `../hey_native/native/hey_native_host.h`, the native AppKit conformance harness (`tools/conformance/main.m` executing `hey_native/conformance/host_abi.json` + sidebar/breadcrumb/layout/clipboard/security checks), and building a real Mach-O `.app` bundle via `tools/hey-mac-app.sh`.
