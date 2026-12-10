# Testing

`bin/check` runs `bin/package-check`, which starts `tools/package_check.hey`.
It proves, in order:

| step | proves | needs |
|---|---|---|
| versions | VERSION, hey-package.json and main.hey agree; main.hey names the vendored WebView2 SDK | Hey |
| `specs/*_spec.hey` | the manifest rules (https origin, sizes, folder name, C escaping) and the app rules (description, installer script, resources, release record) | Hey |
| header currency | `native/app_manifest.h` is byte for byte what the manifest module writes | Hey |
| guide currency | `docs/GETTING_STARTED.html` is exactly what `docs/GETTING_STARTED.md` renders to (`bin/docs-html`) | Hey |
| loader identity | `WebView2Loader.dll` is the vendored SDK 1.0.2903.40 file (SHA-256) | Hey |
| loader path rule | `host.c` loads the DLL by full path beside the program, never by bare name | Hey |
| `hey-windows-app check docs/examples/app` | the legacy WebView2 (`kind: "window"`) example app builds against UCRT, passes Wine self-test, installs and uninstalls cleanly | Docker, Wine |
| `hey-windows-app check docs/examples/native_app` | the `hey_native` (`kind: "native"`) example app builds `native/win_host.c` against UCRT with zero WebView2 dependency, proves `hey_native_host_v1` ABI, collapsible LHS sidebar (closed by default + sub-route auto-open + bottom-pinned footer), clickable `BreadcrumbBar` `NAV_POP_TO`, Win32 `EDIT` control, Clipboard, DPAPI secure storage, and `OpenURL` security guard under Wine, and installs/uninstalls cleanly | Docker, Wine |

`HEY_WINDOWS_SKIP_NATIVE=1 bin/check` runs only the Hey steps on a host
without Docker.

## What Wine cannot prove

Wine has no Microsoft Edge WebView2 runtime, so under Wine the receipt always
says `hey_windows_webview2=absent` with the reason the loader gave. The
browser part (the runtime starts, the controller is created, the origin loads,
the session persists in `%LOCALAPPDATA%\<folder>`) is proven only on a real
PC: run the program with `--self-test receipt.txt` there and read
`hey_windows_webview2=present`, then open it normally and sign in twice to see
the session kept.

The release ZIP is `dist/hey_windows-0.3.8.zip`; no executable is in it
(it is a build output), only what builds it.

## Real-PC verification checklist (`kind: "native"`)

1. Run the per-user NSIS installer (`*-Setup-X.Y.Z.exe`) on Windows 10/11 without elevation and verify Start Menu launch + zero WebView2 prompt.
2. Verify high-DPI rendering (100% / 150% / 200%) and light/dark theme detection (`AppsUseLightTheme`).
3. Verify LHS collapsible sidebar starts collapsed on top-level tabs (`For You`, `Add`, `Chat`), chevron toggles sub-links, sub-route navigation auto-opens its section, and `Account` stays pinned to the bottom.
4. Verify clickable `BreadcrumbBar` pops directly (`NAV_POP_TO`) and `Alt+Left` pops back.
5. Verify WinHTTP API sign-in persists session token via DPAPI across app restarts, and Uninstall cleanly removes program + Start Menu shortcut.

## Real Windows receipt (2026-11-11)

First run on real Windows, by the linux seat in a dockur/windows VM:
Windows 11 Enterprise Evaluation 26H2, build 26300.9457, x64. Source
hey_windows_cmds 78df5fb (MyQueue.exe sha256 07ef5053..., loader 462b36fd...).

```
hey_windows_self_test=ok
hey_windows_version=0.1.0
hey_windows_title=My Queue
hey_windows_window=1100x760
hey_windows_min=480x600
hey_windows_origin=https://queue.jayteesf.com
hey_windows_webview2=present
```

WebView2 runtime 152.0.4191.66. The window rendered the public landing page
of queue.jayteesf.com. Sign-in and session persistence were not exercised.
Evidence: cagents projects/my_queue/evidence/windows-hey-windows-0.1.0-20261111/.
