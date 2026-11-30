---
x-okfw-id: "01a22ea2-10f6-77da-8d26-c6760ad886a2"
title: "ISSUE-019: NASA-P10-06 does not see a C++ class static data member"
type: "Issue"
x-okfw-kind: "issue"
tags:
  - "issue"
  - "nasa-p10"
  - "cpp"
  - "closed"
x-okfw-created: "2026-11-30T16:45:02-06:00"
x-okfw-timestamp: "2026-11-30T16:45:02-06:00"
description: "NASA-P10-06 reports a mutable static field in C# but not a mutable static data member of a C++ class."
---

# ISSUE-019: NASA-P10-06 does not see a C++ class static data member

# ISSUE-019: NASA-P10-06 does not see a C++ class static data member

**Status/Phase:** closed · no phase

## Description
A `static` data member of a C++ class, for example `class K { static int n; };`, is mutable global state. NASA-P10-06 does not report it, because `cGlobal` reads `declaration` nodes only. A class member is a `field_declaration`. The C# check reports the same construct: a `static` field that is not `readonly` or `const` ([ADR-0016](/decisions/adr-0016-tree-sitter-parses-seven-languages--01a1fecc5cce.md)).

This is a change to the rule policy, not a parser bug. [ISSUE-018](/issues/issue-018-nasa-p10-06-does-not-see-a-global-in-a-wrapper-node--01a22ea1f848.md) fixed the parser bug of the same rule.

## Acceptance Criteria
- [x] Record the decision in an ADR.
- [x] Report a `static` data member that is not `const` or `constexpr`.
- [x] Do not report a `static` member function.
- [x] Add the cases to `sample_b.cpp` and to the golden files.

## Resolution
[ADR-0018](/decisions/adr-0018-nasa-p10-06-reports-a-mutable-static-data-member-of-a-c-class--01a22eaa9365.md) records the decision. `cppStaticMember` reads each C++ `field_declaration` with the storage class `static`. `cConstant` finds the qualifier `const` or `constexpr` for a member and for a file-scope declaration. So a `constexpr` variable at file scope is not a finding now. The engine golden file has 3 new NASA-P10-06 findings.
