---
layout: default
title: Program Structure
permalink: /program-structure/
---
## Program Structure

When writing a program in Bracket, your code can be organized under the following hierarchy, the details of which are given below.

- Files
- Components
- Modules
- Includes // would it be fitting if this went here?
- Expressions

At the highest level of Bracket's program structure are files (`.bra` being the format). An important concept with Bracket is that **files are not code**; files have no hidden meaning and are simply using files as a container to hold *components* and *modules* that can be sourced from that file. In essence, when you use a statement like `from "source" include ID` within Bracket, you're telling the compiler to go to the source, which is often a file, and including the parsed code obtained from the identifier as part of the compilation.
// where should the `from "source" include ID` statement be included in our documentation & how much detail?
// before structure? in structure? after instruction?

Below files, and at the highest level of code, is the `component` keyword. A `component` is a named block that defines some amount of Bracket code.
- `component` blocks define border between code from some other lanuage (more Bracket, Rust, C#, WebAssembly, et cetera)

- `module` blocks act similar to namespaces in a language like C#, defining a name that references some collection of code that can be imported within other files

- Everything in the language is an expression -- including code-blocks denoted with `{` and `}`, as they are just an expression that runs all of the expressions from top to bottom
- End of expressions is determined primarily by whitespace/newline characters, with `;` serving as a way to write two different expressions on the same line
// spend some time to chuck a BNF definition on this stuff
