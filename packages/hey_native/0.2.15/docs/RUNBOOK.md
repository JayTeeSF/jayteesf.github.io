# `hey_native` Builder Runbook & Ordered Todos

Owner: **`hey_native_builder`** (Cagents project: `hey_native`)  
Source repo: **`~/dev/hey_native`** (private GitHub `git@github.com:JayTeeSF/hey_native.git`, branch `main`)  
Sibling adapter repos (consumer/integration targets): `~/dev/hey_windows`, `~/dev/hey_ios`, `~/dev/hey_android`, and eventual `~/dev/hey_mac`.

---

## 0. Operating Rules & Hygiene

1. **Start every session cleanly in Cagents:**
   ```sh
   cd ~/dev/cagents
   export CAGENTS_ACTOR=hey_native_builder
   bin/cagents resume hey_native < /dev/null
   ```
   *(If shared `~/dev/cagents` has unrelated untracked edits from other seats, NEVER stash, reset, or commit them — leave them untouched and commit only `hey_native` paths.)*
2. **Compiler & packager environment:**
   ```sh
   export HEY_ROOT="$HOME/dev/hey-lang-bootstrap-plan"
   export HEY_PACKAGER_ROOT="$HOME/dev/hey_packager"
   ```
   Always use the public `hey` compiler (`$HEY_ROOT/build/hey` or `bin/hey-pin`) and canonical `hey_packager` controls. Never rely on Stage-0 or Python. Hey is preferred; Ruby/C/Obj-C/Java only where platform tooling or native host code strictly requires it.
3. **Git discipline (hard rule):**
   - **Never create merge commits** in `hey_native`, `cagents`, or any sibling repo. Always `git pull --rebase origin main` / `git merge --ff-only`.
   - Imperative commit subjects `<= 60` characters, **no `Co-Authored-By` or attribution trailers**.
   - Stage explicit file paths and push immediately after every verified milestone.
4. **Private boundary:**
   - Keep `JayTeeSF/hey_native` **private**. Do **not** publish to `$HOME/dev/jayteesf.github.io/packages/` unless the Maintainer explicitly approves public release.
5. **Verification-first rule:**
   - No milestone is complete until its unit specs, JSON conformance vectors, and at least one **negative mutation control** pass, the code is committed and pushed, and Cagents task events/status are updated.

---

## 1. Ordered Milestone Plan (Tasks `010` – `110`)

Work strictly in sequence unless a Cagents decision reorders them. Before coding each milestone, read `docs/SPEC.md` and `docs/WINDOWS_REDESIGN.md` for the exact interface contract.

### `010` — `core-elements-and-styles`
**Goal:** Build the immutable UI element tree (`element.hey`), style & semantic theme tokens (`style.hey`), and package check scaffolding (`bin/check`, `specs/`).
- Implement constructors for all 16 core v1 primitives (`View`, `SafeAreaView`, `ScrollView`, `FlatList`, `SectionList`, `Text`, `Image`, `Icon`, `Pressable`, `TextInput`, `Switch`, `Picker`, `NavigationShell`, `NavigationStack`, `SplitView`, `Modal`, `WebView`).
- Implement `HeyNativeElement.validate(tree)` returning deterministic problem diagnostics for invalid types, missing required props, duplicate sibling keys, unsafe `WebView`/`Image` URLs, or unknown event types.
- Implement `HeyNativeStyle` normalization + semantic theme token resolution (`light`, `dark`, `high_contrast`) + responsive breakpoint helpers (`compact < 600`, `medium 600..899`, `expanded >= 900`).
- Ship `conformance/elements.json` (>= 25 positive & negative vectors) + `specs/element_spec.hey` + `bin/check` with `hey_packager` validation.
- **Gate:** `bin/check` passes, including negative controls proving duplicate keys and unsafe `javascript:` URLs are rejected.

### `020` — `keyed-reconciler-and-state`
**Goal:** Build the React-style keyed reconciler (`reconciler.hey`), unidirectional state/reducer/effect loop (`state.hey`), and typed event dispatcher (`events.hey`).
- Implement `HeyNativeReconciler.mount(tree)` and `HeyNativeReconciler.diff(prev_instance, next_tree)` producing minimal `PatchOp` lists (`CREATE`, `UPDATE_PROPS`, `INSERT_CHILD`, `REMOVE_CHILD`, `DESTROY`).
- Guarantee stable `node_id` preservation across keyed reorders and prop updates (critical so `TextInput` focus/cursor is never dropped on re-render!).
- Implement `HeyNativeState` unidirectional runtime: `(state, event) -> {state, effects}` with monotonic `session_gen` and `screen_gen` cancellation so stale async responses from before sign-out or screen pop are deterministically ignored.
- Ship `conformance/reconciler.json` (>= 30 vectors: mount, text change, prop removal, keyed reorder, type swap, subtree unmount, focus-preserving input update, stale-session drop) + `specs/reconciler_spec.hey`.
- **Gate:** `bin/check` passes with negative mutation controls for key-collision bugs and stale-callback leaks.

### `030` — `flexbox-layout-engine`
**Goal:** Build the deterministic cross-platform Flexbox layout engine (`layout.hey`).
- Implement Yoga-compatible Flexbox subset: `flex_direction` (`row`/`column`), `flex_wrap`, `justify_content`, `align_items`, `align_self`, `flex_grow`, `flex_shrink`, `flex_basis`, `gap`/`row_gap`/`column_gap`, `width`/`height`/`min_*`/`max_*`, `padding_*`, `margin_*`, `position: absolute`, and pluggable `measure_text` callback for multiline wrapping (`number_of_lines`).
- Integrate layout pass into reconciler output (`SET_LAYOUT(id, x, y, w, h)` emitted only for nodes whose computed frame changed!).
- Ship `conformance/layout.json` (>= 40 deterministic geometry vectors covering Phone `390x844`, iPad/Duo `834x1194`, Desktop `1100x760`, collapsible sidebar + main split, 1-line filter bar + wrapping chips, multiline cards) + `specs/layout_spec.hey`.
- **Gate:** `bin/check` passes with negative controls proving flex shrink, min-width clamping, and multiline text wrapping failures are caught.

### `040` — `navigation-breadcrumbs-and-sidebar`
**Goal:** Build first-class `NavigationShell`, `NavigationStack`, `BreadcrumbBar`, `SplitView`, and `Modal` (`navigation.hey`).
- **Adaptive `NavigationShell`**:
  - `compact` (`< 768dp`): renders bottom `TabBar` + compact account entry.
  - `medium`/`expanded` (`>= 768dp`): renders collapsible LHS `Sidebar` where top-level sections (`For You`, `Add`, `Chat`) start **closed by default** on top-level routes, toggle open/closed via chevron, **auto-open** when navigating into a sub-route, and pin a dedicated `footer` slot (`Account`) to the bottom!
- **`NavigationStack` + `BreadcrumbBar`**:
  - Maintains an explicit stack of `{screen_id, title, params, key}`.
  - Derives clickable ancestor breadcrumbs automatically; tapping ancestor `k` dispatches `NAV_POP_TO(k)` (never pushes a duplicate screen!).
- Ship `conformance/navigation.json` (>= 25 vectors covering Phone <-> Desktop resize transitions, LHS default-closed / manual-toggle / sub-route-auto-open, bottom-pinned footer, breadcrumb `NAV_POP_TO`, and modal dismiss) + `specs/navigation_spec.hey`.
- **Gate:** `bin/check` passes with negative controls for LHS auto-opening on top-level tabs and breadcrumb pushing instead of popping.

### `050` — `native-modules-and-host-abi`
**Goal:** Define the typed Native Module contracts (`modules.hey`), canonical Host C ABI header (`native/hey_native_host.h`), wire codec (`host_codec.hey`), and headless `TestHost` (`test_host.hey`).
- Define typed request/response schemas and capability names for `Storage`, `Http`, `OpenURL`, `Clipboard`, `Share`, `Audio`, `Speech`, `Window`, and `DeviceMetrics`.
- Enforce strict security boundaries: credential storage is opaque/scoped, `OpenURL` & `WebView` validate schemes/allowed origins, unknown `PatchOp`s are safely ignored, and image bounds (`<= 4 MiB`, `<= 40 MP`, `<= 48 MiB` cache) are declared in the contract.
- Write `native/hey_native_host.h` (`hey_native_host_v1`) and verify it compiles cleanly as strict C11 (`-Wall -Wextra -Werror`) on both clang (macOS) and `x86_64-w64-mingw32-gcc` (Windows cross-compiler).
- Build pure-Hey `TestHost` capable of mounting any `hey_native` app, applying patch batches, simulating taps/text/resizes/breadcrumb clicks, and asserting on rendered tree + layout boxes + module calls in milliseconds.
- Ship `conformance/host_abi.json` + `specs/host_abi_spec.hey` + `specs/test_host_spec.hey`.
- **Gate:** `bin/check` passes C11 header compile check + full `TestHost` round-trip specs + negative security controls.

### `060` — `hey-mobile-compatibility-bridge`
**Goal:** Build `mobile_bridge.hey` so existing `hey_mobile` (`api_screens` level 3) apps render cleanly onto `hey_native` trees without rewriting every screen at once.
- Map `hey_mobile` `list`, `form`, `search`, and `audio` screens, `tabs`, `header` (`title`, `subtitle`, `image`, `image_open_url`), `sections`, `actions`, `row_actions`, `choose` / `choose_many` sheets, and `session` checks onto `hey_native` elements + `NavigationShell` + `NavigationStack` (with automatic `BreadcrumbBar`!).
- Preserve all `hey_mobile` security invariants (unknown action never sends HTTP request, unknown screen hidden, `session_gen` cancellation).
- Prove the bridge against `hey_mobile`'s own conformance vectors (`conformance/values.json`, `conformance/level3.json`) inside `TestHost`!
- **Gate:** `specs/mobile_bridge_spec.hey` passes 100% of bridged `hey_mobile` vectors plus negative unknown-action safety checks.

### `070` — `windows-native-host-redesign`
**Goal:** Redesign `~/dev/hey_windows` to import `pkg:hey_native` and implement a real native Windows `hey_native_host_v1` host (`kind: "native"`) while keeping legacy `kind: "window"` intact.
- Implement `native/win_host.c` (Win32 + Direct2D/DirectWrite + native `EDIT`/scrollbars + `WinHTTP` + DPAPI/Credential Manager + Clipboard + `ShellExecuteW` + optional lazy `WebView2` for `<WebView>` leaf only).
- Cross-compile via `mingw-w64` in `tools/winbox/Dockerfile` with zero Windows build host needed.
- Execute `hey_native`'s `conformance/host_abi.json`, `conformance/layout.json`, and `conformance/navigation.json` directly against the compiled Windows `.exe` under Wine (verifying real Win32 window geometry, LHS collapsible sidebar, bottom-pinned Account, breadcrumb `NAV_POP_TO`, and text input events!).
- Wire `bin/hey-windows-app init|check|publish` to support `"kind": "native"` with per-user NSIS installer, Jsign signing, and `apps-v1.json` update check.
- **Gate:** `hey_windows` `bin/check` passes end-to-end under Wine + real-PC verification checklist documented in `hey_windows/docs/TESTING.md`.

### `080` — `ios-adapter-integration`
**Goal:** Add a `hey_native_host_v1` UIKit adapter inside `~/dev/hey_ios` (importing `pkg:hey_native`) so iOS & iPadOS gain native Flexbox layout, real clickable `BreadcrumbBar` (`NAV_POP_TO` on `UINavigationController`), and collapsible iPadOS LHS `Sidebar` with bottom-pinned `Account`.
- Map all 16 core primitives to UIKit controls (`UIView`, `UILabel`, `UICollectionView`, `UITextField`/`UITextView`, `UISwitch`, `UISplitViewController`, `UINavigationController`).
- Keep existing `HeyIOSApiHost` working in parallel during migration; share Keychain, picture memory budgets (`4 MiB` / `40 MP` / `48 MiB`), Associated Domains, Share Extension, and CarPlay contracts.
- **Gate:** iOS Simulator conformance suite passes all `hey_native/conformance/*.json` vectors + negative controls (`stale_session`, `breadcrumb_pop`, `input_focus_preserved`, `image_budget`).

### `090` — `android-adapter-integration`
**Goal:** Add a `hey_native_host_v1` Android Views/Material 3 adapter inside `~/dev/hey_android` (importing `pkg:hey_native`) using the existing Gradle-free NDK r28 + JNI build lane.
- Map all 16 core primitives to Android Views (`ViewGroup`, `TextView`, `RecyclerView`, `EditText`, `SwitchMaterial`, `BottomNavigationView` / tablet `NavigationRailView` + collapsible drawer, `BreadcrumbBar`).
- Reuse existing Android boundary security guarantees (parsed host/port media auth, bounded byte-range reads, Keystore, Android Auto, voice search).
- **Gate:** Android API 36 emulator conformance suite passes all `hey_native/conformance/*.json` vectors + negative boundary controls.

### `100` — `macos-adapter-scaffold`
**Goal:** Scaffold private `JayTeeSF/hey_mac` (`~/dev/hey_mac`) importing `pkg:hey_native` with an AppKit `hey_native_host_v1` adapter (`NSWindow`, `NSSplitViewController`, collapsible LHS `NSOutlineView`/`Sidebar` with pinned bottom footer, `BreadcrumbBar`, `NSTextField`, `NSURLSession`, macOS Keychain, native menu bar + keyboard shortcuts).
- **Gate:** macOS native test harness executes `hey_native/conformance/*.json` against the AppKit host and passes all geometry, navigation, and event assertions.

### `110` — `my-queue-pilot-migration`
**Goal:** Prove the entire `hey_native` stack end-to-end on a real flagship app (**My Queue**):
- Render My Queue's `For You` (1-line filter bar + multi-filter sheet), `Add`, `Chat` (`share_thread` with 1-line "who shared first" header + `Open with` multi-service links + clickable breadcrumbs), and desktop/iPad collapsible LHS sidebar with bottom-pinned `Account` from ONE shared `hey_native` codebase across:
  - **Windows** (`hey_windows` native `.exe`, replacing the WebView2-only shell)
  - **iOS / iPadOS** (`hey_ios` TestFlight build)
  - **Android** (`hey_android` APK)
  - **macOS** (`hey_mac` `.app`)
- **Gate:** Side-by-side verification receipts across all platforms + zero regressions in My Queue's existing `bin/check-*` gates.
