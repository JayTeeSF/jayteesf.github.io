# Reimplementing My Queue Non-Web Clients with `hey_native` (`queue_runner` Guide)

This guide shows **`queue_runner`** (and the `my_queue` team) how to build and ship **all four non-web My Queue clients** — **Windows (`hey_windows`)**, **macOS (`hey_mac`)**, **iOS / iPadOS (`hey_ios`)**, and **Android (`hey_android`)** — from **one shared Hey codebase** using `hey_native`, with zero JavaScript engine, zero WebView2 on startup, and zero regressions to existing `hey_mobile` (`0.3.7`) server-served descriptions.

---

## 1. Architecture Overview

```
my_queue_2 (shared Hey UI + existing mobile/queue_app.hey)
       │
       ├── Incremental path: HeyNativeMobileBridge (mobile_bridge.hey)
       │     lowers ALL 106 real level-3 hey_mobile screens directly
       │     onto HeyNativeElement + NavigationShell + BreadcrumbBar
       │
       └── Native component path: hey_native (element, style, layout,
             reconciler, state, navigation, modules, host_codec, test_host)
                               │
                     hey_native_host_v1 (C11 ABI / canonical JSON wire batch)
                               │
       ┌───────────────────────┼───────────────────────┬───────────────────────┐
       ▼                       ▼                       ▼                       ▼
  hey_windows               hey_mac                 hey_ios               hey_android
  (kind: "native")      (AppKit host)            (UIKit host)        (Android Views/M3)
  Win32 + GDI + EDIT    NSWindow + Sidebar      UINavigationController  Android 16 16KB
  WinHTTP + DPAPI       Keychain + NSURLSession + BreadcrumbBar + iPad  signed APK
  NSIS Setup .exe       Mach-O .app bundle      Sidebar + Keychain      (Gradle-free)
```

---

## 2. Two-Step Zero-Regression Migration Path for `queue_runner`

### Step A — Immediate Bridge (Zero Rewrite of `mobile/queue_app.hey`)
Your existing `mobile/queue_app.hey` (`bin/describe-app --platform ios|android --level 3`, 106 screens) ALREADY validates and lowers 100% cleanly through `HeyNativeMobileBridge`:

```hey
import 'stdlib:Files'
import '../hey_native/mobile_bridge.hey'
import '../hey_native/navigation.hey'

let v = HeyNativeMobileBridge.validate_description(desc_json, {level: 3, platform: 'ios'})
let shell = HeyNativeMobileBridge.build_shell(v.desc, 'for_you', 'account')
# Shell automatically has tabs [for_you, add, shared] + bottom-pinned Account footer!
let rendered = HeyNativeMobileBridge.render_screen(v.desc, 'for_you', {data: api_data}, stack)
```

- Preserves ETag SHA-256 verification, level/platform checks, unknown-action blocking (zero HTTP requests), `choose`/`choose_many`, `offers`, safe `image_open_url`, and automatic clickable `BreadcrumbBar` whenever stack depth > 1.
- Keeps existing `bin/check-ios`, `bin/check-ios-pack`, `bin/check-android-pack`, and CarPlay/tvOS paths intact while migrating screen-by-screen.

### Step B — Native `hey_native` Screens for High-Craft UX
Replace bespoke screens incrementally with pure-Hey `hey_native` components (see the working reference in `examples/my_queue_pilot/my_queue_native.hey`):

| My Queue Requirement | `hey_native` Primitive / Module | Verified Across |
|---|---|---|
| **For You** 1-line filter bar + multi-filter sheet | `View(flex_direction: 'row', flex_wrap: 'nowrap')` + `Modal(presentation: 'sheet')` + `Picker(multi: true)` | Windows, macOS, iOS/iPadOS, Android, TestHost |
| **Add** quick capture + speech + lookup offer | `TextInput(speech_input: true)` + focus-preserving `HeyNativeReconciler.record_host_text` | Windows, macOS, iOS/iPadOS, Android, TestHost |
| **Chat** (`share_thread`) 1-line "who shared first" + `Open with` links + breadcrumbs | `HeyNativeNav.render_breadcrumb_bar(stack)` (`NAV_POP_TO`) + `HeyNativeModules.open_url` (strict `http(s)` guard) | Windows, macOS, iOS/iPadOS, Android, TestHost |
| **Adaptive Shell**: Phone tabs (`< 768dp`) vs iPad/Desktop collapsible LHS sidebar (`>= 768dp`) | `HeyNativeNav.create_shell(sections, active, footer)` — closed by default on top-level tabs, auto-opens on sub-routes, chevron toggle, bottom-pinned `Account` footer | Windows, macOS, iOS/iPadOS, Android, TestHost |

---

## 3. Exact Build & Verification Commands Per Platform

Generate canonical `hey_native_host_v1` batches from your shared Hey UI (`HeyNativeLayout.commit_with_layout` + `HeyNativeHostCodec.encode_batch`):

```sh
HEY_ROOT=~/dev/hey-lang-bootstrap-plan \
  ~/dev/hey-lang-bootstrap-plan/bin/hey examples/my_queue_pilot/emit_batches.hey build/batches
```

### Windows (`hey_windows` `kind: "native"`)
Update `windows/hey-windows-app.json` from `"kind": "window"` to `"kind": "native"` pointing `"window.origin"` to `"https://queue.jayteesf.com"` (omit `"native.batch"` to boot the live in-process `WinHTTP` + DPAPI runtime directly against `https://queue.jayteesf.com`, or set `"native": {"batch": "initial_batch.json"}` for static batch mode):

```json
{
  "schema": "hey-windows-app-v1",
  "id": "my-queue",
  "name": "My Queue",
  "exe": "MyQueue",
  "version": "0.3.0",
  "publisher": "JayTeeSF LLC",
  "description": "Save the thing, and the reason you saved it.",
  "kind": "native",
  "icon": "app-icon.png",
  "window": {
    "origin": "https://queue.jayteesf.com",
    "width": 1100, "height": 760, "min_width": 480, "min_height": 600,
    "folder": "MyQueue"
  }
}
```

Build, run Wine + Xvfb + live loopback WinHTTP/DPAPI conformance + NSIS install/uninstall check:
```sh
~/dev/hey_windows/bin/hey-windows-app check windows/
```
Produces UCRT `MyQueue.exe` (zero `msvcrt.dll`, zero WebView2 on startup) + `MyQueue-Setup-0.3.0.exe` per-user NSIS installer.

### macOS (`hey_mac`)
Live origin mode (`HeyMacNativeRuntime` + `NSURLSession` + Keychain Bearer persistence):
```sh
sh ~/dev/hey_mac/tools/hey-mac-app.sh \
  --name "My Queue" \
  --bundle-id com.jayteesf.myqueue.mac \
  --origin https://queue.jayteesf.com \
  --description build/ios/description.json \
  --out build/mac
```
Produces a native Mach-O `MyQueue.app` with AppKit `NSWindow`, native menu bar, collapsible LHS sidebar, pinned `Account` footer, clickable `BreadcrumbBar`, `NSURLSession`, and macOS Keychain.

### iOS & iPadOS (`hey_ios`)
- **Immediate App Store path (`HeyIOSApiHost` + `bin/ios-build --distribution`):** `HeyIOSApiHost` now includes automatic clickable `HeyIOSBreadcrumbNavController` (`BreadcrumbBar`) and iPadOS 18+ `UITabBarControllerModeTabSidebar` collapsible LHS sidebar while preserving 100% of `bin/check-ios-pack` (81/81), Share Extension, Associated Domains (`applinks:queue.jayteesf.com`), and CarPlay.
- **Native `hey_native_host_v1` live origin path (`HeyIOSNativeRuntime` + `NSURLSession` + `HeyIOSKeychain`):**
```sh
sh ~/dev/hey_ios/tools/hey-ios-native-app.sh \
  --name "My Queue" \
  --bundle-id com.jayteesf.myqueue \
  --origin https://queue.jayteesf.com \
  --description build/ios/description.json \
  --associated-domains queue.jayteesf.com \
  --sdk iphoneos --sign-identity "Apple Distribution: JayTeeSF LLC" \
  --version 1.0.40 --build 1 \
  --out build/ios
```

### Android (`hey_android`)
Live origin mode (`HeyNativeRuntime` + `HttpURLConnection` + production keystore signing):
```sh
bash ~/dev/hey_android/tools/hey-android-native-app.sh \
  --origin https://queue.jayteesf.com \
  --description build/android/description.json \
  --package-id com.jayteesf.myqueue \
  --label "My Queue" \
  --keystore ~/.android/my-queue-upload.jks --keystore-pass "$KS_PASS" --key-alias upload \
  --version-code 462610 --version-name 1.0.31 \
  --out build/android
```
Produces a real Gradle-free, 16 KB page-aligned, `apksigner`-verified Android 16 `app-native.apk` hosting `HeyAndroidNativeActivity` + `HeyAndroidNativeHostView` + `HeyNativeRuntime`.

### All 4 Platforms in One Command
```sh
~/dev/hey_native/tools/build-my-queue-pilot.sh
```
