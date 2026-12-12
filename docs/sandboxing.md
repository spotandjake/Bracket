---
layout: default
title: Sandboxing
permalink: /sandboxing/
draft: false
---

# Sandboxing

Bracket takes a fairly unique approach to sandboxing. To explain what I mean by that, let's first establish where sandboxing fits into a programming language.

If you're working in C or assembly, there's very little built-in sandboxing. These languages give developers fairly direct access to memory and system-level functionality, leaving most of the responsibility for isolation to external tools and the runtime environment. In JavaScript, on the other hand, sandboxing is largely established through the environment and the permissions it provides.

Bracket takes a different approach heavily inspired by WebAssembly. There are three major aspects of the language's design that make it particularly well suited for sandboxing.

### Capability-Based Access

The first is the environment we provide. By default, Bracket exposes no system-level constructs or calls to the user. I/O does not exist as an intrinsic capability of the language. Instead, we provide two ways of describing interfaces: components and host functions.

If you want to learn more about components, see the [Components section](<TODO>).

In a traditional language, accessing something like a system call might involve including a header, linking against a library, and calling a relatively generic function. In Bracket, we take a different approach. Instead of allowing programs to access system functionality directly, we expect the host environment to provide exactly the capabilities a program needs.

For example, if a program needs to read a file, the host should provide it with a function that allows it to do so. If the host doesn't provide that capability, the program simply has no way to perform that operation.

This is a capability model built directly into the language's design, where access to functionality is explicitly provided rather than implicitly available.

### Data Abstraction

The second aspect is data abstraction. In many languages, issues like buffer overflows and memory corruption are possible because developers have direct access to pointers and the underlying representation of data. This makes it difficult for a compiler to track and control every memory access.

Bracket takes a different approach. Data access goes through high-level interfaces that the compiler can reason about and control. Developers don't need to know how their data is laid out in memory or where it resides at runtime.

By keeping the underlying representation abstracted away, we can prevent entire classes of memory-safety issues, including buffer overflows and many forms of heap and stack corruption.

### Code and Data Separation

The third aspect is the separation between code and data.

All functions in Bracket are known at compile time. This means the compiler knows exactly what code a program contains and can determine how that code is laid out at runtime.

Because of this, code can be placed in a separate region from program data, preventing data from being treated as executable code. Bracket also doesn't provide mechanisms for dynamically generating and executing arbitrary code.

This helps eliminate an entire class of security vulnerabilities associated with executing data as code.

### Security Boundaries

Of course, none of these properties should be treated as a perfect security boundary on their own. The runtime and host environment are still responsible for enforcing isolation, and vulnerabilities in those systems can undermine the guarantees the language provides.

That said, a major part of Bracket's design is built around capabilities, explicit access, and controlled data representation. Rather than relying entirely on external sandboxing tools, we try to make secure execution a natural consequence of how programs are written and compiled.

This makes Bracket particularly well suited for running untrusted code. The language itself provides very few avenues for accessing resources or escaping the environment it's given, leaving the runtime as the primary place where those security guarantees need to be enforced.