---
x-okfw-id: "01a22ee2-e4b4-7f39-ab96-d9c1a180d77b"
title: "ADR-0019: The release task builds static Linux binaries with zig cc"
type: "ADR"
tags:
  - "adr"
  - "release"
  - "build"
x-okfw-created: "2026-11-30T17:55:51-06:00"
x-okfw-timestamp: "2026-11-30T17:55:51-06:00"
description: "zmake release runs scripts/release.sh, which builds static musl binaries for amd64 and arm64 from a ztree export and writes their SHA-256 sums; the tag and the GitHub release stay manual."
---

# ADR-0019: The release task builds static Linux binaries with zig cc

# ADR-0019: The release task builds static Linux binaries with zig cc

**Status:** Accepted
**Date:** 2026-11-30
**Source:** The request of the user on 2026-11-30. lexiscope ADR-0016 makes the same decision with the same script.

## Context
The releases v0.1.0 and v0.2.0 have static Linux binaries for amd64 and arm64. The repository had no task for them, so each release used commands that nobody recorded. lexiscope had the same gap.

semscope links `libztree.a` through cgo. A static binary for a different target needs a `libztree.a` for that target. The cgo directives of the ztree binding read `zig-out/lib` of the ztree checkout. A release build in that checkout replaces the library of the host.

On the development host, `zig cc` warns about the libstdc++ of the host GCC, and cgo makes the warning an error.

## Decision
- `zmake release VERSION=vX.Y.Z` runs `scripts/release.sh semscope`. The `Makefile` has the same target.
- The script stops if `VERSION` is not `vMAJOR.MINOR.PATCH` or if the work tree has changes.
- It exports the ztree commit `ZTREE_REF` (default `HEAD`) into `.release/` with `git archive`, and removes that directory at the end. A copy of `go.mod` points the `replace` directive there with a relative path. So the task does not change the ztree checkout or `go.mod`.
- For each target, `x86_64-linux-musl` and `aarch64-linux-musl`, it builds `libztree.a` with `zig build lib --release -Dtarget=<target>`. Then it builds semscope with `CC="zig cc -target <target>"`, `-trimpath` and `-ldflags "-s -w -linkmode external -extldflags '-static -s'"`, with the version flags of the make file.
- `CGO_CFLAGS` holds `-Wno-gcc-install-dir-libstdcxx`.
- It writes `dist/semscope-linux-amd64`, `dist/semscope-linux-arm64` and `dist/semscope-SHA256SUMS`. On an x86-64 host, it runs the amd64 binary with `--version`. It prints the ztree commit for the release notes.
- The task does not make the tag or the GitHub release. These steps publish the release, so a person does them. The page `docs/src/content/docs/reference/make-targets.md` lists them.
- semscope and lexiscope keep the same copy of `scripts/release.sh`.

## Consequences
- Two builds of one commit with one ztree commit use the same steps. The paths in the binary do not change, because the path `.release/` does not change and the `replace` path is relative. The build date is the time of the build, so two builds do not give the same bytes.
- The release needs Zig 0.17.1 and a ztree checkout. No test runs the arm64 binary.
- `/dist/` and `/.release/` are in `.gitignore`.

## Alternatives considered
- **Build in the ztree checkout.** Rejected: the build replaces the `libztree.a` of the host, and the next `zmake test` links the wrong library.
- **goreleaser.** Rejected: it adds a tool, and each target still needs a `libztree.a` from Zig.
- **A GitHub Actions workflow.** Rejected for now: the build needs the ztree checkout next to the repository.
- **The task also makes the tag and the release.** Rejected: a person must read the output before the release is public.

## Related
- [ADR-0013](/decisions/adr-0013-semscope-uses-the-ztree-runtime--01a1f4bf5f46.md): semscope uses the ztree runtime.
- [ADR-0021](/decisions/adr-0021-the-release-task-writes-the-license-and-the-third-party-notices--01a2357940a4.md) adds `LICENSE` and `THIRD-PARTY-NOTICES` to `dist/`.
