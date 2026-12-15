# Bracket

Authors:
* Jake Follest - 0797420
* Liam Clinton - 0809316
* Paul Olteanu - 0843576

- [Bracket](#bracket)
  - [Philosophy \& Motivation](#philosophy--motivation)
    - [Design Philosophy](#design-philosophy)
    - [Mission Statement](#mission-statement)
  - [Sandboxing \& Execution model](#sandboxing--execution-model)
    - [Capability-Based Access](#capability-based-access)
    - [Data Abstraction](#data-abstraction)
    - [Code and Data Separation](#code-and-data-separation)
    - [Security Boundaries](#security-boundaries)
  - [Program Structure](#program-structure)
    - [Sources](#sources)
    - [Components](#components)
    - [Modules](#modules)
      - [Top Level Statements](#top-level-statements)
        - [From / Include](#from--include)
        - [Expose](#expose)
        - [Abstract](#abstract)
        - [Type Declarations](#type-declarations)
        - [Expression Statements](#expression-statements)
    - [Linking](#linking)
  - [Components In Depth](#components-in-depth)
    - [The interface is the contract](#the-interface-is-the-contract)
    - [How components fit together](#how-components-fit-together)
    - [What is an IDL?](#what-is-an-idl)
    - [WIT](#wit)
    - [How Bracket matches the idea](#how-bracket-matches-the-idea)
    - [A small example](#a-small-example)
    - [Why Bracket doesn't define a stronger IDL](#why-bracket-doesnt-define-a-stronger-idl)
  - [Scoping](#scoping)
    - [Module Closures](#module-closures)
    - [Function Closures](#function-closures)
    - [Recursion](#recursion)
    - [Shadowing](#shadowing)
  - [Expressions](#expressions)
    - [General](#general)
      - [use](#use)
      - [assert](#assert)
      - [fail](#fail)
    - [Iteration](#iteration)
    - [Control Flow](#control-flow)
    - [Function Constructs](#function-constructs)
      - [return](#return)
      - [Partial Application](#partial-application)
    - [Operators](#operators)
    - [Literals](#literals)
    - [Let Binds](#let-binds)
  - [Patterns](#patterns)
    - [Wildcard Patterns](#wildcard-patterns)
    - [Named Bindings](#named-bindings)
    - [Or Patterns](#or-patterns)
    - [Alias Patterns](#alias-patterns)
    - [Tuple Patterns](#tuple-patterns)
    - [Record Patterns](#record-patterns)
    - [Constructor Patterns](#constructor-patterns)
    - [Literal Patterns](#literal-patterns)
      - [Chars, Numbers, Booleans, and Strings](#chars-numbers-booleans-and-strings)
      - [Lists and Arrays](#lists-and-arrays)
  - [Functions](#functions)
    - [Naming Functions](#naming-functions)
    - [Types](#types)
    - [Braces \& Returns](#braces--returns)
    - [Labels \& Defaults](#labels--defaults)
    - [More Complex Features](#more-complex-features)
      - [Recursion](#recursion-1)
      - [Higher-Order Functions](#higher-order-functions)
      - [Composition](#composition)
      - [Partial Application](#partial-application-1)
  - [Numbers](#numbers)
    - [The Type Hierarchy](#the-type-hierarchy)
    - [Coercion](#coercion)
    - [What This Gets Us](#what-this-gets-us)
  - [Errors](#errors)
    - [Result](#result)
    - [Option](#option)
    - [Panic](#panic)
    - [Exception Handling](#exception-handling)
  - [Types](#types-1)
  - [The Type System](#the-type-system)
  - [Basic Types](#basic-types)
    - [Tuples](#tuples)
    - [Records](#records)
    - [Algebraic Data Types](#algebraic-data-types)
    - [Functions](#functions-1)
    - [Type Definitions](#type-definitions)
    - [Primitives](#primitives)
  - [Key Concepts](#key-concepts)
    - [Polymorphism](#polymorphism)
    - [Recursive Types](#recursive-types)
    - [Refinements](#refinements)
    - [Expansion \& Arrays](#expansion--arrays)
    - [Type Hierarchies](#type-hierarchies)
  - [Type Inference](#type-inference)
    - [How Inference Works](#how-inference-works)
    - [Module Boundaries](#module-boundaries)
    - [Errors and Diagnostics](#errors-and-diagnostics)
  - [Program Example](#program-example)

<div style="page-break-after: always"></div>

## Philosophy & Motivation

**The simple language that just works.**

Bracket is a multi-paradigm, high-level compiled programming language designed to make expressive, safe programming approachable without sacrificing power.

Bracket takes ideas from academic programming language research and brings them into everyday development. Features like refinement types, algebraic data types, exhaustive pattern matching, and composable components are made approachable and intuitive.

Bracket draws inspiration from functional and logic-oriented languages while embracing the practicality of imperative and procedural programming. Its goal is simple: give developers powerful abstractions that feel natural to use and don't require a dictionary to understand.

**Focus on solving problems, not fighting abstractions.**

### Design Philosophy

Bracket is built around small set of fundamental principles:

- **Safety without complexity:** Strong static typing and extensive type inference provide meaningful correctness guarantees without requiring excessive annotations or manual proofs.
- **Expressiveness without the kitchen sink:** Powerful language features should be accessible through simple, consistent abstractions. More expressive code doesn't have to mean more complicated.
- **Practicality above all:** Every paradigm has its place. Bracket makes it natural to use the right approach for the problem at hand.
- **Consistency by design:** Language constructs should work together predictably, with minimal special cases and unnecessary complexity.
- **Composition is king:** Programs should be built from small, reusable pieces with explicit interfaces and well-defined boundaries.
- **Less is better:** Powerful features shouldn't come at the cost of developers needing a dictionary to navigate it's features. A small, coherent set of concepts can go a long way.

### Mission Statement

Bracket isn't intended to be a direct successor to any one language. Instead, we take powerful ideas from across programming language research, strip away the unnecessary complexity, and bring what's left into a cohesive, practical language.

We believe great language features shouldn't be confined to academic research or buried beneath layers of complexity. They should just work.

<div style="page-break-after: always"></div>

## Sandboxing & Execution model

Bracket takes a different approach to sandboxing than most languages. Rather than defining a concrete execution environment and relying on external restrictions, Bracket uses an abstract execution model that fundamentally limits what programs can express.

This approach is heavily inspired by WebAssembly, particularly its type system, function model, and garbage-collected references, but isn't tied to WebAssembly as a platform. Instead, Bracket adopts similar abstractions while leaving their implementation to the compiler and runtime.

By defining operation semantics and implementation guarantees rather than prescribing how programs must execute, Bracket gives compilers considerable freedom without compromising safety.

There are three major aspects of this design that make Bracket particularly well suited for sandboxing.

### Capability-Based Access

By default, Bracket exposes no system-level constructs or calls to the user. I/O does not exist as an intrinsic capability of the language. Instead, we provide two ways of describing interfaces: components and host functions.

If you want to learn more about components, see the [Components section](#components-in-depth).

Rather than allowing programs to access system functionality directly, we expect the host environment to provide exactly the capabilities a program needs. For example, if a program needs to read a file, the host must provide a function that allows it to do so. Without that capability, the program simply has no way to perform the operation. This is a capability model built directly into the language, where access to functionality is explicitly provided rather than implicitly available.

### Data Abstraction

Bracket doesn't expose raw memory addresses, pointers, or concrete object layouts. Instead, developers work with abstract objects through defined interfaces, leaving their representation entirely to the compiler and runtime. Importantly, objects aren't guaranteed to correspond to any particular memory allocation, or even to exist in memory at all. Implementations might use WebAssembly GC, specialized allocation strategies, or eliminate allocations entirely through optimization.

By keeping memory representation outside the language, Bracket can prevent entire classes of memory-safety vulnerabilities, including buffer overflows and many forms of heap and stack corruption.

### Code and Data Separation

All functions in Bracket are known at compile time. The language doesn't provide mechanisms for dynamically generating arbitrary executable code or manipulating executable memory.

Functions are part of the program's abstract structure rather than arbitrary regions of memory that programs can modify. An implementation might use a separate, unwriteable code section or rely on the guarantees of its execution platform. The important part is that programs cannot treat arbitrary data as executable instructions.

### Security Boundaries

Of course, none of these properties should be treated as a perfect security boundary on their own. The runtime and host environment are still responsible for enforcing isolation, and vulnerabilities in those systems can undermine the guarantees the language provides.

Bracket's design instead focuses on reducing the number of things that need to be secured in the first place. By restricting external capabilities and keeping memory and code representations outside the language, we make many traditionally dangerous operations impossible to express.

The result is a language designed with sandboxing as a fundamental property rather than an additional feature. Bracket is particularly well suited for running untrusted code because programs have limited access to external resources and cannot arbitrarily manipulate memory or executable code.

## Program Structure

When writing code in any programming language the first problem you'll encounter is how do you structure your program and organize your code? Bracket tries to solve this problem by keeping things simple and uniform with a small number of utilities and patterns.

### Sources

In most languages, you start by organizing your code into files; Bracket, however, takes a different approach, and the compiler doesn't actually know about files. Instead, we have abstract sources. So what is a source and how is it different? A short description is that a source is like a container that contains a textual representation of your code. It could be a file, a URL, or even a database connection, as long as the compiler is provided with the needed tools to understand it is left with to build the system.

So, does Bracket have files then? Kind of, you have to put your code somewhere; but the main difference is that while most compilers compile files, we compile program constructs (`modules` & `components`) which come from files. This separation is really important for correctness, and the semantic differences have a meaningful impact on how you should read and interpret a program. Bracket will never arbitrarily access random files on your disk unless you specifically tell it the location of a source and to look there.

### Components

Components are the highest level construct in Bracket's organizational hierarchy. Every program is built around a component. For a more detailed explanation of what components are and how they work, see the [Component Section](#components-in-depth). The goal here is simply to establish their place in the structure of a Bracket program.

Most Bracket programs will only contain a single component, typically named `Program` or named after the project itself. If you don't explicitly declare one, the compiler will automatically wrap your entry module in a component called `Program` for distribution.

Components are designed to provide reusable, language-independent definitions of software packages. Rather than building applications by collecting language specific libraries through a package manager, Bracket aims to make application development a matter of composing smaller, independent components. Each component can provide a distinct piece of functionality, with applications built by selecting and combining the pieces they need.

An important property of components is that their implementation details should be largely irrelevant to the code consuming them. Where a component comes from, how it was implemented, and even which language it was written in should not matter, provided it satisfies the component's interface. This creates a boundary between independently developed pieces of software, allowing them to be composed into a single application without requiring a shared language, compiler, or implementation.

For example, consider a library that processes eCommerce purchases and spending. Rather than maintaining separate implementations for C, Python, JavaScript, and other languages, you could provide that functionality as a single component. Any environment capable of consuming the component could then use it, allowing the same implementation to be shared across languages and reducing the cost of maintaining multiple versions.

### Modules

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

#### Top Level Statements

Most constructs in Bracket are expressions, but a small number of features don't fit naturally into that model and are instead expressed as statements. These statements are restricted to the top level of a module. The `expose`, `abstract`, and `from` statements are also permitted at the top level of a component, but none of these statements can appear elsewhere.

##### From / Include

The first of these is the `from` statement, which is used to include modules and components from an external source. Its syntax is:

```bra
from "source" include Identifier
```

Here, `Identifier` refers to a module or component defined within the specified source. Including a module or component links it into your program, making the items exposed through its signature available to the rest of your code.

##### Expose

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

##### Abstract

The third statement is `abstract`, which exposes a type outside its enclosing module without exposing its implementation. This allows modules to define **abstract data types**, where consumers can use a type without needing to know how it is represented or how it works internally.

The statement takes the following form:

```bra
abstract <type-identifier>
```

This provides a way to expose a type while keeping control over how it can be constructed and manipulated, allowing its implementation to remain encapsulated within the defining module.

##### Type Declarations

The final category of top-level statements is type declarations, which are used to define new types within a module. Type declarations are covered in greater detail in the [Type System Section](#types).

##### Expression Statements

Nearly every construct in Bracket is an expression, meaning it produces a value and can be composed with other expressions. At the top level of a module, however, expressions can also be used as statements. These are called **expression statements** and allow an expression to be evaluated independently of a larger expression. In this context, the expression's return value is discarded and ignored.

You can read more about Bracket's expression system in the [Expression Section](#expressions).

### Linking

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

## Components In Depth

Components are the outer boundary of a Bracket program. They are how separate pieces of software (possibly written in different languages) fit together without sharing inner details or source code.

### The interface is the contract

Components have a signature that includes a set of imports and a set of exports. Exports are the things `exposed` to the outside world from the component, and imports are the things `included` from the host.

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

### How components fit together

At a high level, the model is simple:

1. You write a component and decide what it exposes.
2. The compiler turns that exposed surface into a contract other components can fulfill or consume.
3. Another component can be written against that contract.
4. When the program is assembled, the two interfaces are connected. Values that cross the boundary are translated into a form both sides understand.

Components are useful for three reasons: a component can be written once and used from several languages, it can be replaced without rebuilding the rest of the program, and its interface makes dependencies visible without requiring anyone to read the implementation.

These benefits don't come for free. Within a component, modules are used to organize code and build libraries. That's their purpose, while the component itself provides the boundary around them. When you want to ship something reusable, the component is the package and its modules make up its internal structure.

This boundary is less flexible than ordinary code within a program. Both sides need to agree on how they communicate, and not all language features translate cleanly across it. Typically, this interface is described using an IDL.

### What is an IDL?

An interface definition language (IDL) is a language for describing a contract between software components: what each side promises and what each side may assume about the other.

The problem an IDL solves is simple. Two pieces of software are built by different teams, possibly in different languages, possibly at different times. They need to agree on a contract. If they agree on source code, they are coupled to the same language and compiler. If they agree on a fixed representation, they are coupled to a particular layout and calling convention. An IDL is the middle ground: a small, typed, language-neutral description that both sides can compile against. How exactly the IDL handles data crossing its boundary is left to shared convention, and isn't too important for our purposes.

### WIT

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

### How Bracket matches the idea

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
- **Refinements** are promises about values, such as "this index is in bounds." Inside a component, the compiler can use them to prove safety and restrict what values are valid. At the component boundary, however, refinements must be broad enough to accommodate the same range of values as the underlying types. This means refinements cannot be relied upon as part of the interface contract in the same way they can within a component. The receiving side only needs to understand the underlying type, not Bracket's refinement system.
- **First-class functions and closures** are values in Bracket and can cross component boundaries as resources. Rather than exposing their underlying implementation or captured state, they are passed through an interface that allows the receiving side to use them without needing to understand how they are implemented. This allows components to exchange functions and closures while keeping their internal state and implementation details encapsulated.
- **References and shared mutation** do not cross directly. Components do not share memory. Plain data is copied, and state that needs identity is represented by an abstract type and accessed through operations. You can emulate a lot of this with resources (much like classes) where the resource owns the state, and the other side interacts through its operations. This keeps the boundary safe and keeps each side's representation private.
- **The numeric hierarchy** is richer than a boundary needs. A boundary type has to be a concrete numeric type, such as a 32-bit integer or a 64-bit float. Inside the component, you can still write code that works with the more general numeric types, but the boundary just has to pick a concrete representation.

### A small example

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

### Why Bracket doesn't define a stronger IDL

You might wonder why Bracket does not just define a full IDL of its own. The reason is neutrality. Bracket wants to stay independent of the execution environment, and the exact way an interface is described is an implementation detail of the surrounding tooling. If Bracket defined a strong IDL here, it would effectively be defining a second language inside the language. Instead, Bracket treats the IDL as something it consumes: it can generate a description for its own components and read the description of a foreign one, but the shape of that description belongs to the host or toolchain.


## Scoping

Scoping in Bracket follows a model you may be familiar with if you've worked with a language like JavaScript or Python. Bracket is lexically scoped, meaning that variables are resolved based on the structure of your program rather than where a function happens to be called.

In Bracket, nothing is visible before it is declared. A module can be read from top to bottom, and bindings cannot be used before they are introduced. This helps keep code predictable and makes it easier to understand where values come from.

Bracket also allows variables to be captured from enclosing scopes. For example:

```bra
module Main {
  let a = 1;
  if (true) {
    print(a);
  }
}
```

Here, the compiler recognizes that `a` is being consumed from the parent scope and allows it. In practice, this means that Bracket resolves variables by traversing the structure of your program outwards through its enclosing scopes. Any binding visible from an enclosing scope is also visible within the nested scope.

While Bracket uses lexical scoping, we didn't discuss this much in class. The most intuitive way to understand this model is to think of it as having similar properties to dynamic scoping, as nested scopes can access bindings from their surrounding scopes. However, there is an important distinction: Bracket resolves these bindings based on the structure of the program at compile time, not the execution context at runtime.

### Module Closures

While modules don't actually have closures, they provide a useful way to think about how submodules can consume bindings from their parent module. A module can be thought of as accepting a static closure as part of its signature, containing all the bindings from its parent module that it needs to execute.

For example:

```bra
module Main {
  let a = 1;
  module B {
    print(a);
  }
}
```

The Bracket compiler can recognize that `a` in module `B` refers to the binding from its parent module, `Main`, and effectively packs that binding into a static closure for the submodule to use.

I say that modules don't actually have closures because, due to Bracket's compilation model, there is no special runtime logic needed to make this work. Instead, this static closure provides a way for modules to explicitly describe the bindings they depend on. This is also what allows Bracket to incrementally compile individual modules while still allowing them to consume data from their parent modules. If you're not familiar with closures, the Function Closures section below should help make this concept clearer.

### Function Closures

In Bracket, functions are also allowed to capture bindings from their parent scope. For example:

```bra
module Main {
  let five = 5;
  let addFive = func (a) => a + five;
}
```

The Bracket compiler recognizes that `five` in this example comes from the parent scope and automatically captures a binding to it in a closure.

A closure is essentially a special object that gets associated with a function and carries the values it needs from its surrounding scope. This allows the function to continue accessing those values even when it's passed somewhere else and executed outside of the scope where it was originally defined.

Function closures are a powerful concept that enables many forms of function composition and construction, making it easier to build reusable functional code.

### Recursion

Recursion and mutual recursion are two special cases in Bracket's scoping rules. Normally, when resolving a binding, Bracket looks outwards through the enclosing scopes until it finds a matching declaration. However, when resolving a recursive declaration, we need to account for the binding currently being defined.

For ordinary recursion, this is relatively simple. When recursion is not enabled, the compiler ignores the binding currently being defined during lookup. When recursion is enabled, the current binding is included, allowing the declaration to refer to itself.

Mutual recursion makes this a little more complicated. Instead of including only the current binding, the compiler includes all bindings that are part of the same `and` declaration chain. This allows those bindings to reference each other, enabling mutually recursive definitions.

### Shadowing

Shadowing might be a concept you aren't very familiar with, but it helps solve one of the more common problems in programming. Because Bracket encourages you to write code in a functional style and avoid mutation, variable lifetimes are often much shorter. When you need to change a value, you will often create a new variable rather than modifying the existing one.

In some languages, this can become a challenge because you end up with multiple versions of the same value, each requiring a different name. Shadowing solves this by allowing you to rebind a name to an entirely new declaration. For example:

```bra
module Main {
  let a = 1
  let a = "string" // A completely different binding, the older a is no longer accessible
}
```

In the example above, the second declaration of `a` creates a completely new binding that hides, or *shadows*, the original `a`. The two bindings are entirely independent, and the original is no longer accessible by that name.

At first, this might seem like it could create readability problems, but in practice, you'll likely find that these issues are less common than you might expect. Because variables tend to have shorter lifetimes, reusing names often makes code easier to follow. More importantly, shadowing helps prevent accidentally using an older version of a value when you intended to use the newer one. Since the previous binding is no longer accessible, it's much harder to accidentally operate on outdated state.

## Expressions

Compared to most languages, Bracket does a lot of work through expressions. Most operations are expressions - unless there's a good reason for them not to be. While some people may not like this, it greatly increases the composability of operations and makes the language highly orthogonal.

### General

#### use

The `use` expression allows you to bring values, types, and submodules from another module into the current scope.

It takes the form `use <module>.{ <items> }`, where each item can optionally be prefixed with a keyword indicating what kind of item it is. For example:

```
use Map.{ type HashMap, module Immutable, make }
```

This brings the HashMap type, Immutable submodule, and make binding into the current scope.

This is particularly useful when a module contains utilities that you want to use without repeatedly qualifying them with the module name.

#### assert

The `assert` expression can be used to test assumptions or establish constraints.

It takes the form `assert <expression>`, where `expression` is a condition. If the condition evaluates to `false`, execution fails with an assertion error; otherwise, evaluation continues.

In Bracket, `assert` is particularly useful because it can also establish refinements within the current context. This lets us make assumptions explicit and gives the compiler additional information to reason about, rather than relying on implicit assumptions.

#### fail

The `fail` expression can be used to panic and terminate program execution when an undesired state is reached.

It takes the form `fail <string>`, where the provided string is written to `stderr` immediately before execution is terminated. See the [errors section](#errors) for more details on how it works and when it should be used.

### Iteration

Bracket provides traditional `while` and `for` loops, along with `continue` and `break`, much like other C-style languages. However, iteration often relies on mutable state, which isn't always the best fit for Bracket's type system and programming style. Recursion is generally preferred for repeated computations, as it often leads to cleaner and more composable code, though loops remain useful when mutation is appropriate or an iterative approach makes the implementation simpler.

### Control Flow

Bracket's `if` expression is similar to standard C-style control flow. It can be written in the form of `if (<condition>) <expression>` or `if (<condition>) <expression> else <expression>`. Since `if` is an expression, it will return a value. `if` always returns void in the simple single sided case, and will implicitly return the expression associated with the `else` case otherwise.

Bracket doesn't have traditional `switch` statements. Instead, it provides the `match` expression, which serves a similar purpose while offering considerably more flexibility. Before reading this section, you may want to familiarize yourself with [patterns](#patterns), as they are fundamental to understanding matching.

A `match` expression begins with the `match` keyword and evaluates a value against a series of patterns. The first matching pattern determines which arm is evaluated. For example, to check whether a list is empty:

```
match (lst) {
  [] => print("isEmpty"),
  [head, ...lst] => print("Contains: " ++ toString(head))
}
```

Unlike traditional `switch` statements, patterns allow us to match against the structure of a value, rather than just its individual properties. When structural matching isn't enough, you can append `where <condition>` to a pattern to introduce an additional boolean check.

Match expressions never implicitly fall through, and are exhaustive, meaning the compiler checks that all possible cases are handled. This is particularly useful when working with algebraic data types, as adding a new variant can reveal matches that need updating. Since `match` is also an expression, every arm must produce a compatible type, with the selected arm's value becoming the result of the entire `match`. If you don't need to inspect a value, the `_` pattern can be used as a catch-all.

### Function Constructs

#### return

At a surface level, `return` in Bracket should be familiar to anyone coming from a C-style language, taking the form `return <expression>`. However, Bracket uses implicit returns by default, meaning the last expression in a function is automatically returned. Once you introduce an explicit return, Bracket requires every possible program path to end with one, ensuring that return behavior is always intentional and consistent.

#### Partial Application

While strange to hear, there are times when we want to evaluate some of an expression, but then wait to finish evaluating it later. Bracket supports this partial application via the `partial` keyword.

This is not be the most intuitive concept, and so more information on partial application can be found in the [Partial section](#partial-application-1).

### Operators

Bracket uses standard C-style math functions, though the precise semantics of our `Number` type needs to be considered around their implementation. Considering the length of the surrounding report and the banality of these implementations, we are omitting the exact semantics from our document.

We also borrow from C-style languages for comparison operators around booleans: `!=`, `<`, `>`, `<=`, `>=`, and `==`.

A note on `==`: when using this operator to test for equivalence, Bracket evaluates the expression through deep structural equality, going beyond check that the values themselves are equal.

When trying to access from an array, Bracket does that via `[x]` as a post-fix operator to the array. Indexing begins at 0, though this is behaving more like an alias to a function on arrays.

If trying to access a field in a record, Bracket does that via `.xyz` as a post-fix operator with the record.

### Literals

The different kinds of literals we have in Bracket are as follows:

- Bool, i.e boolean (`true`/`false`)
- Number, though with a lot of subtypes
- String
- char
- Array (`[> 1, 2, 3]`)
- List (`[a,b,c, ...spread]`)
- Functions; refer to the [`function` specification](#functions) for more details
- void

### Let Binds

Variables in Bracket are declared using a `let` binding expression. Yes, it's an expression that returns `void`. Keeping variable declarations as expressions helps maintain Bracket's orthogonality, allowing them to be used consistently alongside other expressions.

The simplest form of a let expression is `let a = b`, where `a` is the name of the binding and `b` is the value being assigned to it. You can also provide an explicit type constraint using `let a: Number = b` when you want to specify the expected type.

By default, bindings are immutable. If you need to modify a binding after its declaration, you can use the optional `mut` keyword, as in `let mut a = b`. We generally recommend avoiding mutation where possible, as it can introduce runtime bugs and make programs harder to reason about. Bracket is designed to make working with immutable data straightforward.

Finally, the and keyword allows you to declare multiple bindings within a single `let` expression, using the same syntax for each binding.

If you want to know more about Bracket's scoping semantics, check out the [scoping section](#scoping).


## Patterns

Patterns are a common functional programming concept used to destructure and analyze data. In Bracket, they can be used in parameter definitions, bindings, and match expressions to extract values or inspect their structure.

Bracket provides several forms of patterns, which can be composed together to perform deep structural checks with very little code.

### Wildcard Patterns

The wildcard pattern, represented by `_`, matches any value without binding it. It can be thought of as a hole in a pattern where the value doesn't matter.

### Named Bindings

A named binding is a pattern consisting of a single identifier, such as `v` or `result`. It matches any value and binds it to that name. Named bindings can also be combined with other patterns to extract individual components of a value.

### Or Patterns

Or patterns use the `|` operator to match against multiple alternatives. For example, `RGB(r, _, _) | RGBA(r, _, _, _, _)` matches either variant while binding its red component to `r`.

The important restriction is that any bindings must exist in both alternatives. This ensures that regardless of which pattern matches, the same variables are available.

### Alias Patterns

Alias patterns, also known as `as` patterns, allow you to bind a name to an entire value while also destructuring it. The use of the `as` keyword can be combined with any pattern. For example, `(red, green, blue) as color` destructures a tuple into its individual components while also binding the entire tuple to `color`.

You can also use `_ as b` to match any value and bind it to `b`, which is equivalent to a named binding pattern `b`.

### Tuple Patterns

Tuple patterns allow you to destructure tuples by matching each of their components individually. For example, given a color tuple such as `type Color = (Number, Number, Number)`, the pattern `(red, green, blue)` binds each component to its corresponding name.

### Record Patterns

Record patterns work similarly to tuple patterns, but allow you to destructure record types by field name. For example, `{ red, green, blue }` binds each field to its corresponding name.

Record patterns also support the spread operator (`...`), allowing you to ignore remaining fields. For example, `{ red, ..._ }` matches a record while only extracting its `red` field. By default, record patterns are exhaustive, requiring every field to be explicitly handled. This helps catch omissions when making changes to record types.

### Constructor Patterns

Constructor patterns allow you to match and destructure algebraic data types. For example, given the variant `RGB{ red: Number, green: Number, blue: Number }`, the pattern `RGB{ red, green, blue }` matches that variant and binds its fields.

Constructor patterns can be combined with other patterns to match their contents. For record variants, this means using an inline record pattern, while tuple variants require an inline tuple pattern. You can also use wildcard patterns to ignore the contents, such as `RGB(_, _, _)` for a tuple variant or `RGB{ ..._ }` for a record variant. Variants without associated data, such as `Red`, can simply be matched by their name.

### Literal Patterns

Bracket provides built-in patterns for its literal types. Some allow you to destructure values, while others simply let you match against specific literal values.

#### Chars, Numbers, Booleans, and Strings

These literal patterns mirror the syntax of their respective types and allow you to match specific values without destructuring them. They are particularly useful for matching simple cases, providing the equivalent of traditional switch statements. For example:

```bra
match (x) {
  1 => print("one"),
  2 => print("two"),
  _ => print("anything else")
};
```

#### Lists and Arrays

List and array patterns share nearly the same syntax except arrays use `[>` instead of `[`, for simplicity we'll use lists for the examples below.

The simplest list pattern is `[]`, which matches an empty list. You can also match specific elements using patterns such as `[a, b, c]`, which matches a list containing exactly three elements and binds each one.

Spread patterns (`...`) allow you to match a portion of a list while capturing the remainder. For example, `[head, ...tail]` binds the first element to `head` and the remaining list to `tail`. You can also match multiple elements before the spread, as in `[a, b, ...tail]`.

## Functions

Beyond Bracket's main program structure, functions are the core utility provided for organizing expressions and making them reusable. In fact, they're really the only utility provided. While Bracket isn't a purely functional language, it's heavily modelled after functional languages and their programming practices. As such, function composition, application, and recursion are some of the primary programming patterns you'll encounter throughout the language.

Functions in Bracket are **first-class values**. In other words, they're treated just like any other piece of data and can be stored in variables, passed to other functions, and returned as values. While this might seem novel or frightening to some people, most of the languages you're already using support first-class functions. Bracket just leans into it.

A function in Bracket can be defined like so:

```bra
func (x, y) => x + y;
```

At first glance, you may notice a few things are missing (for instance: names, types, braces, and a `return` statement). We'll cover all of those shortly.

### Naming Functions

This section may be somewhat misleading, as functions in Bracket don't actually have names. Instead, functions are just pieces of data, and they're bound to identifiers just like any other value. If we want a function we can refer to as `add`, we simply bind it to a variable of that name:

```bra
let add = func (x, y) => x + y;
```

The important distinction is that we're not explicitly naming the function, we're saying that `add` refers to it. This might seem like a minor difference, but it gives us some additional flexibility. For instance, if you wanted to "change its name" in the future, you could simply write `let sum = add;`.

### Types

Like most values in Bracket, function signatures are implicitly inferred from their implementation. In the previous example, we can establish that `x` and `y` must be `Numeric` because the `+` operator expects numeric inputs. We can also establish that the result of `+` is `Numeric`, so the function signature must satisfy `(Numeric, Numeric) => Numeric`. If you want to learn more about this process, please see our documentation on [Type Inference](#type-inference).

If you want to write the signature more explicitly, the following example shows all the syntax you'll need. Note that you don't need to write the signature twice or annotate everything, you can specify as much or as little as you want, and Bracket will infer the rest.

```bra
let add: (Number, Number) => Number = func (x: Number, y: Number): Number => x + y;
```

This example shows two ways of annotating a function. The first is a function signature, `(Number, Number) => Number`, applied directly to the binding. The second is annotating the parameters and return type on the function itself: `func (x: Number, y: Number): Number => x + y`.

Normally, you'd only annotate the function itself. Annotating the binding as well is useful when you want to constrain the type of `add` independently of the specific implementation assigned to it, for example in the case of `let sum: (Number, Number) => Number = add;`.

### Braces & Returns

In the examples above, you may have noticed that the function body contains no braces, unlike what you might expect coming from a traditional C-like language. The reason for this is that everything in Bracket is an expression (you can read more about this in our [Expressions](#expressions) section). As such, a function body is simply an expression that gets evaluated. This expression can be a basic expression, a block expression, or any other expression in the language, helping keep Bracket's syntax extremely orthogonal.

This raises some interesting questions about how returns work in Bracket. By default, Bracket uses **implicit returns**, meaning the result of the function body's expression is automatically returned. For instance:

```bra
func (a, b) => {
  1
}
```

This function will return `1`. If you want to return early from a function, you can use `return` explicitly. However, doing so disables implicit returns for that function, requiring every code path to end with an explicit `return` statement. This helps make return behavior more predictable and avoids mixing implicit and explicit returns within the same function.

### Labels & Defaults

Bracket also supports labelled parameters and default values. By default, all parameters in Bracket are positional, but they can also be referenced by name when calling a function. For example, using our previous `add` function, we could write `add(x=1, y=1)` or even mix positional and labelled arguments with `add(y=2, 2)` in which case the second parameter now refers to the first remaining positional argument `x`.

Once an argument is provided with a label, it gets bound to the corresponding parameter, and the remaining parameters are supplied in a first-come, first-served order.

To explicitly make a parameter labelled in Bracket, you must give it a default value. For example:

```bra
let contains = func (eq=func (a, b) => a == b, v, set) => ...
```

Here, `eq` has a default implementation that checks for standard equality, but callers can override it by providing their own implementation:

```bra
contains(eq=func (a, b) => a - b == 0, v, set)
```

This lets you provide sensible default behavior while still allowing callers to customize how a function operates.

If you want to make an argument truly optional, you can use the `None` variant of our `Option` type as its default value. This allows callers to omit the argument entirely while still giving the function an explicit way to represent the absence of a value.

### More Complex Features

Now that we understand the basics of how functions work in Bracket, it's time to explore what makes them so powerful. We'll look at higher-order functions, function composition, recursion, and partial application.

#### Recursion

Recursion is an important feature in Bracket. While we support traditional imperative iteration, our focus on reducing mutability means that recursion is often the preferred style of iteration. If you lean into it, you'll likely find that it leads to much cleaner code.

In Bracket, functions aren't recursive by default. This is an intentional design decision that helps prevent accidental recursion and name shadowing bugs.

For example, imagine you're writing a function called `toString` that uses the standard `toString` provided by Bracket:

```bra
let toString = func (v) => "Key: " ++ toString(v)
```

If recursion were implicit, this function would end up calling itself indefinitely rather than the standard library implementation, eventually causing a stack overflow.

By requiring recursion to be explicit, the previous example works as expected. If you do want a function to be recursive, you must place an `@recursive` attribute immediately above its implementation:

```bra
@recursive
let toString = func (v) => "Key: " ++ toString(v)
```

The `@recursive` attribute applies to the entire binding expression, which also allows mutually recursive functions to be defined using the standard `and` syntax for `let` bindings. For example:

```bra
@recursive
let a = func () => b()
and b = func () => a()
```

#### Higher-Order Functions

Higher-order functions are essentially the idea that, instead of only having functions consume data, we can also have functions consume other functions (because they're just data). For example, our standard library provides `List.forEach(func (e) => print(e), lst)`. Here, we pass a user-defined function that performs an operation (printing) on every element in the list.

This allows us to build APIs that users can extend with their own behavior rather than simply consume. Higher-order functions can also return other functions, allowing us to build even more flexible and reusable abstractions.

#### Composition

Function composition is the idea of combining multiple functions to produce a new operation. Rather than writing one large function that performs every step, we can break the problem into smaller functions and combine them together.

For example, imagine we have one function that converts a value to a string and another that wraps that string in quotes. We can combine these operations so that the output of the first function becomes the input of the second.

This makes it possible to build complex behavior from small, reusable pieces. It also encourages functions to have clear responsibilities, making code easier to understand, test, and maintain.

#### Partial Application

I'm probably going to lose some people here, as partial application is something most people aren't familiar with. The basic idea is that sometimes we know some of the arguments we want to pass to a function but need to wait before supplying the rest.

Bracket uses the `partial` keyword to express this. Here's an example:

```bra
let square = partial Number.pow(_, 2)
```

Here, `square` is a new function with the signature `(Number) => Number`. The `_` represents a hole, indicating that this argument will be supplied later, while `2` is already applied. In other words, we've taken a function that normally expects multiple arguments and created a new function that only needs the remaining argument.

While the use cases might not be immediately obvious, partial application is extremely useful when building larger abstractions or working with functions that take many arguments. For example, we can define a function to print an entire list with a single expression:

```bra
let printList = partial List.forEach(func (e) => print(e), _);
```

Or, if we want to define a function that applies a given operation to a specific list:

```bra
let iterList = partial List.forEach(_, lst);
```

In both cases, we're creating new functions by supplying some arguments upfront and leaving others to be provided later. This makes it easy to build reusable, composable behavior without having to introduce additional wrapper functions.

The best part is that partial application is handled entirely by the compiler, with no runtime overhead. You get the flexibility of creating new functions without paying the cost of constructing additional runtime abstractions.

## Numbers

Traditionally, numbers are one of the harder things to get right in programming languages. The reason for this is the enormous range of applications numbers are used for, and the different guarantees that each application requires.

Sometimes numbers are used for relatively simple things, such as indexing into a collection. In these cases, you generally want integers, and the particular representation or range of those integers might not matter very much. However, there are situations where the range is important, such as when indexing into a fixed-size buffer or working with values that must never exceed a particular bound.

Sometimes numbers are used for mathematical operations. In these cases, you might want to work across the entire range of integers, floating point numbers, and arbitrarily large integers, ideally without introducing unnecessary loss of precision.

Sometimes numbers are used for a mixture of these things, in which case you want all of the above, alongside good performance and predictable behavior.

The problem is that optimizing for any one of these use cases often comes at the expense of the others. If we provide a number type that is convenient for general mathematics but also use it for indexing, we might end up in a situation where indexing with a floating point number is perfectly valid from the type system's perspective. On the other hand, if we provide a number type capable of representing an extremely large range of values, the moment we want to perform a bitwise operation, the underlying representation and number of bits suddenly become important.

These aren't just differences in representation, they're differences in the guarantees we want the type system to provide. A floating point number has different precision and arithmetic properties from an integer, and an arbitrary precision integer has different performance characteristics from a fixed-width integer. Trying to hide all of these distinctions behind a single concrete representation either sacrifices useful guarantees or introduces unnecessary overhead.

There isn't one universally correct solution to this problem. However, Bracket's numeric design takes a practical approach to providing these different capabilities through what appears to be "one type", or, more precisely, a hierarchy of related types.

### The Type Hierarchy

The type hierarchy in Bracket is inspired by Typed Racket and its corresponding paper, [Typing the Numeric Tower](https://link.springer.com/chapter/10.1007/978-3-642-27694-1_21).

The core idea is that instead of having a singular `Number` type, like JavaScript, we have many more precise types: `Int32`, `Uint32`, `Float32`, `BigInt`, `Rational`, and many more. These types often already exist in traditional programming languages, so you might be wondering where things change.

The real power comes from introducing subtyping between these types. We can define more general types, such as `Int`, `Rational`, and `Float`, which describe entire families of numeric representations. For example, we might define:

```typescript
type Int = BigInt | Int32 | Uint32;
type Number = Int | Rational | Float;
```

Here, `Int` isn't a new numeric representation. It's a type that describes values belonging to any of its constituent types. Likewise, `Number` describes the entire numeric hierarchy.

This means that we can write functions that operate on integers without having to care about their underlying representation, while still allowing functions that need a particular representation to express that requirement explicitly.

There is also an interesting mathematical distinction between the different kinds of numbers that is worth understanding when looking at this hierarchy.

Mathematically, numbers form a hierarchy of increasingly general sets. We start with natural numbers, which we extend into integers, then rational numbers, real numbers, and finally complex numbers.

- **Natural numbers ($\mathbb{N}$)** are the counting numbers, such as `0`, `1`, `2`, and `3`.
- **Integers ($\mathbb{Z}$)** extend natural numbers to include their negative counterparts, such as `-1`, `-2`, and `-3`.
- **Rational numbers ($\mathbb{Q}$)** are numbers that can be expressed as a ratio of two integers, such as `1/2`, `3/4`, or `-7/3`. Every integer is also a rational number because it can be expressed as a fraction with a denominator of `1`.
- **Real numbers ($\mathbb{R} $)** include both rational and irrational numbers. Irrational numbers are those that cannot be expressed as a ratio of two integers, such as $\pi$, $\sqrt{2}$, and $e$. Their decimal expansions continue indefinitely without repeating.
- **Complex numbers ($\mathbb{C}$)** extend real numbers by introducing an imaginary component, allowing numbers to be expressed in the form $a + bi$, where $a$ and $b$ are real numbers and $i^2 = -1$.

These sets can be expressed as a hierarchy:

$$
\mathbb{N} \subseteq \mathbb{Z} \subseteq
\mathbb{Q} \subseteq \mathbb{R} \subseteq \mathbb{C}
$$

The interesting part is that these mathematical categories are not necessarily the same thing as the representations we use to store numbers in a computer.

For example, a `BigInt` can represent integers of arbitrary size, while a `Rational` represents a ratio of two integers, allowing fractional values to be stored exactly. A `Float64`, on the other hand, uses a fixed-width floating point representation. Although floating point numbers are commonly used to approximate real numbers, they cannot represent every real number, or even every rational number, exactly. In fact, every finite binary floating point value is itself a rational number, but most rational and irrational numbers cannot be represented exactly this way.

This distinction is important because it means that we can reason about numbers both in terms of their mathematical properties and their computational representations. A type describing integers doesn't necessarily care whether those integers are stored in 32 bits or use arbitrary precision, while a type describing floating point values makes different guarantees about precision and arithmetic.

The next important part is how operations interact with this hierarchy. Rather than defining arithmetic exclusively for individual representations, we can define operations across the hierarchy, accounting for the possible combinations of input types.

When working with general types, the result of an operation can be generalized to the most specific type that safely describes all possible results. For example, an operation accepting two `Int` values needs to account for the fact that those values might have different underlying representations.

On the other hand, when working with specific numeric types, we can preserve that specificity and avoid unnecessarily generalizing the result. This allows us to retain the benefits of concrete representations when they're useful, without sacrificing the ability to write generic numeric code.

### Coercion

Because Bracket has a numeric type hierarchy, it doesn't need implicit numeric coercion in the traditional sense. Instead, it makes use of subtyping relationships to allow values to be used as more general types without necessarily changing their underlying representation.

For example, when performing an operation such as `+`, we can't simply add a `Float` and an `Integer` as though they were the same type. Instead, the operation needs to account for both types. We can generalize the operands to a common supertype, such as `Number`, and perform the operation using the appropriate numeric semantics.

The important distinction here is that generalizing a value's type doesn't necessarily mean converting its representation. We're not automatically turning an integer into a floating-point number just because we're working with a more general type. We're using the relationships in the hierarchy to describe what types an operation can accept.

The result of an operation is determined by its numeric semantics. For example, adding a `Float` and an `Integer` produces a floating point result, since the result may not be representable as an integer. Adding an `Integer` and a `Rational`, on the other hand, can produce an exact rational result without introducing floating point rounding.

Importantly, this doesn't mean that the static type of the result has to become more specific. The result can still be a `Number`, even when its concrete runtime representation is a `Float`. Bracket's compiler is able to track both the generic implementation and the more specific implementations of numeric operations, allowing it to preserve general types while still making decisions about the underlying representation.

Some of these decisions can be deferred until runtime when the compiler cannot determine the appropriate representation statically. This works particularly well because of the abstract nature of the numeric hierarchy: most code doesn't need to know whether a `Number` is currently represented as an integer, rational, or floating point value. It only needs to know that it satisfies the guarantees of `Number`.

If you do need to rely on a more specific representation, you must first establish that guarantee through the type system. In other words, you only need to care that a value is specifically a `Float` when you're writing code that actually depends on it being a `Float`. Otherwise, you can continue working with the more general `Number` abstraction.

If you want to go back to a more specific type, you must explicitly request a conversion. When using a generic cast, the compiler requires you to prove that the value falls within the range and constraints of the target type. This means that narrowing a value isn't something that can happen silently and potentially introduce unexpected overflow or loss of information.

If you want to force a conversion without providing such a proof, you must explicitly choose the behaviour you want. For example, Bracket provides operations such as:

```typescript
Int32.truncateFloat(Float32);
Int.truncateFloat(Float);
```

These operations make the conversion policy explicit. Rather than leaving the compiler to guess what should happen when a value cannot be represented by its target type, you choose the conversion behavior yourself.

This gives us a fairly useful property: moving towards more general types can be handled through the type hierarchy, while moving towards more specific types requires either a proof or an explicit conversion policy. We don't have to rely on implicit conversions that can silently change the meaning or representation of a value.

### What This Gets Us

In practice, this hierarchy allows us to achieve relatively fast numeric operations across a wide range of values, while minimizing unnecessary loss of precision and giving users control over the guarantees they want from their numbers.

Instead of forcing users to choose between a single general purpose number type and a collection of disconnected primitive types, we can provide both. Generic functions can operate over broader numeric types without needing to know their underlying representations, while performance sensitive code can work with more specific types when those guarantees matter.

This is particularly useful for things like indexing, where we might want to ensure that a value is an integer, or even that it falls within a particular range. We don't need to sacrifice the flexibility of general numeric operations just to get those guarantees.

When combined with Bracket's refinement system, we can take this even further and describe much more specific subsets of existing numeric types. For example, if we wanted a type representing integers between `0` and `4`, we could define:

```typescript
type UInt = UInt8 where 0 <= n <= 4;
```

This doesn't require introducing another primitive numeric representation. Instead, we're taking an existing type and restricting the values it can describe. The underlying representation is still `UInt8`, but the type system can now enforce a much stronger guarantee about the values it contains.

This means we can build increasingly precise numeric types without needing to introduce a new primitive for every possible use case. Whether we're working with general mathematical operations, fixed-width integers, exact rational arithmetic, or application-specific ranges, the same underlying hierarchy gives us a consistent way to describe and reason about them. The abstract nature of these types also provides room for the compiler to choose the best representation for the type as long as the behaviour is transparent to the user.

## Errors

Error handling in Bracket is relatively simple, largely because the language doesn't have runtime exceptions. Instead, errors are represented using well-typed `Result` and `Option` values, with panics reserved for cases where those aren't appropriate.

Bracket's refinement system complements this approach by encouraging, and in many cases requiring, you to prove that your code won't violate invariants that could cause a panic.

### Result

The primary way to handle errors in Bracket is through the `Result` type, which is defined in Bracket itself as an ADT:

```bra
enum Result<a, e> {
  Ok(a),
  Err(e)
}
```

A `Result` represents either a successful value, `Ok(data)`, or an error, `Err(error)`. When calling a function that returns a `Result`, you must account for both possibilities before using the successful value. This can be done through unwrapping or pattern matching. For example:

```bra
let result = Number.parse("123")
let result = match (result) {
  Ok(v) => v,
  Err(_) => fail "Failed to parse number"
}
```

Here, we attempt to parse a number and extract the result if successful. If parsing fails, we explicitly choose to panic instead. This is one way to handle errors, but you can also propagate the error to the caller and let it decide how to handle it.

### Option

`Option` is similar to `Result` and is also defined as an ADT:

```bra
enum Option<a> {
  Some(a),
  None
}
```

`Option` is useful when a value may or may not exist, such as when retrieving an entry with `Map.get`. It replaces nullable values like `null`, `nil`, or `undefined` with an explicit type-level representation. This means you won't encounter traditional null-reference errors in Bracket, as the possibility of a missing value must be handled explicitly.

### Panic

The final way to handle errors in Bracket is through panics, which are triggered using `fail`. This emits the supplied message to `stderr` and terminates the program. Panics are generally reserved for unrecoverable situations, such as runtime failures or cases where you explicitly want execution to stop.

They are also used as a last line of defense for operations such as division by zero and out-of-bounds indexing. Bracket's refinement system encourages you to check for these cases before performing the operation, but runtime checks are still necessary when those guarantees aren't established.

### Exception Handling

Bracket intentionally does not support exceptions or exception handling. While exceptions can be useful, they also introduce implicit control flow and can lead to unexpected propagation or unhandled errors. By using explicit `Result` and `Option` types instead, Bracket makes error handling visible in the type system and easier to reason about.

## Types

The type system in Bracket is probably the most complicated part of the entire language, as such the documentation is rather long. Types are what tie a language together. In many ways, they almost define an entirely separate language alongside the runtime language you're used to, but they also provide a tremendous amount of power and safety. The type system in Bracket has been carefully crafted from the ground up to provide as many proof like guarantees as possible, while keeping the barrier to entry low and avoiding the need to learn all of the underlying theory.

## The Type System

Rather than starting with Bracket's individual data types, we're going to take a look at some of the underlying theory and how the type system fits together. This should give you a better understanding of why these types exist and what you can do with them. You don't need to understand all of the theory, the goal is simply to build an intuition for how the system works.

At its core, Bracket's type system is based on the [Calculus of Constructions](https://en.wikipedia.org/wiki/Calculus_of_constructions) (CoC), a powerful foundation for describing relationships between types, values, and constraints. Rather than exposing all of this complexity directly, Bracket relies on powerful type inference to let the compiler reason about these relationships without requiring you to specify everything yourself.

The result is a type system capable of proving properties about programs far beyond traditional type checking, without requiring developers to work directly with the theory or proofs behind those guarantees.

## Basic Types

Now that we have a general understanding of the core of the type system and what it allows us to do, let's start looking at the basic types available in Bracket.

### Tuples

One of the simplest core types in Bracket is the [tuple](https://en.wikipedia.org/wiki/Tuple). You may already be familiar with tuples from other languages, but they're essentially unnamed collections of values that can have different types.

In Bracket, a tuple type looks like `(Number, String, Bool)`, describing a three element tuple with a `Number`, `String`, and `Bool`, respectively. Tuples are useful when you want to group related values together without needing to give each one a name. If you want to learn more about creating and working with them, we'll cover that later when discussing [expressions](#expressions) and [patterns](#patterns).

Bracket doesn't impose a limit on how many elements a tuple can contain, but as a rule of thumb, if you're working with more than five elements, you're probably better off using a record. Records give values names, making larger collections easier to understand and work with.

### Records

We may have already given away what [records](https://en.wikipedia.org/wiki/Record_\(computer_science\)) are in the previous section, but a more precise explanation is worthwhile. While tuples are useful for grouping values together, they can become difficult to work with when representing more complex data. This is where records come in.

Records work similarly to tuples, with one important difference: each element (or *field*) is given a name. This makes it easier to understand what each value represents, especially in larger data structures.

A simple Bracket record looks like this:

```bra
record Vector {
  x: Number,
  y: Number,
  mut z: Number
}
```

Here, we're defining a record named `Vector` with three fields: `x`, `y`, and `z`. Each field has its own name and type. Fields can also be marked as mutable using the optional `mut` keyword, as demonstrated by `z`.

### Algebraic Data Types

[Algebraic Data Types](https://en.wikipedia.org/wiki/Algebraic_data_type) (ADTs) are where Bracket starts to get a little more complicated.

An ADT is essentially a safe tagged union. In Bracket, ADTs are defined using the `enum` keyword. Unlike basic enums, however, each value (called a *variant*) can optionally carry additional data. This data can be represented using a record when named fields are useful, or a tuple when unnamed fields are sufficient. Variants can also represent distinct values without carrying any additional data.

A basic example of an ADT in Bracket looks like this:

```bra
enum Color {
  /** A variant representing RGB data with named components. */
  RGB{ red: Number, blue: Number, green: Number },

  /** A variant representing RGBA data with unnamed components. */
  RGBA(Number, Number, Number, Number),

  /** A variant representing a distinct value. */
  Red,
}
```

ADTs are incredibly versatile, representing everything from simple `Direction` enums to complex structures like bytecode instructions and state machines. By combining distinct variants with optional associated data, they let developers model possible program states explicitly.

This is one of the most important capabilities of Bracket's type system. By encoding program invariants directly into data structures, ADTs give the compiler more information to reason about, enabling much of the safety and expressiveness that Bracket aims to provide.

### Functions

The final core data type in Bracket is the function type. While we cover functions in more detail in the [Function section](#functions), it's important to understand their role in the type system.

Function types describe the relationship between a function's parameters and its return value. For example, a function accepting two `Number` values and returning another `Number` has the following type:

```bra
func (Number, Number) => Number
```

Because functions are first class values in Bracket, their types are just as important as those of any other value. They allow the type system to reason about what arguments functions accept, what values they produce, and how they interact with other functions. This becomes particularly important when working with higher order functions, where functions themselves become inputs and outputs of other functions.

### Type Definitions

Alongside its core types, Bracket provides type definitions. These let you name existing types, define tuple types, or attach additional constraints through refinements (which we'll cover shortly).

The simplest form is defining a named tuple type:

```bra
type Vector = (Number, Number, Number);
```

You can also use type definitions to alias existing types:

```bra
type Key = Number;
```

Unless a type is made [abstract](#abstract), its relationship to the underlying type remains visible. Although `Number` isn't directly compatible with `Key`, users can explicitly coerce between them using the `as` expression:

```bra
Key.make() as Number
```

This lets you introduce meaningful type names without necessarily hiding their underlying representation.

### Primitives

If you've been paying attention, you may have noticed that we haven't defined any primitive types like `Number`, `Bool`, or `String`. That's because these types are provided by the standard library and runtime rather than being built into the language itself.

Since these types are abstract to the user, their underlying implementations aren't particularly important. They're built on top of the existing type system using a combination of low-level built-in types and host provided operations, but those are largely implementation details.

We'll cover some of their properties, particularly those of numbers, in other sections.

And if you've been waiting for me to mention arrays, you'll have to keep waiting. We'll get to those in a bit.

## Key Concepts

Now that we've covered the base types, we can look at how they can be extended and combined to provide more powerful features and guarantees.

### Polymorphism

The first concept we should discuss is polymorphism. Anyone who has spent much time programming knows it's essential for writing reusable code. Without it, you'd often need a separate implementation for every type you want to work with.

Bracket takes a somewhat different approach to polymorphism than you might be used to. Rather than traditional [ad-hoc polymorphism](https://en.wikipedia.org/wiki/Ad_hoc_polymorphism), where different types can provide different implementations of the same operation, we primarily rely on [parametric polymorphism](https://en.wikipedia.org/wiki/Parametric_polymorphism). If you're familiar with functional languages like OCaml or Haskell, you've probably encountered this before.

Let's start with a simple example:

```bra
@recursive // We'll explain recursion shortly.
enum List<a> {
  Cons(a, List<a>),
  Nil
}
```

Here, `a` is a type parameter, which allows us to define a type that works with many different types without needing a separate `List` for each one. Each application of `List` still uses a particular type: for example, a list of numbers has the type `List<Number>`, while a list of strings has the type `List<String>`.

To write a function that is genuinely polymorphic over all types, you can use `forall` to explicitly quantify over a type parameter:

```bra
toString: (forall a) => void;
```

This allows the type variable to remain [universally quantified](https://en.wikipedia.org/wiki/Universal_quantification) rather than being tied to a particular type. There are some edge cases around its application due to constraints in type inference. We'll cover those later, but the compiler will help explain why certain applications aren't valid.

Parametric polymorphism is powerful, but it doesn't solve every problem. What if you want to represent a value that could be either a `Number` or a `String`? Some languages use subtyping or union types for this, such as `Number | String`. In Bracket, we use ADTs to represent these alternatives explicitly:

```bra
enum Key {
  NumericKey(Number),
  StringKey(String)
};
```

This creates a type that can represent either a numeric key or a string key, with each possibility represented by its own variant. The compiler can track which variant a value represents, allowing you to safely distinguish between them through pattern matching.

### Recursive Types

The next thing we should discuss is recursive types. If you've already read the documentation on functions, this should feel pretty familiar.

Just like functions, types in Bracket aren't recursive by default. This is a deliberate design decision that prevents accidental recursion and makes type definitions easier to reason about. When you do want a type to refer to itself, you can explicitly opt into recursion using `@recursive`.

For example, let's revisit the `List<a>` type from the previous section:

```bra
@recursive
enum List<a> {
  Cons(a, List<a>),
  Nil
}
```

Here, `List<a>` contains another `List<a>` within its `Cons` variant. This allows us to represent collections of arbitrary length.

Recursion isn't limited to ADTs, either. Bracket also supports recursive definitions on basic types and records. For example:

```bra
@recursive
type TreeNode = (Number, Option<TreeNode>, Option<TreeNode>)
```

This defines a tree node containing a `Number` and two optional child nodes. Using `Option` allows the tree to terminate by representing nodes without children, rather than requiring an infinite structure.

Recursive types must also have a way to resolve to a non-recursive component. In other words, there must be a way to construct a value without requiring another instance of the same recursive type indefinitely. This prevents definitions that could only describe infinitely nested structures.

Bracket also supports mutual recursion, allowing multiple types to refer to one another within the same recursive declaration:

```bra
@recursive
enum Even {
  Next(Odd),
  Zero
}
and enum Odd {
  Next(Even)
}
```

This allows us to express relationships between types that would otherwise be difficult to define independently.

The important thing to remember is that recursion is always explicit. Types must opt into recursive definitions rather than accidentally referring back to themselves.

### Refinements

[Refinements](https://en.wikipedia.org/wiki/Refinement_type) may be where we lose some people, but the important thing to understand is that Bracket exposes relatively simple syntax for what is actually a fairly complex feature.

One of the goals of Bracket's type system is to make runtime errors as specific and predictable as possible. A major challenge is dealing with operations that are only valid for a portion of their input domain.

For example, accessing an array with `arr[i]` is only valid when `i` is within the array's bounds. In many languages, this is something you have to check yourself. In Bracket, refinements let us express these constraints directly in the type system.

A regular language might describe an array access function like this:

```bra
Array.get(length: Number, arr: Array<a>) => a;
```

In Bracket, we can express the additional constraint:

```bra
Array.get(length: Number, arr: Array<a> where length < arr.length) => a;
```

This tells us that the arguments must satisfy not only the ordinary type signature but also the specified constraint. If the compiler cannot prove that the constraint holds, it will warn you, and the operation will still be checked at runtime. These warnings encourage you to establish that an operation is safe rather than simply relying on runtime failures.

Of course, what happens when `length` comes from user input? We can't know its exact value at compile time. However, refinements allow the compiler to reason about possible values rather than requiring every value to be known in advance. If we can establish that `length` is always less than the array's length, the compiler can prove the constraint without requiring an additional runtime check.

Bracket deliberately exposes a simpler refinement syntax than more expressive refinement systems. Rather than providing explicit compile-time guarantees in every situation, refinements give the compiler additional information to reason about, allowing it to warn when constraints cannot be established and eliminate runtime checks when they can.

This is a big part of how Bracket aims to make runtime failures more predictable while keeping the type system practical to use. The compiler and runtime can also take advantage of more expressive refinements internally, allowing us to build a standard library with stronger safety guarantees.

### Expansion & Arrays

Some of you may have noticed that I still haven't talked about arrays. Well, for the one person in the back of the room who's been waiting, here it is: Bracket has arrays by not having arrays.

Instead of implementing arrays as a distinct data structure, Bracket uses [**type expansion**](https://www.cis.upenn.edu/~sweirich/papers/ssgip-journal.pdf). Since types are abstract to the execution environment, the compiler can expand and inline their structure unless something is explicitly a reference.

Consider a standard linked list:

```bracket
@recursive
enum List<a> {
  Cons(a, Ref<List<a>>),
  Nil
}
```

Here, `Ref` means each element can exist as a distinct object, connected to the next through a reference.

An array, on the other hand, can be defined without references:

```bracket
@recursive
enum Array<a, length: Number> {
  Cons(a, Array<a, length - 1>) where length > 0,
  Nil where length == 0
}
```

Without `Ref`, the compiler can expand the structure during allocation. An array with two elements, for example, could become `Cons(a, Cons(a, Nil))`, stored inline as `a a Nil`. Its elements don't need to be separate objects.

This doesn't guarantee that references always remain references or that inline values never involve indirection. The compiler is free to choose the representation that best suits its optimizations.

The refinements on `Array` let us describe its structure in terms of its length. This also means we can describe dynamic arrays, where the length is determined at creation rather than fixed ahead of time. For example, `Array.make(input())` could use a user-provided length. Even if that length isn't known at compile time, the compiler can still prove an access is valid if it can establish that the index is within bounds.

Together, type expansion and refinements let us describe arrays using Bracket's existing type system, without needing a dedicated array implementation or special rules.

### Type Hierarchies

The final thing you should understand is how type hierarchies fit into Bracket. While Bracket doesn't provide traditional subtyping polymorphism, it does let us express relationships between types.

For example, we can define a numeric hierarchy using a union type:

```bracket
type Number = Int | Float;
```

This describes a type whose values can be either `Int` or `Float`, establishing a relationship between them without making the types interchangeable.

However, we can't simply define one implementation for `Number` and expect it to work for every type in the hierarchy. Instead, we define mappings between types, somewhat similar to how [type classes](https://en.wikipedia.org/wiki/Type_class) work.

For example, an implementation of addition might look like this:

```bracket
let (+) = match func (x: Number, y: Number) => {
  (x: Int, y: Int) => Int.add(x, y),
  (x: Float, y: Float) => Float.add(x, y),
  (x: Int, y: Float) => Float.add(Int.toFloat(x), y),
  // ...etc
}
```

The basic idea is that we provide a monomorphic set of exhaustive behaviours for the possible combinations of types. These combinations can be resolved statically at compile time or matched at runtime, allowing us to build complex type hierarchies without traditional subtyping.

You probably won't need to use this extensively in everyday Bracket code. Its primary purpose is to enable convenient abstractions like the numeric type while keeping the underlying type system relatively simple.

## Type Inference

Now that we understand the type system, it's time to talk about type inference. The basic idea is pretty simple: fully typed programs help prevent bugs, but writing out every type can be tedious and clutter your code. Most of the time, the compiler can figure out what types you intended anyway.

The nice thing about type inference is that you're still free to write explicit types whenever you want. You don't have to choose between inference and type annotations. Once you get comfortable leaning into inference, you'll appreciate how much cleaner it makes your code.

If you're familiar with type inference in languages like C++ (`auto`) or TypeScript, Bracket's approach is quite different. Those languages have their own limitations and sometimes rely on contextual assumptions or fallbacks like `any` when inference becomes difficult. Many of the decisions we've made about Bracket's type system and syntax are specifically intended to make inference work well.

One of the most important properties here is **principality**. Put simply, principality means that inference should produce the most general valid type rather than arbitrarily choosing between multiple possibilities. In Bracket, this means finding the most general type that satisfies an operation's constraints within the current scope.

For example, `+` can only be defined for `Number` within a given scope. When the compiler encounters `x + y`, it knows that both operands must be `Number`s and that the result must also be a `Number`. This gets a little more complicated with type hierarchies, but because their implementations are largely determined statically, with runtime matching where necessary, each nominal type hierarchy can still be handled independently during inference.

### How Inference Works

At a high level, the compiler walks through your program and collects constraints about the types of different expressions. For example:

```bracket
let a = 1
```

Since `1` is a `Number`, the compiler can infer that `a` is also a `Number`.

We can take this further with functions:

```bracket
func (x, y) => x + y
```

From the use of `+`, the compiler can infer that both `x` and `y` must be `Number`s. Since addition also produces a `Number`, it can infer the return type as well. By collecting and applying these constraints, the compiler can determine types throughout the program without requiring explicit annotations.

Well, at least, it could — until you remember that Bracket also allows mutation. Consider:

```bracket
let mut x = None
print(x)
x = Some(1)
print(x)
```

If we inferred types purely by walking through the program linearly, we'd run into a problem. When we first encounter `x`, we can infer that it has type `Option<a>`, but we don't yet know what `a` should be. We only discover that information later, when `x` is assigned `Some(1)`.

The solution is to initially give `x` the type `Option<Weak>`. A `Weak` type is essentially an unresolved type variable that can be filled in as more information becomes available. When we eventually encounter `Some(1)`, we can resolve `Weak` to `Number` and propagate that information back to earlier uses of `x`. If we never find enough information to resolve it, it remains `Weak`, effectively acting as an abstract type (the good news is in that case we don't really care).

### Module Boundaries

There's another important part of inference we haven't discussed yet: what happens when we reach a module boundary?

Not every unresolved type needs to become concrete. Sometimes, leaving a type unresolved is exactly what we want because it allows a function to remain polymorphic.

For example, consider `List.forEach`. Its implementation doesn't need to know what type of values the list contains. It only needs to iterate over the elements and pass them to the function provided by the caller. Since it never requires `a` to become a particular type, it can remain polymorphic.

When the compiler reaches the module boundary, it can preserve this unresolved type as a polymorphic type rather than trying to resolve it. The user of the module can then instantiate it when applying the function to a particular list.

For example, calling `List.forEach` with a `List<Number>` instantiates `a` as `Number`, while passing a `List<String>` instantiates it as `String`. The implementation doesn't need to know or care which type is used.

This is an important distinction: an unresolved type isn't necessarily incomplete inference. It can represent a valid polymorphic relationship that we intentionally preserve until more information is available.

### Errors and Diagnostics

One of the more difficult parts of building a good inference system isn't figuring out when something is wrong, but deciding where to report it.

As constraints are collected and propagated throughout a program, a problem can become apparent somewhere other than where it was introduced. For example, a type might only become incompatible after several assignments or function applications provide enough information to resolve it. Simply reporting the last operation that caused a conflict doesn't necessarily tell the user what they need to fix.

Good type errors need to identify useful locations, explain which constraints couldn't be satisfied, and avoid burying the original problem under secondary errors. This becomes particularly difficult when inference propagates information backwards, across mutations, or between different parts of a module.

Sometimes, an inference error is useful in its own right. If the compiler can't infer a type because there isn't enough information, that's much better than silently choosing an arbitrary type or falling back to something like `any`. Similarly, an ambiguous operation can expose a problem in how a function or type hierarchy was defined.

The goal isn't simply to make every program compile. It's to explain why something can't be inferred and, ideally, point you toward where you can provide the missing information. Fortunately, there should be relatively few cases where the compiler genuinely lacks enough information to infer a value.

There are plenty of other complexities involved, but the general algorithm builds on ideas from the Calculus of Constructions, with modifications to account for Bracket's language features. The implementation gets fairly complicated, so hopefully this overview gives you a good enough understanding of how inference works without getting too deep into the theory.


## Program Example

Below is a fully featured example of a theoretically working reverse polish notation calculator:
```rust
component PolishNotation {
  // A public polish notation interpreter
  expose module PolishNotation {
    // Standard library modules
    from "@std/array" include Array
    from "@std/string" include String
    from "@std/number" include Number
    from "@std/char" include Char

    // Define our basic data types
    provide enum Operator {
      Add,
      Sub,
      Mul,
      Div,
    }
    provide enum Token {
      Number(Number),
      Op(Operator),
    }
    provide enum ParseError {
      InvalidToken(String),
      StackUnderflow,
      DivisionByZero,
      InvalidExpression,
    }

    // Parse an individual token into either a number or an operator
    let parseToken = token => {
      match (token) {
        "+" => Ok(Op(Add)),
        "-" => Ok(Op(Sub)),
        "*" => Ok(Op(Mul)),
        "/" => Ok(Op(Div)),
        _ => match (Number.parse(token)) {
          Ok(value) => Ok(Number(value)),
          Err(_) => Err(InvalidToken(token)),
        },
      }
    }

    // Evaluate an operator with two operands
    provide let evaluate = (operator, lhs, rhs) => {
      match (operator) {
        Add => Ok(lhs + rhs),
        Sub => Ok(lhs - rhs),
        Mul => Ok(lhs * rhs),
        Div when rhs == 0 => Err(DivisionByZero),
        Div => Ok(lhs / rhs),
      }
    }

    // Apply a token to the current stack, returning a new stack or an error
    provide let applyToken = (token, stack) => {
      match (token) {
        Number(value) => Ok([value, ...stack]),
        Op(operator) => {
          match (stack) {
            [rhs, lhs, ...rest] => match (evaluate(operator, lhs, rhs)) {
              Ok(value) => Ok([value, ...rest]),
              Err(error) => Err(error),
            },
            _ => Err(StackUnderflow),
          }
        },
      }
    }

    // Parse an entire RPN expression, returning either the final result or an error
    provide let parseRPN = input => {
    let parseRPN = input => {
      let tokens = String.split(" ", input)

      let result = Array.reduce((state, token) => match (state) {
        Err(error) => Err(error),
        Ok(stack) => match (parseToken(token)) {
          Ok(parsed) => applyToken(parsed, stack),
          Err(error) => Err(error),
        },
      }, Ok([]), tokens)

      match (result) {
        Err(error) => Err(error),
        Ok([value]) => Ok(value),
        Ok(_) => Err(InvalidExpression),
      }
    }
  }

  // The default entry point for the program
  expose module Main {
    // Evaluate using the polish notation interpreter in the other module
    print(PolishNotation.parseRPN("3 4 + 2 * 7 /")) // Should output Ok(2)
  }
}
```

At least its under 45 pages right??? right??