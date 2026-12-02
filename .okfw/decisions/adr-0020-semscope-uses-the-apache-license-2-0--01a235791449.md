---
x-okfw-id: "01a23579-1449-72ec-a51a-9f094b467d9a"
title: "ADR-0020: semscope uses the Apache License 2.0"
type: "ADR"
tags:
  - "adr"
  - "license"
x-okfw-created: "2026-12-02T00:37:37-06:00"
x-okfw-timestamp: "2026-12-02T00:37:37-06:00"
description: "The repository gets the Apache License 2.0 in LICENSE, so a user knows the terms, and semscope uses the same license as lexiscope and ztree."
---

# ADR-0020: semscope uses the Apache License 2.0

**Status:** Accepted
**Date:** 2026-12-02
**Source:** User decision on 2026-12-02. lexiscope ADR-0018 and ztree ADR-0021 select the same license.

## Context
- The repository had no `LICENSE` file, so a user had no right to copy, change or distribute semscope.
- Each release binary links `libztree.a`. ztree uses the Apache License 2.0. lexiscope, which keeps the same release script, uses it too.
- The release script needs a `LICENSE` file ([ADR-0021](/decisions/adr-0021-the-release-task-writes-the-license-and-the-third-party-notices--01a2357940a4.md)).

## Decision
- `LICENSE` holds the text of the Apache License 2.0, without changes. Its SHA-256 is `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30`, the hash of `LICENSE-2.0.txt` from apache.org.
- The license applies to all the files of the repository.
- `README.md` has a License section.

## Consequences
- A user can use, copy, change and distribute semscope under the terms of the Apache License 2.0, with its patent grant.
- semscope, lexiscope and ztree use one license.

## Alternatives considered
- **MIT.** Rejected: the user selected Apache-2.0, as for lexiscope and ztree. Apache-2.0 also has an explicit patent grant.
- **No license.** Rejected: a release gives binaries without terms, and the release task stops without `LICENSE`.

## Related
- [ADR-0019](/decisions/adr-0019-the-release-task-builds-static-linux-binaries-with-zig-cc--01a22ee2e4b4.md)
