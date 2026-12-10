# Design

`hey_linux` keeps ~90% of the desktop UI framework inside `hey_native` (Flexbox + CSS Grid layout, real font-advance metrics, `HeyNativeActions`, `HeyNativePrepaint`, and `HeyNativeScene`), and implements only the thin C11 Linux driver (`native/hey_linux_gpui.c`) consuming `hey-gpu-scene-v1` draw lists.
