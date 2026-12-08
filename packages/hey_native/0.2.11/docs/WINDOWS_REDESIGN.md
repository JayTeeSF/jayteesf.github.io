# Redesigning `hey_windows` Around `hey_native`

## 1. What `hey_windows` Is Today (`0.2.6`)

Today, `~/dev/hey_windows` is a thin Win32 shell (`native/host.c`) that opens a single desktop window hosting **Microsoft Edge WebView2** pointed at a live web URL (e.g. `https://queue.jayteesf.com`):
- **Strengths to KEEP:**
  - Cross-builds cleanly on macOS using `mingw-w64` inside a container (`tools/winbox/Dockerfile`) — no Windows machine required to build.
  - Smoke-tests under Wine (`bin/check`) and packages a clean per-user NSIS installer (`MyQueue-Setup-X.Y.Z.exe`), optional Artifact Signing (Jsign), and fingerprinted site publishing (`bin/hey-windows-app`).
  - Proper Windows desktop identity: app icon, per-monitor DPI awareness, UTF-8 code page, long paths, Start Menu entry, and clean Uninstall.
- **Limitations to FIX:**
  - It is still a browser wrapper — every UI screen comes from server HTML/CSS, not shared native Hey app code (`hey_native`).
  - It cannot run offline/bundled native UI, use native Win32/WinUI controls, integrate Windows Credential Manager/DPAPI natively, or share component/navigation code with `hey_ios`, `hey_android`, and `hey_mac`.
  - Under Wine, WebView2 does not exist, so automated CI can only smoke-test window creation — never the actual UI!

## 2. Target Architecture: `hey_windows` as a `hey_native` Host Adapter

After the redesign, `hey_windows` imports `pkg:hey_native` and implements the **`hey_native_host_v1`** C ABI with **real native Windows UI controls** — aligned with how React Native Windows works, without JavaScript/Hermes or Electron:

```text
┌────────────────────────────────────────────────────────────────┐
│                  MyQueue.exe (Windows x64)                     │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Hey App + hey_native Core (compiled native via LLVM     │  │
│  │  once Hey targets Windows COFF/PE; see Dual-Mode below)  │  │
│  │  - Declarative Components, Reconciler, Flexbox Layout    │  │
│  │  - NavigationShell (Collapsible LHS Sidebar + Footer)    │  │
│  │  - NavigationStack + Clickable BreadcrumbBar             │  │
│  └──────────────────────────┬───────────────────────────────┘  │
│                             │ hey_native_host_v1 C ABI         │
│                             ▼                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │            hey_windows Native Host Adapter               │  │
│  │  - Win32 / Direct2D + DirectWrite / Common Controls      │  │
│  │    (Phase 1: cross-compilable via mingw-w64 + testable   │  │
│  │     under Wine! Phase 2: optional WinUI 3 / XAML Islands │  │
│  │     backend on native Windows SDK)                       │  │
│  │  - Native Modules: WinHTTP, DPAPI/CredMan, Clipboard,    │  │
│  │    ShellExecuteW, Media Foundation, Windows Share        │  │
│  │  - Optional WebView2 ONLY for <WebView> leaf elements!   │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```

### Why Win32 + Direct2D/DirectWrite First (and WinUI 3 Second)
This choice is critical for Hey's macOS-first build workflow:
1. **Phase 1 — Pure Win32 + Direct2D/DirectWrite Native Renderer (`mingw-w64`):**
   - Cross-compiles 100% from macOS in `tools/winbox` with ZERO proprietary MSVC/WinUI SDK dependency.
   - Produces a tiny, fast, zero-runtime-dependency `.exe` (< 2 MB, instant cold launch, < 25 MiB RAM).
   - **Actually renders and passes UI tests under Wine!** Unlike WebView2, Win32 controls + GDI/DirectWrite layout geometry and event dispatch can be inspected and asserted automatically on macOS/Linux CI!
   - Renders `hey_native`'s Flexbox-computed boxes directly as crisp native Win32 windows/surfaces:
     - `View` / `ScrollView` / `FlatList` / `SectionList` (custom high-DPI owner-drawn/Direct2D canvas + native scrollbars + virtualized row recycling)
     - `Text` (DirectWrite / ClearType text with exact `measure_text` metrics)
     - `TextInput` (native Win32 `EDIT` / `RichEdit` with full IME, Ctrl+C/V/Z, accessibility UIA, and Windows dictation `Win+H`)
     - `Pressable` / `Switch` / `Picker` (native keyboard focus, hover/active states, Tab navigation, Space/Enter activation)
     - `NavigationShell` (crisp Windows NavigationView-style collapsible LHS sidebar: 3 top-level sections closed by default with chevron toggles, auto-open on sub-routes, `Account` pinned at the foot!)
     - `NavigationStack` (clickable `BreadcrumbBar` above the page title, `Alt+Left` / Mouse Back button pops stack!)
     - `WebView` leaf: lazily loads `WebView2Loader.dll` ONLY if an app actually mounts a `<WebView>` element!
2. **Phase 2 — Optional WinUI 3 / Windows App SDK Backend:**
   - Because `hey_windows` programs against `hey_native_host_v1`, a future WinUI 3 / Mica / Fluent host can plug into the exact same `hey_native_host_v1` ABI without changing a single line of Hey app code!

## 3. Bridging the Windows Hey Toolchain Timing (Dual-Mode Execution)

Today, Hey's native compiler emits COFF objects, while full native Windows runtime linking (`windows-ordinary-toolchain-target` in `projects/hey`) is still finishing. `hey_windows` must NOT be blocked waiting for that:

- **Mode 1 (Immediate — Pre-Runtime Bridge & Conformance Host):**
  - The `hey_windows` native host (`native/win_host.c`) implements `hey_native_host_v1` and can load/execute:
    1. Conformance patch batches (`conformance/host_abi.json`) directly under Wine to prove every primitive, layout box, breadcrumb click, sidebar toggle, and text input event works end-to-end.
    2. Bundled `hey_mobile`/`hey_native` screen descriptions via a lightweight C bridge evaluator (the exact same pattern as `HeyIOSApiHost.m` on iOS!) until native Hey links directly on Windows.
- **Mode 2 (Target — Full Native Hey Runtime Linked In-Process):**
  - As soon as `windows-ordinary-toolchain-target` lands in Hey, `hey_native` + the app's `.hey` files compile via `hey build --target x86_64-windows` into a static library linked directly into `MyQueue.exe` calling `hey_native_host_v1` in-process at native C speed!
- **Backwards Compatibility for Existing `kind: "window"` Apps:**
  - `hey-windows-app.json` keeps `"kind": "window"` working untouched as legacy WebView2 mode, and introduces **`"kind": "native"`** for the new `hey_native`-powered native Windows apps!

## 4. Windows Desktop UX Contract (Aligned with User Requirements)

1. **LHS Collapsible Sidebar:**
   - Starts **collapsed** on top-level tabs (`For You`, `Add`, `Chat`) — only the 3 top-level rows + chevron toggles appear.
   - Clicking a chevron expands/collapses sub-links.
   - Navigating into a sub-route automatically expands its owning section.
   - **`Account`** is pinned at the **bottom** of the LHS rail.
2. **Clickable Breadcrumbs:**
   - Every pushed sub-screen displays a compact clickable breadcrumb trail (`Chat › ron › Thread`, `For You › Everything I saved › Item`) above the title.
   - Clicking any ancestor calls `NAV_POP_TO(depth)` directly.
3. **Desktop Ergonomics:**
   - Full keyboard shortcuts (`Ctrl+K` / `Ctrl+F` search focus, `Alt+Left` back, `Ctrl+R` reload, `Tab`/`Shift+Tab` focus ring).
   - High-DPI per-monitor v2 scaling (`WM_DPICHANGED` updates `DeviceMetrics` and triggers Flexbox re-layout).
   - Native dark/light theme detection (`AppsUseLightTheme` registry key -> `DeviceMetrics.color_scheme`).
   - Existing `bin/hey-windows-app` installer (`MyQueue-Setup-X.Y.Z.exe`), Jsign signing, and `apps-v1.json` publishing stay intact, plus an in-app update check against `apps-v1.json`!
