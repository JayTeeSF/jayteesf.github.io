# Design

`hey_mac` implements the `hey_native_host_v1` C11 ABI in Objective-C AppKit (`native/HeyMacNativeHost.m`), with zero product knowledge and zero JavaScript engine. `tools/hey-mac-app.sh` compiles a native Mach-O `.app` bundle from any `hey_native` JSON wire batch.
