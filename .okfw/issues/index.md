# issues

<!-- okfw:generated — maintained by okfw; edits here are overwritten -->

## Concepts

* [ISSUE-001: Phase 1: Repository bootstrap, gates and OKF wiki](issue-001-phase-1-repository-bootstrap-gates-and-okf-wiki--01a1e97296be.md) - Bootstrap git, the zmake gates, the Go module, the oracle scripts, the STE gate and the wiki.
* [ISSUE-002: Phase 2: Version package and Cobra CLI](issue-002-phase-2-version-package-and-cobra-cli--01a1e97296d0.md) - Add internal/version and the cobra commands version, scan and rules with every ruleset flag.
* [ISSUE-003: Phase 3: Composable CUE ruleset engine](issue-003-phase-3-composable-cue-ruleset-engine--01a1e97296e2.md) - Add the CUE ruleset schema, the loader with overlays and overrides, and the nasa-p10 ruleset.
* [ISSUE-004: Phase 4: Bounded engine and nasa-p10 parity](issue-004-phase-4-bounded-engine-and-nasa-p10-parity--01a1e97296f3.md) - Add the Tree-sitter parsers, the bounded engine and the parity tests against both oracles.
* [ISSUE-005: Phase 5: SARIF reports and self-hosting gate](issue-005-phase-5-sarif-reports-and-self-hosting-gate--01a1e9729706.md) - Add the SARIF 2.1.0 and 2.2 writers and run the final self-hosting gate.
* [ISSUE-006: Phase 6: Exclude flag, Go type checks and parity corpora](issue-006-phase-6-exclude-flag-go-type-checks-and-parity-corpora--01a1eba38e60.md) - Add the --exclude flag, a type-aware Go check for NASA-P10-07 and more corpora for the parity test.
* [ISSUE-007: Oracle defects found by the corpus parity test](issue-007-oracle-defects-found-by-the-corpus-parity-test--01a1ebb7320f.md) - The corpus parity test of Task 6.3 found defects in nasa-lint.py and nasa-lint-go.py; this issue lists each class and its state.
* [ISSUE-008: Zig limits of semscope found by the corpus parity test](issue-008-zig-limits-of-semscope-found-by-the-corpus-parity-test--01a1ebb73216.md) - The Zig grammar v1.1.2 lags Zig 0.17, and the Zig call graph gives same-name functions of one file one node.
* [ISSUE-009: The Zig grammar does not read asm clobbers of Zig 0.15](issue-009-the-zig-grammar-does-not-read-asm-clobbers-of-zig-0-15--01a1ebef12f0.md) - Zig 0.15 writes asm clobbers as a struct literal; tree-sitter-zig reads strings only, so 26 syscall functions of the Zig standard library are lost.
* [ISSUE-010: Phase 8: Documentation site on GitHub Pages](issue-010-phase-8-documentation-site-on-github-pages--01a1ed3cf4ce.md) - Add an Astro Starlight documentation site in docs/, docs-dev and docs-build tasks, and a GitHub Actions workflow that deploys the site to GitHub Pages.
* [ISSUE-011: Phase 9: the Zig grammar of ztree](issue-011-phase-9-the-zig-grammar-of-ztree--01a1f3fdc1c1.md) - semscope takes the Zig grammar of ztree, so that both give the same trees for empty containers and three rare Zig forms.
* [ISSUE-012: Phase 10: the ztree runtime](issue-012-phase-10-the-ztree-runtime--01a1f4bf5f39.md) - semscope parses with the ztree Go binding in place of go-tree-sitter, and the gates build libztree.a first.
* [ISSUE-013: The unused Zig grammar in third_party](issue-013-the-unused-zig-grammar-in-third-party--01a1f4bf5f3f.md) - third_party/tree-sitter-zig and its replace directive have no user in the build since semscope uses the ztree runtime.
* [ISSUE-014: The Go parity corpus lost five modules](issue-014-the-go-parity-corpus-lost-five-modules--01a1f5102109.md) - scripts/parity_corpora.py listed go-tree-sitter after semscope removed it, so go list failed and the Go parity corpus held the fixture only.
* [ISSUE-015: Phase 13: lexis checks the documentation](issue-015-phase-13-lexis-checks-the-documentation--01a1f5265a5d.md) - A repository vocabulary and new text bring the lexis findings of the documentation to 0, and the docs-lexis gate keeps them at 0.
* [ISSUE-016: Phase 14: the documentation gate uses the name lexiscope](issue-016-phase-14-the-documentation-gate-uses-the-name-lexiscope--01a1f548ca52.md) - The docs-lexis gate becomes docs-lexiscope, because the documentation linter lexis now has the official name lexiscope.
* [ISSUE-017: Phase 15: C# support](issue-017-phase-15-c-sharp-support--01a1fecc5cbb.md) - semscope reads C# files and checks the nasa-p10 rules in them, except NASA-P10-03.
* [ISSUE-018: NASA-P10-06 does not see a global in a wrapper node](issue-018-nasa-p10-06-does-not-see-a-global-in-a-wrapper-node--01a22ea1f848.md) - NASA-P10-06 did not report a Go package variable in a grouped var block or a C or C++ file-scope variable in a namespace, an extern "C" block or a conditional preprocessor block.
* [ISSUE-019: NASA-P10-06 does not see a C++ class static data member](issue-019-nasa-p10-06-does-not-see-a-c-class-static-data-member--01a22ea210f6.md) - NASA-P10-06 reports a mutable static field in C# but not a mutable static data member of a C++ class.

