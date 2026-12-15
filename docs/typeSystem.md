---
layout: default
title: Type System
permalink: /type-system/
draft: false
---


# Type System

The type system in Bracket is probably the most complicated part of the entire language, as such the documentation is rather long. Types are what tie a language together. In many ways, they almost define an entirely separate language alongside the runtime language you're used to, but they also provide a tremendous amount of power and safety. The type system in Bracket has been carefully crafted from the ground up to provide as many proof like guarantees as possible, while keeping the barrier to entry low and avoiding the need to learn all of the underlying theory.

## The Type System

Rather than starting with Bracket's individual data types, we're going to take a look at some of the underlying theory and how the type system fits together. This should give you a better understanding of why these types exist and what you can do with them. You don't need to understand all of the theory, the goal is simply to build an intuition for how the system works.

At its core, Bracket's type system is based on the [Calculus of Constructions](https://en.wikipedia.org/wiki/Calculus_of_constructions) (CoC), a powerful foundation for describing relationships between types, values, and constraints. Rather than exposing all of this complexity directly, Bracket relies on powerful type inference to let the compiler reason about these relationships without requiring you to specify everything yourself.

The result is a type system capable of proving properties about programs far beyond traditional type checking, without requiring developers to work directly with the theory or proofs behind those guarantees.

## Basic Types

Now that we have a general understanding of the core of the type system and what it allows us to do, let's start looking at the basic types available in Bracket.

### Tuples

One of the simplest core types in Bracket is the [tuple](https://en.wikipedia.org/wiki/Tuple). You may already be familiar with tuples from other languages, but they're essentially unnamed collections of values that can have different types.

In Bracket, a tuple type looks like `(Number, String, Bool)`, describing a three element tuple with a `Number`, `String`, and `Bool`, respectively. Tuples are useful when you want to group related values together without needing to give each one a name. If you want to learn more about creating and working with them, we'll cover that later when discussing [expressions](<TODO>) and [patterns](<TODO>).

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

[Algebraic Data Types](https://en.wikipedia.org/wiki/Algebraic_data_type) (ADTs) are where Bracket starts to get a little more complicated. This section focuses on their syntax and role within the type system, leaving a more complete explanation of their behaviour and applications to the [ADT section](<TODO>).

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

The final core data type in Bracket is the function type. While we cover functions in more detail in the [Function section](./functions.md), it's important to understand their role in the type system.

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

Unless a type is made [abstract](<TODO>), its relationship to the underlying type remains visible. Although `Number` isn't directly compatible with `Key`, users can explicitly coerce between them using the `as` expression:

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

This allows the type variable to remain [universally quantified](https://en.wikipedia.org/wiki/Universal_quantification)] rather than being tied to a particular type. There are some edge cases around its application due to constraints in type inference. We'll cover those later, but the compiler will help explain why certain applications aren't valid.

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
