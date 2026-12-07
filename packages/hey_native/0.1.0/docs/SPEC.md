# `hey_native` Architecture Specification (`v1`)

> **One declarative native UI core in Hey, imported by `hey_ios`, `hey_android`, `hey_windows`, and `hey_mac`.**

## 1. Design Goals & React Native Alignment

`hey_native` adopts the architectural ideas that made React Native (especially its New Architecture: **Fabric**, **Yoga**, and **TurboModules**) successful, while replacing JavaScript/Hermes with **compiled Hey** running directly via LLVM:

| React Native Concept | `hey_native` Equivalent | Why It Fits Hey |
|---|---|---|
| JSX / Virtual Element Tree | Pure Hey element builders (`Ui.view`, `Ui.text`, `Ui.pressable`, ...) | Ordinary Hey maps/lists; no macro or transpiler magic needed. |
| React Reconciler / Fiber | `HeyNativeReconciler` (`reconciler.hey`) | Keyed diffing produces minimal, deterministic UI mutation batches. |
| Shadow Tree + Yoga Flexbox | `HeyNativeLayout` (`layout.hey` + optional C fast path) | One deterministic Flexbox layout solver shared across iOS, Android, Windows, macOS. |
| Fabric C++ Renderer / UIManager | `hey_native_host_v1` C ABI (`native/hey_native_host.h`) | Thin, typed native host bridge; zero product knowledge in platform code. |
| TurboModules (typed native APIs) | `HeyNativeModules` (`modules.hey`) | Capability-declared platform APIs (`Storage`, `Http`, `Share`, `Audio`, `Speech`, `Clipboard`, `OpenURL`, `Window`, `DeviceMetrics`) with headless test doubles. |
| React Navigation (Stack / Tabs / Drawer) | `HeyNativeNav` (`navigation.hey`) | First-class `NavigationStack`, `BreadcrumbBar`, `TabBar`, `CollapsibleSidebar` (desktop/tablet LHS with pinned footer), and `SplitView`. |
| Platform-Specific Extensions | `Platform.os()`, `Platform.form_factor()`, `Platform.select(...)` | Explicit Phone / Tablet-Duo / Desktop adaptive layouts without breaking portability. |
| WebView Escape Hatch | `<WebView>` leaf primitive (`Ui.web_view`) | Embeds web content only when truly needed (e.g. OAuth, legacy page), never as the whole app shell. |

### Hard Non-Goals
- **No JavaScript runtime** (no V8, Hermes, JSC, or Node).
- **No product logic in `hey_native`** (no My Queue, Recall Coach, or domain endpoints).
- **No platform SDK leakage** (`UIKit`, `AppKit`, `Android`, `Win32/WinUI` types never cross into ordinary Hey values — opaque integer handles only).
- **No arbitrary remote code execution** (UI code is compiled into the app binary; servers send typed data/state or vetted `hey_mobile` bridge descriptions, never executable scripts).

---

## 2. Package Layering & Dependency Graph

```text
               ┌──────────────────────────────────────────────┐
               │        Application (e.g. my_queue)           │
               │   Shared Hey screens, state, styles, nav     │
               └──────────────────────┬───────────────────────┘
                                      │ imports
                                      ▼
               ┌──────────────────────────────────────────────┐
               │             pkg:hey_native                   │
               │  elements · styles · layout (Flexbox)        │
               │  reconciler · state/effects · navigation     │
               │  native-module contracts · C Host ABI header │
               │  TestHost · conformance vectors · bridge     │
               └────┬─────────────┬─────────────┬─────────────┘
                    │             │             │             │
           imports  ▼    imports  ▼    imports  ▼    imports  ▼
             ┌──────────┐  ┌─────────────┐ ┌─────────────┐ ┌─────────┐
             │ hey_ios  │  │ hey_android │ │ hey_windows │ │ hey_mac │
             │ UIKit +  │  │ Android     │ │ Win32/WinUI │ │ AppKit  │
             │ iPadOS   │  │ Views / M3  │ │ + DirectWr. │ │ (future)│
             └──────────┘  └─────────────┘ └─────────────┘ └─────────┘
```

### Module Layout inside `hey_native`

```text
hey_native/
├── main.hey                  # Public facade re-exporting core version & ABI constants
├── element.hey               # Immutable UI element constructors + props/key validation
├── style.hey                 # Style tokens, theme tokens (light/dark/high-contrast), responsive breakpoints
├── layout.hey                # Deterministic Flexbox layout engine (Yoga-compatible subset)
├── reconciler.hey            # Keyed tree diffing -> typed mutation batch (PatchOp list)
├── state.hey                 # Store, unidirectional Reducer, Effect runtime, async request lifecycle
├── navigation.hey            # NavigationStack, BreadcrumbBar, TabBar, CollapsibleSidebar, SplitView, Modal/Sheet
├── events.hey                # Typed UI event dispatch (press, change_text, submit, scroll, nav_pop_to, resize)
├── modules.hey               # Typed Native Module capability contracts + permission/availability model
├── host_codec.hey            # Canonical JSON/binary wire encoder/decoder for hey_native_host_v1 batches
├── mobile_bridge.hey         # Incremental adapter rendering hey_mobile api_screens onto hey_native trees
├── test_host.hey             # Pure-Hey headless TestHost for millisecond unit & journey testing
├── native/
│   ├── hey_native_host.h     # Versioned C Host ABI (v1): mount, apply_batch, dispatch_event, call_module
│   └── hey_native_layout.h   # Optional C ABI mirror for Flexbox fast path
├── conformance/
│   ├── elements.json         # Element validation & prop normalization vectors
│   ├── layout.json           # Flexbox geometry vectors (row/column, wrap, grow/shrink, gap, padding, min/max)
│   ├── reconciler.json       # Keyed diffing, reorder, unmount, subtree patch vectors
│   ├── navigation.json       # Stack push/pop/pop_to(breadcrumb), collapsible LHS sidebar, responsive breakpoints
│   └── host_abi.json         # Patch batch wire encoding/decoding & unknown-op safety vectors
└── specs/
    └── *_spec.hey            # Pure-Hey unit specs + negative mutation controls
```

---

## 3. Core Primitives (`element.hey`)

Every UI node is an immutable Hey map:
```hey
{
  type: 'View',          # Primitive name from the closed v1 registry
  key: 'row-42',         # Optional stable reconciliation key (string)
  props: { ... },        # Typed primitive properties + style + accessibility + event handlers
  children: [ ... ]      # Ordered list of child elements (or empty list)
}
```

### Core v1 Primitive Registry (16 Primitives)

| Category | Primitive | Native Mapping (iOS / Android / Windows / macOS) |
|---|---|---|
| **Layout** | `View` | `UIView` / `ViewGroup` / Win32/WinUI Panel / `NSView` |
| | `SafeAreaView` | Safe-area inset container (no-op padding on desktop windows) |
| | `ScrollView` | `UIScrollView` / `ScrollView` / ScrollViewer / `NSScrollView` |
| **Virtualized Lists** | `FlatList` | `UICollectionView`/`UITableView` / `RecyclerView` / Virtualized ListView / `NSTableView` |
| | `SectionList` | Grouped sectioned virtualized list with sticky/plain section headers |
| **Content** | `Text` | `UILabel` / `TextView` / DirectWrite TextBlock / `NSTextField` (selectable optional) |
| | `Image` | Bounded-memory image view (`resizeMode`: `contain`/`cover`, max decode budget, accessibility label) |
| | `Icon` | Cross-platform semantic icon name (reusing `hey_mobile/icons.hey` vocabulary, never platform-only SF Symbols required) |
| **Controls** | `Pressable` | Interactive button/card surface with `on_press`, `on_long_press`, `disabled`, hover/focus states |
| | `TextInput` | Single-line or multiline input (`value`, `placeholder`, `secure`, `keyboard`, `auto_capitalize`, `speech_input`, `on_change`, `on_submit`) |
| | `Switch` | Native boolean toggle (`value`, `on_change`, `disabled`) |
| | `Picker` | Native dropdown / action sheet / hierarchical tree picker (`options`, `selected`, `multi`, `on_change`) |
| **Navigation & Chrome** | `NavigationShell` | Adaptive top-level container: **Bottom `TabBar` on Phone**, **Collapsible LHS `Sidebar` (sections closed by default, toggleable, auto-open on sub-route, pinned bottom `footer` slot e.g. Account) on Tablet/Duo/Desktop** |
| | `NavigationStack` | Push/pop stack with built-in **`BreadcrumbBar`** (`show_breadcrumbs: true`, each ancestor tappable -> `NAV_POP_TO(index)`) |
| | `SplitView` | Responsive master-detail pane (2-column on wide screens, stacked push on compact screens) |
| | `Modal` | Sheet / dialog overlay (`presentation`: `sheet` / `dialog` / `fullscreen`, `on_dismiss`) |
| **Escape Hatch** | `WebView` | Optional bounded leaf container (`url`, `allowed_origins`, `on_navigate`) for OAuth/embedded web pages ONLY |

### Design Lesson Baked In From Production (`my_queue` 2026-12)
Three hard-won UX lessons are first-class primitives in `hey_native` from day one — never bolted on later:
1. **`BreadcrumbBar` inside `NavigationStack`**: Every non-root pushed screen knows its exact ancestor path (`[{id, title}, ...]`). Tapping any ancestor emits `NAV_POP_TO(depth)` directly to the native navigation controller (no fake pushes that deepen the stack!).
2. **Adaptive `NavigationShell`**:
   - **Compact (`width < 768dp`, Phone):** bottom `TabBar` (3–5 top-level sections) + compact top-bar account button.
   - **Expanded (`width >= 768dp`, iPad / iPhone-Duo / Windows / macOS):** Left-Hand Side (`Sidebar`) with:
     - Top-level sections **collapsed by default** when visiting a top-level route (showing a clean chevron toggle to expand/collapse sub-links).
     - Automatic expansion of a section whenever the active route is a **sub-route** inside that section.
     - Dedicated **`footer`** slot pinned to the bottom of the LHS rail (for `Account` / settings).
3. **One-line Filter Bar + Multi-Filter Sheet**: Composable `View(flexDirection: 'row')` + `Pressable` chip + `Modal(presentation: 'sheet')` means apps never get stuck with 5 stacked rows eating the viewport.

---

## 4. Styling & Flexbox Layout Engine (`style.hey` & `layout.hey`)

### Style Vocabulary (Subset of CSS Flexbox / React Native `StyleSheet`)
- **Flex container:** `flex_direction` (`column` default, `row`), `flex_wrap` (`nowrap`, `wrap`), `justify_content` (`flex_start`, `center`, `flex_end`, `space_between`, `space_around`), `align_items` (`stretch`, `flex_start`, `center`, `flex_end`), `gap`, `row_gap`, `column_gap`
- **Flex item:** `flex_grow`, `flex_shrink`, `flex_basis`, `align_self`
- **Sizing:** `width`, `height`, `min_width`, `max_width`, `min_height`, `max_height`, `aspect_ratio` (numbers in logical `dp`/`pt` or `'auto'` / percentage `'50%'`)
- **Spacing:** `padding`, `padding_h`, `padding_v`, `padding_top/right/bottom/left`, `margin`, `margin_h`, `margin_v`, `margin_top/right/bottom/left`
- **Positioning:** `position` (`relative`, `absolute`), `top`, `right`, `bottom`, `left`
- **Visual:** `background`, `border_color`, `border_width`, `border_radius`, `opacity`, `overflow` (`visible`, `hidden`)
- **Typography (`Text`):** `color`, `font_size`, `font_weight` (`regular`, `medium`, `semibold`, `bold`), `line_height`, `text_align`, `number_of_lines` (0 = unlimited multiline!)
- **Semantic Theme Tokens:** `theme.surface`, `theme.card`, `theme.ink`, `theme.muted`, `theme.accent`, `theme.border`, `theme.danger`, `theme.success` — resolved by the host to system light/dark/high-contrast colors automatically.

### Responsive Breakpoints (`DeviceMetrics`)
Hosts report `{width_dp, height_dp, scale, safe_insets, color_scheme, form_factor, reduced_motion}` on mount and on window resize / rotation:
- `compact`: `width_dp < 600` (Phone portrait)
- `medium`: `600 <= width_dp < 900` (Large phone landscape / Foldable / iPhone-Duo / narrow tablet)
- `expanded`: `width_dp >= 900` (iPad landscape / Windows / macOS desktop)

### Layout Engine Contract (`layout.hey`)
- Pure, deterministic function: `HeyNativeLayout.compute(tree, viewport_w, viewport_h, measure_text_fn) -> {node_id: {x, y, w, h}}`.
- Text measurement uses a host callback (`measure_text(text, style, max_width)`) during layout, and a deterministic monospace/metric stub in `TestHost` so conformance tests never depend on host fonts!
- **Phase 1:** Pure Hey implementation (verified against `conformance/layout.json`, >= 40 vectors including nested row/column, flex grow/shrink, wrap, gap, min/max clamping, absolute overlay, and multiline text wrapping).
- **Phase 2 (optional optimization):** C accelerator (`native/hey_native_layout.c`) proving bit-identical results against the exact same `conformance/layout.json` vectors.

---

## 5. Reconciler, State & Events (`reconciler.hey`, `state.hey`, `events.hey`)

### Unidirectional Loop
```text
Host Event (press / text_change / resize / nav_pop_to / http_done)
       │
       ▼
App Reducer: (state, event) -> {state: next_state, effects: [...]}
       │
       ▼
App Render:  render(next_state, metrics) -> ElementTree
       │
       ▼
Reconciler:  diff(prev_tree, next_tree) -> PatchBatch (minimal ops)
       │
       ▼
Layout:      compute(next_tree, metrics) -> SET_LAYOUT ops appended
       │
       ▼
Host C ABI:  hey_native_apply_batch(host_ctx, patch_batch)
       │
       ▼
Effects:     execute native module calls (Http, Storage, Share, Audio, ...)
             -> results re-enter as Host Events (scoped to request_id & session_gen!)
```

### Reconciler Rules
1. **Stable integer `node_id`** allocated monotonically (`1, 2, 3, ...`, never reused within a mount lifetime).
2. **Keyed child reconciliation** (identical semantics to React):
   - Matching `(type, key)` reuses the existing native view handle and emits `UPDATE_PROPS` (only changed keys!) + `MOVE` if index changed.
   - Changing `type` or missing `key` unmounts the old subtree (`REMOVE`) and creates a fresh one (`CREATE`).
   - Focused `TextInput` preserves native cursor/selection across re-renders when `node_id` is retained and `value` matches the last host-emitted text!
3. **Session & Request Scoping** (learned from `hey_ios` 0.4.21 & `hey_android` 0.4.9):
   - Every async effect (`Http`, `Image`, `Speech`, `Audio`) carries a monotonic `session_gen` and `screen_gen`.
   - On sign-out, account switch, or screen unmount, stale callbacks are dropped deterministically before reaching the reducer.

---

## 6. Host Adapter C ABI (`native/hey_native_host.h` — `hey_native_host_v1`)

Every platform adapter (`hey_ios`, `hey_android`, `hey_windows`, `hey_mac`) implements the SAME minimal C interface (or consumes its canonical JSON wire mirror for out-of-process/bridge mode):

```c
typedef struct hey_native_host_v1 {
  uint32_t abi_version;        /* 1 */
  const char *platform;        /* "ios" | "android" | "windows" | "macos" | "test" */

  /* Apply a single atomic transaction of UI mutations (CREATE/UPDATE/INSERT/REMOVE/LAYOUT/NAV). */
  int (*apply_batch)(void *ctx, const uint8_t *batch_bytes, size_t batch_len);

  /* Measure text bounds for Flexbox layout. */
  void (*measure_text)(void *ctx, const char *utf8, size_t len,
                       float font_size, int font_weight, int max_lines,
                       float max_width, float *out_w, float *out_h);

  /* Invoke a typed Native Module method asynchronously (result returns via dispatch_event). */
  int (*call_module)(void *ctx, uint64_t call_id, const char *module_name,
                     const char *method_name, const uint8_t *args_json, size_t args_len);

  /* Query whether a named capability is present on this host. */
  int (*has_capability)(void *ctx, const char *capability_name);
} hey_native_host_v1;
```

### Patch Operations (`PatchOp` enum)
1. `CREATE(id, type, props)`
2. `UPDATE_PROPS(id, changed_props, removed_keys)`
3. `INSERT_CHILD(parent_id, child_id, index)`
4. `REMOVE_CHILD(parent_id, child_id)`
5. `DESTROY(id)`
6. `SET_LAYOUT(id, x, y, w, h)`
7. `NAV_SET_SHELL(mode, tabs, active_tab, sidebar_state)`
8. `NAV_PUSH(stack_id, screen_id, title, root_node_id, breadcrumbs)`
9. `NAV_POP(stack_id, count)`
10. `NAV_POP_TO(stack_id, depth)`
11. `MODAL_PRESENT(modal_id, presentation, root_node_id)`
12. `MODAL_DISMISS(modal_id)`

### Safety Rules (Inherited from `hey_mobile/docs/RENDERERS.md`)
- Unknown `PatchOp` or unknown `type` is ignored safely (never crashes, never fires a network request).
- Image downloads enforce bounded bytes (`<= 4 MiB`), pixel cap (`<= 40 MP`), and decoded cache memory budget (`<= 48 MiB`).
- Credentials (`Storage.secure_get/set`) stay inside OS secure storage (Keychain / Keystore / Windows DPAPI-Credential Manager) and are never written to plain files or logs.
- `OpenURL` and `WebView` enforce `http://` / `https://` scheme validation and explicit `allowed_origins` on `WebView`.

---

## 7. Typed Native Modules (`modules.hey`)

| Module | Methods | Platform Backing (iOS / Android / Windows / macOS) |
|---|---|---|
| `Storage` | `get`, `set`, `delete`, `secure_get`, `secure_set`, `secure_delete` | UserDefaults+Keychain / SharedPrefs+Keystore / LocalAppData+DPAPI / UserDefaults+Keychain |
| `Http` | `request(method, url, headers, body, timeout_ms, auth_scope)` | `URLSession` / `HttpURLConnection` / `WinHTTP` / `URLSession` |
| `OpenURL` | `open(url)` | `UIApplication.openURL` / `Intent.ACTION_VIEW` / `ShellExecuteW` / `NSWorkspace` |
| `Clipboard` | `get_text`, `set_text` | `UIPasteboard` / `ClipboardManager` / Win32 Clipboard / `NSPasteboard` |
| `Share` | `share(title, text, url, image_url)` | `UIActivityViewController` / `Intent.ACTION_SEND` / Windows Share Contract (`IDataTransferManagerInterop`) / `NSSharingServicePicker` |
| `Audio` | `load`, `play`, `pause`, `seek`, `stop`, `state` | `AVPlayer` + NowPlaying / `MediaPlayer` + MediaSession / Media Foundation / `AVPlayer` |
| `Speech` | `available?`, `start_dictation`, `stop_dictation` | System keyboard / `SFSpeechRecognizer` / `RecognizerIntent` / Windows Speech / Dictation |
| `Window` | `set_title`, `set_min_size`, `metrics` | No-op / WindowInsets / Win32 HWND / `NSWindow` |
| `DeviceMetrics` | `current()` + `on_resize` events | `UITraitCollection` / `Configuration` / WM_SIZE+DPI / `NSWindowDelegate` |

---

## 8. Incremental Migration from `hey_mobile` (`mobile_bridge.hey`)

Existing apps (`my_queue`, `elders_prayer`, `recall_coach`) do NOT need a big-bang rewrite:
1. `mobile_bridge.hey` provides `HeyNativeMobileBridge.render_app(mobile_desc, state)` which lowers any valid `hey_mobile` level-3 description (`list`, `form`, `search`, `audio` screens) directly into `hey_native` elements (`NavigationShell`, `NavigationStack` with `BreadcrumbBar`, `SectionList`, `TextInput`, `Pressable`, `Modal`).
2. Individual screens can opt into **pure `hey_native` components** one screen at a time (e.g. a rich `For You` card grid, custom `FilterBar`, custom `ChatThread` composer, or desktop `SplitView`), sharing the exact same `NavigationShell`, `Storage`, and `Http` session with bridged `hey_mobile` screens!
3. Once all platforms (`hey_ios`, `hey_android`, `hey_windows`, `hey_mac`) adopt `hey_native`, `hey_mobile` becomes a thin compatibility shim over `hey_native`.

---

## 9. Conformance & Verification Discipline

Every feature in `hey_native` must ship with:
1. **Pure-Hey unit specs** running on `TestHost` (no simulator/VM required for core logic).
2. **JSON conformance vectors** under `conformance/*.json` that ALL 4 platform hosts (`hey_ios`, `hey_android`, `hey_windows`, `hey_mac`) must execute and pass identically.
3. **Negative mutation controls** proving each gate actually catches regressions (e.g. broken flex shrink, broken keyed reorder, stale session callback leak, broken breadcrumb pop depth, unescaped/unsafe URL in `OpenURL`/`WebView`).
4. **Canonical `hey_packager` checks** (`bin/check`, `bin/release`) — kept strictly private until Maintainer approves public registry publication.
