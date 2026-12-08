# hey_native 0.2.12

React-Native-aligned cross-platform native UI framework for Hey: ergonomic `UI.*` builders, React-like `.heyx` syntax transpiler (`heyx.hey` + `tools/heyx.hey` + `bin/heyx`), live compiled-Hey `HeyNativeApp` + `Effect.*` runtime, keyed reconciler, Flexbox layout engine, adaptive navigation/breadcrumbs/sidebar, and direct compiled-Hey native bridge (`native/hey_native_bridge.h`) with zero C11 vtables and zero JS engine.

## Package controls

```sh
bin/check
bin/package-check
bin/heyx examples/queue_feed.heyx --check
```

## Documentation

- `GETTING_STARTED.md` — Install, write an app, run tests, and build native binaries for macOS, Windows, iOS, and Android
- `HEYX.md` — React-like `.heyx` syntax reference, transpiler CLI (`bin/heyx`), and examples
- `SPEC.md`, `DESIGN.md`, `TESTING.md`, `WINDOWS_REDESIGN.md`, `RUNBOOK.md`
