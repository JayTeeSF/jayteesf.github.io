# Getting Started with `hey_native`

## 1. Run Package Checks

```sh
export HEY_ROOT="$HOME/dev/hey-lang-bootstrap-plan"
cd "$HOME/dev/hey_native"
bin/check
```

`bin/check` runs all pure-Hey specs (including `specs/heyx_spec.hey`), executes all sample apps (`counter`, `tasks`, `queue_feed`, and transpiled `.heyx` samples), and compiles `counter.hey` live via `hey selfc --export hey_app_init --export hey_app_step` linked against `$HEY_ROOT/runtime/hey_runtime_bundle.c` and `specs/live_bridge_check.c`.

## 2. Write a Native App in Hey (or React-like `.heyx`)

Every `hey_native` app defines `init(env)`, `update(state, msg)`, `render(state)` (and optional `shell(state)`), plus two one-line exports:

```hey
import 'pkg:hey_native/ui'
import 'pkg:hey_native/app'

module HelloApp
  exposes spec, init, update, render

  fn init(env)
    return {count: 0}
  end

  fn update(state, msg)
    if msg.action == 'inc'
      return {...state, count: state.count + 1}
    end
    return state
  end

  fn render(state)
    return UI.screen([
      UI.heading('Count: ' + state.count),
      UI.button('+1', variant: 'primary', on_press: 'inc', test_id: 'btn-inc')
    ])
  end

  fn spec()
    return {title: 'Hello', init: HelloApp.init, update: HelloApp.update, render: HelloApp.render}
  end
end

fn hey_app_init(env_json)
  return HeyNativeApp.init(HelloApp.spec(), env_json)
end

fn hey_app_step(state_json, event_json)
  return HeyNativeApp.step(HelloApp.spec(), state_json, event_json)
end
```

Prefer React/JSX-style tags? Write the same `render` function in a `.heyx` file and transpile it with `bin/heyx` (see [HEYX.md](HEYX.md) for the full guide):

```jsx
fn render(state)
  return (
    <Screen>
      <Heading>Count: {state.count}</Heading>
      <Button variant="primary" on_press="inc" test_id="btn-inc">+1</Button>
    </Screen>
  )
end
```

```sh
bin/heyx my_app.heyx -o my_app.hey
```

## 3. Build Live Native Platform Apps

Compile the exact same `.hey` file live into native executables on all 4 platforms:

```sh
# macOS AppKit (.app)
~/dev/hey_mac/tools/hey-mac-app.sh \
  --source examples/queue_feed.hey --name QueueFeed --bundle-id com.example.queue --out build/mac

# iOS / iPadOS UIKit (.app)
~/dev/hey_ios/tools/hey-ios-native-app.sh \
  --source examples/queue_feed.hey --name QueueFeed --bundle-id com.example.queue --out build/ios

# Android 16 Gradle-free 16 KB aligned APK (libhey_native_app.so + JNI)
~/dev/hey_android/tools/hey-android-native-app.sh \
  --source examples/queue_feed.hey --package-id com.example.queue --label "Queue Feed" --out build/android

# Windows 10/11 PE32+ Win32 .exe + NSIS installer
# Set "source": "examples/queue_feed.hey" in your hey_windows app config and run hey_windows_app.hey.
```

## More Examples

- `examples/counter.hey` & `examples/counter.heyx`
- `examples/tasks.hey`
- `examples/queue_feed.hey` & `examples/queue_feed.heyx`
- `docs/HEYX.md`
- `docs/examples/basic.hey`
