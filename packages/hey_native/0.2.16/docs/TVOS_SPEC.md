# `hey_native` tvOS / 10-Foot Living-Room Extension Spec (`0.2.0`)

This specification extends `hey_native` (`docs/SPEC.md`) and `hey_ios_tv` so Apple TV (`tvOS`) applications — including My Queue's bundled Apple TV app (`my_queue_2/tv/app.hey`) — run cleanly on the shared `hey_native` architecture with zero HTML, zero JavaScript engine, and zero living-room regressions.

---

## 1. Platform & Layout Extensions

1. **Host ABI (`native/hey_native_host.h`):**
   - Extend `hey_native_host_v1.platform` allowed values to include `"tvos"` (and `"android_tv"`).
   - Keep `HEY_NATIVE_HOST_ABI_VERSION = 1` backward compatible: all new tvOS ops and props are additive and safely ignored by older non-TV hosts.
2. **10-Foot Safe Area & Design Space (`layout.hey`):**
   - Default logical canvas: `1920 × 1080` (`1x` tvOS points).
   - Default `SafeAreaView` overscan insets on `tvos`: `top: 60`, `bottom: 60`, `left: 90`, `right: 90` (Apple tvOS HIG).
   - Minimum body typography >= `29pt`, title typography `48pt`–`76pt`.

---

## 2. 10-Foot Focus Engine (`HeyNativeFocus`)

tvOS has no touch screen or mouse cursor — focus IS navigation. Every interactive element MUST participate in the native `UIFocusEnvironment`:

### Focus Props (on `Pressable`, `TextInput`, `Switch`, `Picker`, `Shelf` items, `Grid` items)
- `focusable: Bool` (default `true` on interactive primitives, `false` on `View`/`Text`/`Image`)
- `auto_focus: Bool` (request initial focus when screen mounts)
- `preferred_focus_id: String` (on container `View`/`Shelf`/`Grid`: child node ID that receives focus when entering container)
- `focus_scale: Float` (default `1.06` on tvOS cards; drives native `UIFocusAnimationCoordinator` parallax lift + drop shadow)
- `next_focus_up`, `next_focus_down`, `next_focus_left`, `next_focus_right` (node IDs mapped to native `UIFocusGuide`s)
- `on_focus: Action`, `on_blur: Action`

### Focus PatchOp (additive)
- `FOCUS_REQUEST { node_id }` — programmatically move tvOS `preferredFocusEnvironments` to a specific node (e.g., after closing a modal or refreshing a shelf).

---

## 3. Siri Remote & Hardware Events (`events.hey`)

Extend `HeyNativeEvents` with living-room remote events:
- `remote_select { node_id }` (Siri Remote clickpad / Play-select)
- `remote_menu_back { }` (Siri Remote Back / Menu button — pops `NavigationStack` or exits modal; never trapped on root screen so App Store review passes)
- `remote_play_pause { node_id? }` (dedicated Play/Pause button — plays focused item or toggles active audio/video playback)
- `remote_direction { direction: "up" | "down" | "left" | "right" }`
- `focus_change { focused_node_id, blurred_node_id }`

---

## 4. Living-Room Primitives (`element.hey` & `host_codec.hey`)

Add four additive primitives tailored for 10-foot UIs (already proven in `hey_ios_tv`'s `HEY_SCENE_V2`):
1. **`Shelf`**: Horizontal focus-scrolling row of poster cards (`item_width`, `item_height`, `gap`, `title`, `items`) backed by `UICollectionView` (`UICollectionViewScrollDirectionHorizontal`) with native tvOS parallax card motion and async artwork caching (`HEY_NATIVE_IMAGE_MAX_BYTES` / `48 MiB` budget).
2. **`Grid`**: Multi-column poster grid (`columns`, `item_width`, `item_height`, `gap`) backed by `UICollectionView` with vertical scrolling and focus-guide alignment.
3. **`ChipBar`**: Horizontal row of focusable filter chips (`items: [{id, title, selected}]`, `on_select`) for length/mood/media-type filtering.
4. **`QRCode`**: Native CoreImage `CIQRCodeGenerator` view (`value`, `caption`) for phone pairing (`/pair`) and scan-to-open links without external PNG dependencies.

---

## 5. Living-Room Native Modules (`modules.hey` & `hey_native_host_v1`)

1. **`DeviceIdentity`** (CRITICAL for App Store distribution hygiene):
   - `DeviceIdentity.get_or_mint()` → returns a per-installation random `tv-<24-hex>` ID stored in `NSUserDefaults`.
   - Distribution builds bake the placeholder `__HEY_TV_DEVICE__` (NEVER a real maintainer device ID), preserving 100% of `bin/check-tv-pack`.
   - `DeviceIdentity.forget()` → clears the stored ID and returns to the unpaired pairing screen.
2. **`OpenURL.can_open_schemes`**:
   - `OpenURL.can_open_schemes({ schemes: ["youtube", "music", "netflix", ...] })` → queries `UIApplication.canOpenURL` against `LSApplicationQueriesSchemes` (configured via `--query-schemes`) so the app can report installed streaming apps in `X-Hey-TV-Apps` and launch deep links cleanly.
3. **`MediaPlayer`**:
   - `MediaPlayer.play_video({ url, title, start_sec })` → native `AVPlayerViewController`
   - `MediaPlayer.play_audio({ url, title, subtitle, artwork_url, start_sec })` / `pause` / `skip` → native `AVPlayer` + Now Playing bar
   - `MediaPlayer.cue({ kind: "focus" | "select" | "back" | "confirm" })` → subtle synthesized tvOS audio feedback cues.
4. **`Timer` / `Poll`**:
   - `Timer.poll({ id, interval_ms })` / `Timer.cancel({ id })` → drives `/v1/tv/state` heartbeat for pairing confirmation, phone-to-TV "Play on TV" handoff, and owed ratings without blocking the main thread.

---

## 6. tvOS App Icon, Top Shelf & Packaging (`hey_ios_tv`)

Preserve 100% of `hey_ios_tv`'s App Store asset catalog & distribution pipeline:
- `--icon DIR` compiles the 11 required PNGs (`appicon-1x-{back,middle,front}`, `appicon-2x-{back,middle,front}`, `appstore-{back,middle,front}`, `topshelf.png`, `topshelf-wide.png`) using `actool --target-device tv` into `Assets.car` + merges `CFBundleIcons` and `TVTopShelfImage` into `Info.plist`.
- `--query-schemes LIST` populates `LSApplicationQueriesSchemes`.
- `--distribution` enforces `__HEY_TV_DEVICE__` (no baked device ID), `https://` origin only, and Apple Distribution signing for tvOS TestFlight / App Store.

---

## 7. Migration Plan for `hey_ios_tv` and `my_queue_2/tv/`

1. **In `hey_native` (`0.2.0`):**
   - Add `"tvos"` platform, focus props (`focusable`, `auto_focus`, `focus_scale`, `next_focus_*`), remote events, `Shelf` / `Grid` / `ChipBar` / `QRCode` primitives, and `DeviceIdentity` / `OpenURL.can_open_schemes` / `MediaPlayer` / `Timer` module specs + conformance vectors (`conformance/tvos.json`).
2. **In `hey_ios_tv` (`0.5.0`):**
   - Add `HeyTVNativeHost` implementing `hey_native_host_v1` (reusing `hey_ios_tv`'s mature UIKit tvOS focus engine, `UICollectionView` shelves/grids, CoreImage `QRCode`, `AVPlayerViewController`, `DeviceIdentity`, and `actool --target-device tv` icon/top-shelf compiler).
   - Provide `HeyNativeTVBridge` so bundled `tv/app.hey` scenes lower cleanly onto `hey_native` without rewriting all 3,700 lines in one risky jump.
   - Verify on Apple TV 4K Simulator (`xcrun simctl` tvOS) with real loopback HTTP server, pairing code QR rendering, Siri Remote focus/select/back traversal, and `bin/check-tv-pack`.
3. **In `my_queue_2/tv/`:**
   - Lock `hey_native@0.2.0` + `hey_ios_tv@0.5.0`, migrate `tv/app.hey` screens incrementally to `hey_native` components, and ship updated tvOS TestFlight build verified by `bin/check-tv-pack` and Apple TV 4K Simulator video.
