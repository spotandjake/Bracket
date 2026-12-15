---
layout: default
title: Sandboxing & Execution Model
permalink: /sandboxing/
draft: false
---

# Sandboxing & Execution Model

Bracket takes a different approach to sandboxing than most programming languages. Rather than defining a concrete execution environment and relying on external mechanisms to restrict what programs can do, Bracket is designed around an abstract execution model that places fundamental constraints on what programs can express.

This approach is heavily inspired by WebAssembly, particularly its type system, function model, and garbage-collected reference types. However, Bracket isn't tied to WebAssembly as an execution platform. Instead, we adopt similar abstractions while leaving their implementation entirely to the compiler and runtime.

Rather than specifying how programs must be represented or executed, Bracket defines the semantics of operations and the guarantees implementations must preserve. This gives compilers considerable freedom while allowing the language to maintain strong safety properties.

There are three major aspects of this design that make Bracket particularly well suited for sandboxing.

### Capability-Based Access

By default, Bracket exposes no system-level constructs or calls to the user. I/O does not exist as an intrinsic capability of the language. Instead, we provide two ways of describing interfaces: components and host functions.

If you want to learn more about components, see the [Components section](<TODO>).

Rather than allowing programs to access system functionality directly, we expect the host environment to provide exactly the capabilities a program needs. For example, if a program needs to read a file, the host must provide a function that allows it to do so. Without that capability, the program simply has no way to perform the operation.

This is a capability model built directly into the language, where access to functionality is explicitly provided rather than implicitly available.

### Data Abstraction

Bracket doesn't expose raw memory addresses, pointers, or concrete object layouts. Instead, developers work with abstract objects through defined interfaces, leaving their representation entirely to the compiler and runtime.

Importantly, objects aren't guaranteed to correspond to any particular memory allocation, or even to exist in memory at all. Implementations might use WebAssembly GC, specialized allocation strategies, or eliminate allocations entirely through optimization.

By keeping memory representation outside the language, Bracket can prevent entire classes of memory-safety vulnerabilities, including buffer overflows and many forms of heap and stack corruption.

### Code and Data Separation

All functions in Bracket are known at compile time. The language doesn't provide mechanisms for dynamically generating arbitrary executable code or manipulating executable memory.

Functions are part of the program's abstract structure rather than arbitrary regions of memory that programs can modify. An implementation might use a separate, unwriteable code section or rely on the guarantees of its execution platform. The important part is that programs cannot treat arbitrary data as executable instructions.

### Security Boundaries

Of course, none of these properties should be treated as a perfect security boundary on their own. The runtime and host environment are still responsible for enforcing isolation, and vulnerabilities in those systems can undermine the guarantees the language provides.

Bracket's design instead focuses on reducing the number of things that need to be secured in the first place. By restricting external capabilities and keeping memory and code representations outside the language, we make many traditionally dangerous operations impossible to express.

The result is a language designed with sandboxing as a fundamental property rather than an additional feature. Bracket is particularly well suited for running untrusted code because programs have limited access to external resources and cannot arbitrarily manipulate memory or executable code.