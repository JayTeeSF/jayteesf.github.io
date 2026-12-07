# Roadmap

`hey_native` is delivered in 11 ordered milestones (`010`–`110`), tracked in `cagents` (`projects/hey_native`) and documented in `docs/RUNBOOK.md`:

1. `010` — Core elements (`element.hey`), style tokens & breakpoints (`style.hey`), `conformance/elements.json`, `bin/check`
2. `020` — Keyed reconciler (`reconciler.hey`), unidirectional state/effects (`state.hey`), typed events (`events.hey`)
3. `030` — Deterministic Flexbox layout engine (`layout.hey`)
4. `040` — `NavigationShell` (adaptive tabs / collapsible LHS sidebar + pinned footer), `NavigationStack` + clickable `BreadcrumbBar` (`navigation.hey`)
5. `050` — Typed Native Modules (`modules.hey`), `hey_native_host_v1` C ABI (`native/hey_native_host.h`), wire codec (`host_codec.hey`), pure-Hey `TestHost` (`test_host.hey`)
6. `060` — `hey_mobile` level-3 compatibility bridge (`mobile_bridge.hey`)
7. `070`–`100` — Host adapter integrations in `hey_windows`, `hey_ios`, `hey_android`, and private `hey_mac`
8. `110` — End-to-end My Queue pilot across Windows, iOS/iPadOS, Android, and macOS
