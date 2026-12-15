---
layout: default
title: Components
permalink: /components/
draft: false
---

# Components

Components are the outer boundary of a Bracket program. They are how separate pieces of software (possibly written in different languages) fit together without sharing inner details or source code.

## The interface is the contract

Think of a component's interface as having two sides:

- **Exports**: what the component provides. These are the types, functions, and modules marked `expose`.
- **Imports**: what the component needs. These are the things it pulls in with `from`, plus any capabilities the host provides.

If something is not `exposed`, the outside world cannot use it. If something is not `included`, the component cannot use it. Nothing else from the host is available unless it appears in the interface, which is what makes components a good fit for sandboxing.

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

Here, `Logger` is the component. `Logger` is also the module that forms its public interface. The enum and the function are exposed, and everything else is internal. The component needs nothing from the outside. A component that uses it imports that interface:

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

Here, `App` includes `Logger` and exposes `Main`. It can use `Logger`, but it cannot reach anything else unless that capability is also included.

## How components fit together

At a high level, the model is simple:

1. You write a component and decide what it exposes.
2. The compiler turns that exposed surface into a contract other components can fulfill or consume.
3. Another component can be written against that contract.
4. When the program is assembled, the two interfaces are connected. Values that cross the boundary are translated into a form both sides understand.

Components are useful for three reasons: a component can be written once and used from several languages, it can be replaced without rebuilding the rest of the program, and its interface makes dependencies visible without requiring anyone to read the implementation.

These benefits are not free. Inside a component, modules are how you organize code and build libraries. That is what modules are for, and the component is the boundary around them. When you want to ship something reusable, the component is the package, and its modules are the internal structure. The boundary is less flexible than ordinary code inside a program. It has to be described in a way that both sides understand, and some language features do not cross it cleanly. The usual way to write that description is with an **IDL**.

## What is an IDL?

An interface definition language (IDL) is a language for describing a contract between software components: what each side promises and what each side may assume about the other.

The problem an IDL solves is simple. Two pieces of software are built by different teams, possibly in different languages, possibly at different times. They need to agree on a contract. If they agree on source code, they are coupled to the same language and compiler. If they agree on a fixed representation, they are coupled to a particular layout and calling convention. An IDL is the middle ground: a small, typed, language-neutral description that both sides can compile against. How exactly the IDL handles data crossing its boundary is left to shared convention, and isn't too important for our purposes.

## WIT

WIT is the interface definition language for the WebAssembly component model. It is a good example of an IDL because it is deliberately small.

WIT describes:

- **Interfaces**: named groups of types and functions. An interface is a single-focus contract, like "a logger" or "a file system."
- **Worlds**: the complete set of imports and exports for a component. A world says what a component provides and what it needs.
- **Resources**: opaque handles to things that have identity and cannot simply be copied, such as a file, a connection, or a database. The other side can use a resource through its operations, but cannot inspect its representation.
- **A small set of data types**: primitives, records, variants, lists, options, results, and a few others. These are the shapes that can be described without committing to a particular language's representation.

If you've ever used a REST API, the idea is fairly similar. The API describes the available operations and data structures, not how the server actually implements them.

A world is essentially the full API surface of a service, describing everything it exposes and everything it depends on. A package is more like the server itself, which can expose several smaller APIs or worlds.

WIT deliberately leaves out things that would make the boundary leak implementation details. It has no user-defined generics, no first-class functions or closures, no exceptions, and no shared memory. Those features are useful inside a language, but they do not have a portable meaning across languages.

That does not mean they cannot cross at all. A closure, for example, can be represented as a resource with an operation, and the other side can call it without knowing it was a closure. The resource is the shared representation, and each language translates to and from it. These are the key ideas that Bracket borrows.

## How Bracket matches the idea

Part of the power of Bracket is that its type system is built from a relatively small set of primitives and is heavily modeled around the WIT IDL. This means Bracket already has most of what it needs to generate and lower this IDL automatically. Its type system provides the necessary building blocks in the form of records, tuples, ADTs, options, results, type aliases, abstract types, and functions, while a component's `expose` surface already describes its interface. This makes it relatively straightforward for Bracket to generate the IDL needed to communicate with other components, allowing components to be both consumed and produced from Bracket with very little friction.

But, we still need the IDL, because there is no guarantee that the consumer is Bracket. A component might be consumed by C, Rust, or a host runtime. We enforce the same restrictions for orthogonality (the boundary should look the same regardless of who is on the other side). Anything different would just be an optimization.

The important part is that the boundary is a close subset of Bracket, not a different language. It leaves out only a few things, because Bracket was designed with this boundary in mind and does not have higher-level concepts like traits. Inside a component, you can use the full type system. At the boundary, only the parts that have a clear, stable meaning are allowed.

The boundary can describe:

- primitive values such as numbers, booleans, characters, and strings
- tuples and records
- ADTs, including `Option` and `Result`
- lists and arrays
- type aliases
- abstract types, which cross as opaque handles
- named functions

The boundary does not try to describe everything. Some features stay inside the component:

- **Parametric polymorphism** is useful within a component, but it cannot cross the component boundary. Types must be fully concrete at the boundary, meaning polymorphic functions need to be instantiated with concrete types before they can be exposed. The exception is ADT-style polymorphism through tagged unions, where a value can represent one of several variants and the receiving side can match against them. This keeps component interfaces relatively simple and makes them much easier for other languages to consume.
- **Refinements** are promises about values, such as "this index is in bounds." Inside a component, the compiler can use them to prove safety. At the boundary, they become part of the contract where either the caller proves the condition, or the component checks it when the call arrives. Other languages need to respect the contract without understanding Bracket's refinement system.
- **First-class functions and closures** are values in Bracket, but they do not have a portable meaning across a component boundary. A closure may capture state that the other side cannot see. The boundary uses named functions instead.
- **References and shared mutation** do not cross directly. Components do not share memory. Plain data is copied, and state that needs identity is represented by an abstract type and accessed through operations. You can emulate a lot of this with resources (much like classes) where the resource owns the state, and the other side interacts through its operations. This keeps the boundary safe and keeps each side's representation private.
- **The numeric hierarchy** is richer than a boundary needs. A boundary type has to be a concrete numeric type, such as a 32-bit integer or a 64-bit float. Inside the component, you can still write code that works with the more general numeric types, but the boundary just has to pick a concrete representation.
- **Recursive types** need a finite representation, but that does not mean they cannot cross. Indirections could be inserted so the other side sees a finite structure, but that is merely an implementation detail.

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

## Why Bracket doesn't define a stronger IDL

You might wonder why Bracket does not just define a full IDL of its own. The reason is neutrality. Bracket wants to stay independent of the execution environment, and the exact way an interface is described is an implementation detail of the surrounding tooling. If Bracket defined a strong IDL here, it would effectively be defining a second language inside the language. Instead, Bracket treats the IDL as something it consumes: it can generate a description for its own components and read the description of a foreign one, but the shape of that description belongs to the host or toolchain.
