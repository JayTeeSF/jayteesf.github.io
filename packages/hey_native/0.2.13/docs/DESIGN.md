# Design

`hey_native` keeps its pure-Hey declarative UI modules (`element.hey`, `style.hey`, and upcoming reconciler, layout, navigation, native module contracts, and headless `TestHost`), conformance vectors (`conformance/*.json`), and specs (`specs/*_spec.hey`) in this repository.

Platform host adapters (`hey_windows`, `hey_ios`, `hey_android`, and future `hey_mac`) import `hey_native` and implement only the thin `hey_native_host_v1` C ABI.

## Packaging boundary

`bin/package-check` owns package-specific verification (`specs/*_spec.hey`). `bin/check` delegates to `hey_packager` to validate `hey-package.json`, `VERSION`, declared files, required documentation, and `docs/examples/basic.hey`.

See `docs/SPEC.md` for the full v1 architecture specification.
