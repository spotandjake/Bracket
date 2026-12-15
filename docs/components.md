---
layout: default
title: Components
permalink: /components/
draft: false
---

# Components

Components are the outer boundary of a Bracket program. They are how separate pieces of software (possibly written in different languages) fit together without sharing inner details or source code.

## Components and Modules

Bracket has two ways to organize code: modules and components. They are easy to confuse because both can contain code and both can be nested.

A **module** is a namespace. It groups related types and functions and controls what is visible through `expose`. Modules are resolved at compile time and have no independent existence at runtime. They are how you organize code inside a program.

A **component** is a boundary. It is the unit that can be developed, distributed, and connected to other software independently. A component has an interface: the things it exposes to the outside and the things it needs from the outside. Everything else is private.

## The interface is the contract

A component's interface has two sides:

- **Exports**: what the component provides. These are the types, functions, and modules marked `expose`.
- **Imports**: what the component needs. These are the things it pulls in with `from`, plus any capabilities the host provides.

If something is not exported, the outside cannot use it. If something is not imported, the component cannot use it. There is no ambient access to anything else from the host unless it appears in the interface, which is why components make a good fit for sandboxing.

```bra
component Logger {
  expose module Logger {
    expose enum Level { Debug, Info, Warn, Error }

    expose let log = func (level: Level, message: String) => {
      // ...
    }
  }
}
```

Here, `Logger` is the component. `Logger` is also the module that forms its public interface. The enum and the function are exported; everything else is private. The component needs nothing from the outside. A component that uses it imports that interface:

```bra
component App {
  expose module Main {
    from "logger" include Logger

    expose let run = func () => {
      Logger.log(Logger.Info, "hello")
    }
  }
}
```

That is the whole capability model, as expressed through the type system.

## How components fit together

At a high level, the model is simple:

1. You write a component and decide what it exposes.
2. The compiler turns that exposed surface into a description other components can use.
3. Another component can be written against that description.
4. When the program is assembled, the two interfaces are connected. Values that cross the boundary are translated into a form both sides understand.

Components are useful for three reasons: a component can be written once and used from several languages; it can be replaced without rebuilding the rest of the program; and its interface makes dependencies visible without requiring anyone to read the implementation.

These benefits are not free. A component boundary is less flexible than ordinary code inside a program. The boundary has to be described in a way that both sides understand, and some language features do not cross it cleanly. One way of expressing this idea is through an **IDL**.

## What is an IDL?

An interface definition language (IDL) is a language for describing a contract between software components on what each "side" promises and what each may assume about each other.

The problem an IDL solves is simple. Two pieces of software are built by different teams, possibly in different languages, possibly at different times. They need to agree on a contract. If they agree on source code, they are coupled to the same language and compiler. If they agree on a fixed representation, they are coupled to a particular layout and calling convention. An IDL is the middle ground: a small, typed, language-neutral description that both sides can compile against. How exactly the IDL handles data crossing its boundary is left to shared convention, and isn't too important for our purposes.

## WIT

WIT is the interface definition language for the WebAssembly component model. It is a good example of an IDL because it is deliberately small.

WIT describes:

- **Interfaces**: named groups of types and functions. An interface is a single-focus contract, like "a logger" or "a file system."
- **Worlds**: the complete set of imports and exports for a component. A world says what a component provides and what it needs.
- **Resources**: opaque handles to things that have identity and cannot simply be copied, such as a file, a connection, or a database. The other side can use a resource through its operations, but cannot inspect its representation.
- **A small set of data types**: primitives, records, variants, lists, options, results, and a few others. These are the shapes that can be described without committing to a particular language's representation.

WIT deliberately leaves out things that would make the boundary leak implementation details. It has no user-defined generics, no first-class functions or closures, no exceptions, and no shared memory. Those features are useful inside a language, but they do not have a portable meaning across languages. These are the key ideas that Bracket borrows.

## How Bracket matches the idea

Bracket does not need a separate IDL for Bracket-to-Bracket components. Its type system already has the raw material: records, tuples, ADTs, options, results, type aliases, abstract types, and functions. The `expose` surface of a component is already a description of its interface. The compiler can present that description in a WIT-like form if a component needs to talk to another language.

The important part is that the boundary is a subset of Bracket, not the whole language. Inside a component, you can use the full type system. At the boundary, only the parts that have a clear, stable meaning are allowed.

The boundary can describe:

- primitive values such as numbers, booleans, characters, and strings;
- tuples and records;
- ADTs, including `Option` and `Result`;
- lists and arrays;
- type aliases;
- abstract types, which cross as opaque handles;
- named functions.

The boundary does not try to describe everything. Some features stay inside the component:

- **Generics** are useful inside a component, but a boundary needs concrete types. A generic function can be used with the concrete types that appear at the boundary, or it can be hidden behind an abstract type. A boundary that exposed arbitrary generics would be much harder for other languages to consume.
- **Refinements** are promises about values, such as "this index is in bounds." Inside a component, the compiler can use them to prove safety. At the boundary, they become part of the contract: either the caller proves the condition, or the component checks it when the call arrives. Other languages do not need to understand Bracket's refinement system; they just need to respect the contract.
- **First-class functions and closures** are values in Bracket, but they do not have a portable meaning across a component boundary. A closure may capture state that the other side cannot see. The boundary uses named functions instead. If you need a callback, you model it as an abstract type with an operation, and pass a handle to it.
- **References and shared mutation** do not cross directly. Components do not share memory. Plain data is copied; state that needs identity is represented by an abstract type and accessed through operations. This keeps the boundary safe and keeps each side's representation private.
- **The numeric hierarchy** is richer than a boundary needs. A boundary type has to be a concrete numeric type, such as a 32-bit integer or a 64-bit float. Inside the component, you can still write code that works with the more general numeric types; the boundary just has to pick a concrete representation.
- **Recursive types** need a finite representation. A recursive type can cross if the recursion is broken by a list, an option, or an opaque handle; a directly recursive structure has no finite boundary representation.

None of these restrictions are meant to make Bracket smaller. They are what makes the boundary usable from other languages, and what makes it possible to replace one side without knowing how the other is implemented.

## A small example

The `Logger` component from earlier exposes a type and a function. The same interface, described in a WIT-esque way, looks like this:

```wit
interface logger {
  enum level { debug, info, warn, error }
  log: func(severity: level, message: string);
}

world logger-api {
  export logger;
}
```

The details are not important. The underlying idea is that of a named interface with a type and a function, and a world that exports it. A component written in another language can implement or consume that interface without knowing anything about Bracket's internal types.

The `App` component from earlier is the consumer: it imports `Logger` and exports `Main`. The implementation of `Logger` can be Bracket, C, Rust, or anything else that can speak the interface. The implementation of `App` does not need to know which.
