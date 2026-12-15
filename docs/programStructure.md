---
layout: default
title: Program Structure
permalink: /program-structure/
draft: false
---

## Program Structure

When writing code in any programming language the first problem you'll encounter is how do you structure your program and organize your code? Bracket tries to solve this problem by keeping things simple and uniform with a small number of utilities and patterns.

## Sources

In most languages, you start by organizing your code into files; Bracket, however, takes a different approach, and the compiler doesn't actually know about files. Instead, we have abstract sources. So what is a source and how is it different? A short description is that a source is like a container that contains a textual representation of your code. It could be a file, a URL, or even a database connection, as long as the compiler is provided with the needed tools to understand it is left with to build the system.

So, does Bracket have files then? Kinda, you have to put your code somewhere; but the main difference is that while most compilers compile files, we compile program constructs (`modules` & `components`) which come from files. This separation is really important for correctness, and the semantic differences have a meaningful impact on how you should read and interpret a program. Bracket will never arbitrarily access random files on your disk unless you specifically tell it the location of a source and to look there.

## Components

Components are the highest level construct in Bracket's organizational hierarchy. Every program is built around a component. For a more detailed explanation of what components are and how they work, see the [Component Section](<TODO>). The goal here is simply to establish their place in the structure of a Bracket program.

Most Bracket programs will only contain a single component, typically named `Program` or named after the project itself. If you don't explicitly declare one, the compiler will automatically wrap your entry module in a component called `Program` for distribution.

Components are designed to provide reusable, language-independent definitions of software packages. Rather than building applications by collecting language specific libraries through a package manager, Bracket aims to make application development a matter of composing smaller, independent components. Each component can provide a distinct piece of functionality, with applications built by selecting and combining the pieces they need.

An important property of components is that their implementation details should be largely irrelevant to the code consuming them. Where a component comes from, how it was implemented, and even which language it was written in should not matter, provided it satisfies the component's interface. This creates a boundary between independently developed pieces of software, allowing them to be composed into a single application without requiring a shared language, compiler, or implementation.

For example, consider a library that processes eCommerce purchases and spending. Rather than maintaining separate implementations for C, Python, JavaScript, and other languages, you could provide that functionality as a single component. Any environment capable of consuming the component could then use it, allowing the same implementation to be shared across languages and reducing the cost of maintaining multiple versions.

## Modules

Modules are the second level of Bracket's organizational hierarchy and the primary construct for organizing and abstracting code. They are somewhat similar to static namespaces in other languages, but provide a more explicit interface through signatures that define what is exposed to the outside.

Modules are best thought of as libraries, although not every module necessarily serves that purpose. Some may provide a collection of related functionality, while others simply serve as a place to organize code. Modules can exist at the top level, inside a component, or within another module.

Declaring a module is straightforward:

```bra
module ModuleName {
  // contents of the module
}
```

Each module has a strict, signature based interface that separates its public API from its implementation details. This allows modules to encapsulate functionality without exposing everything they contain.

Modules can also contain top-level code, which is executed once per program when the module is included. Initialization happens in dependency order, ensuring that a module's dependencies are initialized before the module itself.

### Top Level Statements

Most constructs in Bracket are expressions, but a small number of features don't fit naturally into that model and are instead expressed as statements. These statements are restricted to the top level of a module. The `expose`, `abstract`, and `from` statements are also permitted at the top level of a component, but none of these statements can appear elsewhere.

#### From / Include

The first of these is the `from` statement, which is used to include modules and components from an external source. Its syntax is:

```bra
from "source" include Identifier
```

Here, `Identifier` refers to a module or component defined within the specified source. Including a module or component links it into your program, making the items exposed through its signature available to the rest of your code.

#### Expose

The second statement is `expose`, which controls what is made available outside a module or component. By default, everything in Bracket is private to its enclosing module, meaning that values, types, and submodules cannot be accessed externally unless they are explicitly exposed.

There are several ways to use `expose`, depending on what you want to make public:

```bra
expose <let-expression> // Exposes the bindings declared in the let expression
expose <type-declaration> // Exposes the types declared in the declaration
expose <submodule-declaration> // Exposes a submodule

expose {
  module <identifier>, // Exposes a previously declared module
  type <identifier>,   // Exposes a previously declared type
  <identifier>         // Exposes a previously declared value
}
```

The first three forms expose declarations directly, while the final form allows you to expose existing declarations by name. This gives you control over a module's public interface without requiring its entire implementation to be accessible.

#### Abstract

The third statement is `abstract`, which exposes a type outside its enclosing module without exposing its implementation. This allows modules to define **abstract data types**, where consumers can use a type without needing to know how it is represented or how it works internally.

The statement takes the following form:

```bra
abstract <type-identifier>
```

This provides a way to expose a type while keeping control over how it can be constructed and manipulated, allowing its implementation to remain encapsulated within the defining module.

#### Type Declarations

The final category of top-level statements is type declarations, which are used to define new types within a module. Type declarations are covered in greater detail in the [Type System Section](./typeSystem.md).

#### Expression Statements

Nearly every construct in Bracket is an expression, meaning it produces a value and can be composed with other expressions. At the top level of a module, however, expressions can also be used as statements. These are called **expression statements** and allow an expression to be evaluated independently of a larger expression. In this context, the expression's return value is discarded and ignored.

You can read more about Bracket's expression system in the [Expression Section](./expressions.md).

## Linking

Linking in Bracket works a little differently than in most programming languages. While we won't go into the implementation details here, it's worth understanding the general approach.

In traditional languages, linking typically happens after code generation, where each source file is compiled independently and the resulting code is combined into a final program. Bracket takes a different approach: rather than treating files as the units of compilation, it extracts modules from sources and uses them to construct two separate representations of the program.

The first is the **program structure tree**, which describes how the program is organized through its components and modules. For example:

```bra
Component {
  name: String,
  body: [
    Component { ... },
    Module { ... }
  ],
  signature: Signature
}
```

This tree describes the hierarchy of the program and is used by Bracket's build system to orchestrate compilation and manage tasks such as incremental compilation.

The second representation consists of **module descriptions**, which are stored in a global pool and describe the shape and interface of each module independently of the program structure tree.

By constructing these representations during parsing, Bracket can provide linking semantics similar to those of bundled languages, where the program's structure and dependencies are known upfront. This avoids surprising or hidden linking behavior while retaining the performance and incremental compilation benefits typically associated with languages that defer linking until after code generation.