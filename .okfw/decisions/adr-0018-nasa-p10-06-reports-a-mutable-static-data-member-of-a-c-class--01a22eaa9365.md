---
x-okfw-id: "01a22eaa-9365-770d-9c8a-005b719c959a"
title: "ADR-0018: NASA-P10-06 reports a mutable static data member of a C++ class"
type: "ADR"
tags:
  - "adr"
  - "nasa-p10"
  - "cpp"
x-okfw-created: "2026-11-30T16:54:20-06:00"
x-okfw-timestamp: "2026-11-30T16:54:20-06:00"
description: "NASA-P10-06 reports a C++ static data member that is not const or constexpr, the same as a mutable static field in C#, and a constexpr variable at file scope is not a finding."
---

# ADR-0018: NASA-P10-06 reports a mutable static data member of a C++ class

# ADR-0018: NASA-P10-06 reports a mutable static data member of a C++ class

**Status:** Accepted
**Date:** 2026-11-30
**Source:** The request of the user on 2026-11-30. [ISSUE-019](/issues/issue-019-nasa-p10-06-does-not-see-a-c-class-static-data-member--01a22ea210f6.md) records the work.

## Context
A `static` data member of a C++ class, struct or union has one copy for the whole program. So it is global state, also when the class gives it a name scope. NASA-P10-06 did not report it, because `cGlobal` reads `declaration` nodes only, and a class member is a `field_declaration`. The C# check reports the same construct: a `static` field that is not `readonly` or `const` ([ADR-0016](/decisions/adr-0016-tree-sitter-parses-seven-languages--01a1fecc5cce.md)).

`cGlobal` accepted the qualifier `const` only. In tree-sitter-cpp, `constexpr` is a `type_qualifier` too, so semscope reported `constexpr int k = 1;` at file scope as mutable state.

## Decision
- In C++, NASA-P10-06 reports a `field_declaration` with the storage class `static`, if it has no qualifier `const` or `constexpr`.
- `static inline` and `static thread_local` data members are findings: the program can write them.
- A `static` member function is not data, so it is not a finding. A `static` pointer to a function is data, so it is a finding.
- The finding is on the declaration in the class. The definition `int K::n = 0;` at file scope is not a second finding.
- A file-scope declaration with the qualifier `constexpr` is not a finding, the same as `const`.
- C has no `static` struct members, so the change applies to C++ only.

## Consequences
- C++ code with a mutable `static` member gets a new error. Make the member `const` or `constexpr`, move it into a smaller scope, or add `semscope: allow(NASA-P10-06) <reason>`.
- C++ code with a `constexpr` variable at file scope loses a false positive.
- The C++ and C# checks of NASA-P10-06 report the same construct.

## Alternatives considered
- **Report the definition at file scope.** Rejected: an `inline` or `constexpr` member has no definition outside the class, and one class can have its definitions in a different file.
- **Report each `static` member, also a `const` one.** Rejected: NASA-P10-06 is about mutable state, and the C# check skips `const` and `readonly` fields.

## Related
- [ISSUE-018](/issues/issue-018-nasa-p10-06-does-not-see-a-global-in-a-wrapper-node--01a22ea1f848.md) fixed the file-scope check of the same rule.
