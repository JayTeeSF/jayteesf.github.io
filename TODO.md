# jayteesf.github.io — Post-Release Documentation TODO

## Refresh the `hey-*.html` Article Series When the Cruft-Free Hey Release Ships (`0.99.613a` / `0.99.614a`)

Tracked in cagents: `projects/hey/tasks/post-cruft-free-release-update-hey-article-series/TASK.md`

Currently, `articles/index.html` and the active `articles/hey-*.html` guides/references are stamped and measured against `0.99.610a`. Once the cruft-free Hey release (`0.99.613a` / `0.99.614a` — pure one-way `AST -> HIR -> SSA-MIR -> Physical-MIR -> LLVM-IR`, zero C-symbol side tables, zero Perceus deep-clones, checked `i64` overflow + 63-bit tagged `SMI` fast paths) is qualified and promoted:

- [ ] **Bump release stamp in both index generators**: update `0.99.610a` in `generate-articles-index.hey` and `generate-articles-index.rb`, regenerate `articles/index.html`, and verify both generators produce identical output.
- [ ] **Refresh Guides 1–8 (`articles/hey-guide-*-1..8.html`)**: re-run `doc_examples_check.hey` with the promoted `bin/hey`, update version callouts, binary sizes, `otool -L` / container receipts (`hey-guide-build-and-deploy-7.html`), and retrain/re-verify `hey_lcode_coach` (`hey-guide-lcode-coach-8.html`).
- [ ] **Refresh References 1–11 (`articles/hey-reference-*-1..11.html`)**: update `hey-reference-values-memory-and-strings-9.html`, `hey-reference-performance-10.html`, and `hey-reference-commands-and-platforms-11.html` with measured cruft-free scoreboard numbers, checked-overflow + `SMI` array/loop lowering, single-probe `Map` upsert, and retired `hey-interp` notes.
- [ ] **Refresh Compiler 1–6 & Decisions (`articles/hey-compiler-*-1..6.html`, `articles/hey-decisions.html`)**: update `hey-compiler-from-source-to-native-1.html` and `hey-compiler-output-walkthrough-2.html` with fresh compiler IR dumps, update post-cleanup audit counts in `hey-compiler-smell-auditor-6.html` (without disclosing internal scan thresholds), and flip completed entries in `hey-decisions.html` to `Works today`.
- [ ] **Pass all site gates**:
  - `hey generate-hey-docs-index.hey` + `hey generate-hey-docs-index.hey --check`
  - `hey test/check-hey-docs-index.hey`
  - `hey generate-articles-index.hey` + `ruby generate-articles-index.rb` (byte-identical `articles/index.html`)
  - `hey validate-html.hey`
