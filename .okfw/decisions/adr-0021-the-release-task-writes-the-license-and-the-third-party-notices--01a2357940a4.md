---
x-okfw-id: "01a23579-40a4-7238-9a39-e0c9a7bb6f19"
title: "ADR-0021: The release task writes the license and the third-party notices"
type: "ADR"
tags:
  - "adr"
  - "release"
  - "license"
x-okfw-created: "2026-12-02T00:37:48-06:00"
x-okfw-timestamp: "2026-12-02T00:37:48-06:00"
description: "scripts/release.sh copies LICENSE into dist/ and writes THIRD-PARTY-NOTICES from the build information of the binary, the ztree export and the Zig install, so each release gives the notices of the code that it contains."
---

# ADR-0021: The release task writes the license and the third-party notices

**Status:** Accepted
**Date:** 2026-12-02
**Source:** User request on 2026-12-02. lexiscope ADR-0019 makes the same decision with the same script, and closes lexiscope ISSUE-013.

## Context
- [ADR-0019](/decisions/adr-0019-the-release-task-builds-static-linux-binaries-with-zig-cc--01a22ee2e4b4.md) added the release task. It wrote the two binaries and the SHA-256 sums only.
- Each binary contains MIT and BSD code: the Go standard library, Go modules, the grammars of ztree, the Zig standard library and musl libc. These licenses need their notices with each copy of a binary.
- semscope and lexiscope keep the same copy of `scripts/release.sh`.

## Decision
- `scripts/release.sh` stops before the build if the program has no `LICENSE`. It copies `LICENSE` into `dist/`.
- The script writes `dist/THIRD-PARTY-NOTICES`. Each section has a title and the full license file. The sections are, in this order:
  1. The Go standard library: `$(go env GOROOT)/LICENSE`, with the Go version of the binary.
  2. Each Go module that `go version -m` lists for the amd64 binary. A `replace` directive gives the module that the binary contains. The ztree binding is not in this list.
  3. ztree: `LICENSE` of the exported ztree commit.
  4. Each grammar in `third_party/grammars/` of that commit.
  5. The Zig standard library and compiler-rt: `LICENSE` of the Zig install.
  6. musl libc: `lib/libc/musl/COPYRIGHT` of the Zig install.
  7. Each file in `third_party/notices/` of the program, with its first line as the title. semscope has no such file now.
- The script stops when it finds no license file or an empty one. It also stops when a `replace` directive gives a local path other than ztree. A release that stops removes `dist/`.
- `semscope-SHA256SUMS` lists the two binaries, `THIRD-PARTY-NOTICES` and `LICENSE`.

## Consequences
- `gh release create … dist/*` publishes the license and the notices with the binaries.
- A change of a Go module, of ztree or of Zig changes the notices in the next release without a change to the script.
- A release needs a ztree commit with `LICENSE`.

## Alternatives considered
- **A Go tool such as go-licenses.** Rejected: it is a new dependency, and it does not know the C code of ztree, Zig or musl.
- **A notices file in the repository.** Rejected: it gets old when a dependency changes.

## Related
- [ADR-0019](/decisions/adr-0019-the-release-task-builds-static-linux-binaries-with-zig-cc--01a22ee2e4b4.md)
- [ADR-0020](/decisions/adr-0020-semscope-uses-the-apache-license-2-0--01a235791449.md)
