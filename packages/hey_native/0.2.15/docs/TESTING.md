# Testing

Run the complete package gate:

```sh
HEY_ROOT="$HOME/dev/hey-lang-bootstrap-plan" HEY_PACKAGER_ROOT="$HOME/dev/hey_packager" bin/check
```

`bin/package-check` runs every spec in `specs/*_spec.hey` with the public Hey compiler. The outer `bin/check` also validates `hey-package.json`, `VERSION`, `hey-version-files`, required documentation, and `docs/examples/basic.hey`.

## Conformance vectors

- `conformance/elements.json` (`hey-native-elements-v1`): 40 vectors covering all 17 v1 primitives (16 core + `WebView` escape hatch), element validation, duplicate sibling keys, unsafe URL/origin enforcement, style shorthand normalization, semantic theme token resolution (`light`, `dark`, `high_contrast`), and responsive breakpoints (`compact`, `medium`, `expanded`, `tabs` vs `sidebar`).
- `specs/element_spec.hey`: runs every vector in `conformance/elements.json` plus constructor tests and negative mutation controls.
