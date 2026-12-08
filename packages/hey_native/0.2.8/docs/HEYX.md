# HeyX — React-Like UI Syntax for `hey_native`

**HeyX** (`.heyx`) is a pure-Hey transpiler (`heyx.hey` + `tools/heyx.hey` + `bin/heyx`) that lets you write `hey_native` screens in familiar React/JSX-style markup and compile them directly into standard, zero-overhead `UI.*` Hey code before compiling live into macOS, Windows, iOS, and Android native binaries.

There is **no runtime parser** and **no JavaScript engine** — transpiled `.heyx` produces the exact same `UI.screen` / `UI.row` / `UI.card` / `UI.button` calls you would write by hand, and compiles natively with `hey selfc --export hey_app_init --export hey_app_step`.

---

## Quick Start

### 1. Write a `.heyx` screen

See [examples/counter.heyx](../examples/counter.heyx) and [examples/queue_feed.heyx](../examples/queue_feed.heyx) for complete runnable apps.

```jsx
import '../ui.hey'
import '../app.hey'

module CounterHeyXApp
  exposes spec, init, update, render

  fn init(env)
    return {count: 0, step: 1}
  end

  fn update(state, msg)
    if msg.action == 'inc'
      return {...state, count: state.count + state.step}
    end
    if msg.action == 'reset'
      return {...state, count: 0}
    end
    return state
  end

  fn render(state)
    return (
      <Screen>
        <Heading>Counter</Heading>
        <Card>
          <Heading test_id="count-label">Count: {state.count}</Heading>
          <Row gap={10}>
            <Button variant="primary" on_press="inc" test_id="btn-inc">+ {state.step}</Button>
            <Button variant="ghost" on_press="reset" test_id="btn-reset">Reset</Button>
          </Row>
        </Card>
      </Screen>
    )
  end

  fn spec()
    return {
      title: 'Counter',
      init: CounterHeyXApp.init,
      update: CounterHeyXApp.update,
      render: CounterHeyXApp.render
    }
  end
end

fn hey_app_init(env_json)
  return HeyNativeApp.init(CounterHeyXApp.spec(), env_json)
end

fn hey_app_step(state_json, event_json)
  return HeyNativeApp.step(CounterHeyXApp.spec(), state_json, event_json)
end
```

### 2. Transpile `.heyx` → `.hey`

Using the bundled wrapper (`bin/heyx`) or directly via `hey tools/heyx.hey`:

```sh
# Print transpiled .hey to stdout
./bin/heyx examples/counter.heyx

# Write transpiled .hey to disk
./bin/heyx examples/counter.heyx -o build/counter.hey

# Validate syntax without writing
./bin/heyx examples/counter.heyx --check

# Or invoke the Hey program directly from any directory:
"$HEY_ROOT/bin/hey" "$HEY_NATIVE_ROOT/tools/heyx.hey" app.heyx -o app.hey
```

### 3. Run headless or compile live into native platform apps

```sh
# Run the transpiled app's built-in HeyNativeApp tests headless
"$HEY_ROOT/bin/hey" build/counter.hey

# Compile live into a standalone macOS .app (hey_mac >= 0.2.0)
~/dev/hey_mac/tools/hey-mac-app.sh \
  --source build/counter.hey --name HeyCounter --bundle-id com.example.counter --out dist/mac

# Compile live into an iOS / iPadOS .app (hey_ios >= 0.5.0)
~/dev/hey_ios/tools/hey-ios-native-app.sh \
  --source build/counter.hey --name HeyCounter --bundle-id com.example.counter --out dist/ios

# Compile live into a 16 KB aligned Android 16 .apk (hey_android >= 0.5.0)
~/dev/hey_android/tools/hey-android-native-app.sh \
  --source build/counter.hey --package-id com.example.counter --label "Hey Counter" --out dist/android
```

---

## Syntax Reference & Desugaring Rules

### Tag Mapping Table

| `.heyx` Tag | Generated `.hey` Call | Notes |
|---|---|---|
| `<Screen padding={16}>...</Screen>` | `UI.screen([...], padding: 16)` | Safe-area root container |
| `<Column gap={8}>...</Column>` | `UI.column([...], gap: 8)` | Vertical flex stack |
| `<Row gap={8}>...</Row>` | `UI.row([...], gap: 8)` | Horizontal flex stack |
| `<Scroll gap={10}>...</Scroll>` | `UI.scroll([...], gap: 10)` | Scrollable container |
| `<Card on_press={...}>...</Card>` | `UI.card([...], on_press: ...)` | Elevated card (pressable when `on_press` set) |
| `<Modal title="Info" visible={...}>...</Modal>` | `UI.modal([...], title: 'Info', visible: ...)` | Native sheet / modal |
| `<Heading>For You</Heading>` | `UI.heading('For You')` | 24pt bold heading |
| `<Title>{item.title}</Title>` | `UI.title(item.title)` | 17pt semibold title |
| `<Body>{item.reason}</Body>` | `UI.body(item.reason)` | 14pt body text |
| `<Caption>{state.status}</Caption>` | `UI.caption(state.status)` | 12pt muted caption |
| `<Text size={16}>Count: {n}</Text>` | `UI.text('Count: ' + (n), size: 16)` | Text with expression interpolation |
| `<Button variant="primary" on_press="save">Save</Button>` | `UI.button('Save', variant: 'primary', on_press: 'save')` | Native button (`primary`, `secondary`, `ghost`, `danger`) |
| `<Chip active={...} on_press={...}>All</Chip>` | `UI.chip('All', active: ..., on_press: ...)` | Single selectable pill |
| `<Badge tone="muted">{item.kind}</Badge>` | `UI.badge(item.kind, tone: 'muted')` | Compact badge (`accent`, `muted`) |
| `<Input value={state.q} placeholder="Search" on_change="set_q" />` | `UI.input(state.q, placeholder: 'Search', on_change: 'set_q')` | Focus-preserving native text input |
| `<Toggle value={state.dark} label="Dark" on_change="toggle" />` | `UI.toggle(state.dark, label: 'Dark', on_change: 'toggle')` | Native toggle switch |
| `<Image uri={item.art} width={64} height={64} />` | `UI.image(item.art, width: 64, height: 64)` | Also accepts `src={...}` |
| `<Chips items={['All', 'Movies']} selected={f} on_select="set_filter" />` | `UI.chips(['All', 'Movies'], selected: f, on_select: 'set_filter')` | Also accepts `labels={...}` |
| `<Spacer flex={1} />` | `UI.spacer(flex: 1)` | Flexible or fixed (`size={12}`) spacer |
| `<When test={cond}><Button>Go</Button></When>` | `UI.when(cond, UI.button('Go'))` | Also accepts `cond={...}` or `if={...}` |
| `<>...</>` | `[...]` | Fragment (flattened automatically by `UI.compact_children`) |
| `<MyCard item={it} active />` | `MyCard({item: it, active: true})` | Any other PascalCase / dotted tag calls your Hey function |

### Props & Expressions

- **String props**: `variant="primary"` or `variant='primary'` → `variant: 'primary'`
- **Hey expression props**: `gap={10}`, `on_press={{action: 'open_item', id: item.id}}` → `gap: 10`, `on_press: {action: 'open_item', id: item.id}`
- **Boolean shorthand**: `<Button disabled>Save</Button>` → `disabled: true`; `<Input secure />` → `secure: true`
- **Text interpolation**: `<Heading>Count: {state.count}</Heading>` → `UI.heading('Count: ' + (state.count))`
- **JSX comments**: `{/* ignored */}` and `{# ignored #}` are stripped cleanly
- **Standard Hey code**: `<` comparisons (`i < len(items)`, `count < MaxItems`), string literals (`'<Screen>'`), and `#` line comments are preserved verbatim.

### Lists & Conditionals

Remember two Hey language rules that apply inside `{...}` expressions:
1. Use `bind(fn_name, arg)` with `.map(...)` / `.filter(...)` (anonymous closures do not capture outer locals).
2. Use `<When test={...}>` or `if ... end` (Hey has no `? :` ternary operator).

```jsx
let shown = state.items.filter(bind(QueueFeedHeyXApp.matches_kind, state.filter))
return (
  <Screen>
    <Row>
      <Heading>For You</Heading>
      <Spacer flex={1} />
      <When test={len(state.origin) > 0}>
        <Button variant="secondary" on_press="refresh">Refresh</Button>
      </When>
    </Row>
    <Scroll gap={10}>
      {shown.map(QueueFeedHeyXApp.render_card)}
    </Scroll>
  </Screen>
)
```

### Custom Components

Any PascalCase tag (or qualified `Module.Fn` tag) not in the built-in `UI.*` table compiles to a function call receiving a props object (with `children: [...]` included if children are present):

```jsx
fn TaskRow(props)
  let t = props.item
  return (
    <Card key={t.id} on_press={{action: 'toggle', id: t.id}}>
      <Row>
        <Title>{t.title}</Title>
        <Spacer flex={1} />
        <Badge tone="muted">{t.done}</Badge>
      </Row>
    </Card>
  )
end

# Usage:
<TaskRow item={task} />
# Transpiles to:
# TaskRow({item: task})
```

### Programmatic API (`heyx.hey`)

You can also invoke the transpiler directly from any Hey tool or build script:

```hey
import 'pkg:hey_native/heyx'

let res = HeyX.transpile('<Row><Title>Hello</Title></Row>')
if res.ok
  says res.code   # => UI.row([UI.title('Hello')])
else
  fail res.error  # => line 1:col 1: ...
end
```
