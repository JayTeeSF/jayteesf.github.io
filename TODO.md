# jayteesf.github.io — Post-Release Documentation TODO

## Refresh the `hey-*.html` Article Series When the Next Qualified Hey Release Ships

Currently, `articles/index.html` and the active `articles/hey-*.html` guides and references are stamped against `0.99.610a`. Once the next qualified Hey release ships:

- [ ] **Bump release stamp in both index generators**: update `0.99.610a` in `generate-articles-index.hey` and `generate-articles-index.rb`, regenerate `articles/index.html`, and verify both generators produce identical output.
- [ ] **Refresh Guides 1–8 (`articles/hey-guide-*-1..8.html`)**: re-run runnable documentation examples with the promoted `bin/hey`, update version callouts, binary sizes, and container receipts (`hey-guide-build-and-deploy-7.html`), and verify public `hey-coach` examples (`hey-guide-lcode-coach-8.html`) without exposing private training corpora or internal tuning parameters.
- [ ] **Refresh References 1–11 (`articles/hey-reference-*-1..11.html`)**: update `hey-reference-values-memory-and-strings-9.html`, `hey-reference-performance-10.html`, and `hey-reference-commands-and-platforms-11.html` with current measured benchmark receipts and CLI subcommands.
- [ ] **Refresh Compiler 1–6 & Decisions (`articles/hey-compiler-*-1..6.html`, `hey-decisions.html`)**: update `hey-compiler-from-source-to-native-1.html` and `hey-compiler-output-walkthrough-2.html` with current compiler outputs, keep `hey-compiler-smell-auditor-6.html` free of internal detector thresholds/training corpora, and flip completed entries in `hey-decisions.html` to `Works today`.
- [ ] **Pass all site gates**:
  - `hey generate-hey-docs-index.hey` + `hey generate-hey-docs-index.hey --check`
  - `hey test/check-hey-docs-index.hey`
  - `hey generate-articles-index.hey` + `ruby generate-articles-index.rb` (byte-identical `articles/index.html`)
  - `hey validate-html.hey`
