---
x-okfw-id: "01a22ea1-f848-77c8-90c8-0fe51082c767"
title: "ISSUE-018: NASA-P10-06 does not see a global in a wrapper node"
type: "Issue"
x-okfw-kind: "issue"
tags:
  - "issue"
  - "nasa-p10"
  - "go"
  - "c"
  - "cpp"
  - "closed"
x-okfw-created: "2026-11-30T16:44:56-06:00"
x-okfw-timestamp: "2026-11-30T16:44:56-06:00"
description: "NASA-P10-06 did not report a Go package variable in a grouped var block or a C or C++ file-scope variable in a namespace, an extern \"C\" block or a conditional preprocessor block."
---

# ISSUE-018: NASA-P10-06 does not see a global in a wrapper node

# ISSUE-018: NASA-P10-06 does not see a global in a wrapper node

**Status/Phase:** closed · no phase

## Description
A scan of a Go application showed that NASA-P10-06 did not report the package variables in a grouped `var ( ... )` block. Tree-sitter puts the specs of a grouped block in a `var_spec_list` node. `goGlobal` read only the `var_spec` nodes directly below the `var_declaration`, so it found no spec. `goGlobal` also read only the first name of a spec, so `var a, b int` gave a finding for `a` only.

A probe of the seven languages found the same bug class in C and C++. `cGlobal` accepted a declaration only when its parent was the `translation_unit`, so it did not report a file-scope variable in these nodes:

| Language | Node that hides the variable |
|---|---|
| C, C++ | `#if`, `#ifdef`, `#else`, `#elif` and `#elifdef` blocks |
| C++ | named and anonymous namespaces, `extern "C" { }` blocks |

Zig, Rust, C# and Python have no gap of this class. `zigContainerLevel` accepts each container kind. The Rust walker finds `static mut` items at each level. The C# walker finds each `static` field. The Python walker finds each `global` statement.

## Acceptance Criteria
- [x] `goGlobal` reads the specs of a `var_spec_list` too.
- [x] semscope gives one finding for each name of a Go var spec.
- [x] `cFileScope` goes up through the conditional preprocessor blocks, the namespaces and the linkage specifications to the `translation_unit`.
- [x] A declaration in a function body stays local, also in a `#ifdef` block.
- [x] The parser samples and the engine golden file hold each case.
- [x] The three version strings in `internal/version` carry `semscope: allow(NASA-P10-06)`. [ADR-0003](/decisions/adr-0003-adapt-the-nasa-power-of-10-rules-to-go--01a1e9729678.md) lists them.

## Resolution
`goGlobal` and `goGlobalSpec` read each spec and each name. `cFileScope` replaces the parent check of `cGlobal`, with a step limit of `MaxDepth`. The engine golden file has 12 new NASA-P10-06 findings. One finding is for the variable `z` in the C sample: the old golden file recorded the bug. [ADR-0016](/decisions/adr-0016-tree-sitter-parses-seven-languages--01a1fecc5cce.md) gives the checks of each language. A C++ class `static` data member is a different gap. [ISSUE-019](/issues/issue-019-nasa-p10-06-does-not-see-a-c-class-static-data-member--01a22ea210f6.md) records it.
