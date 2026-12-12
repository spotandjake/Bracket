---
layout: default
title: Type System
permalink: /type-system/
draft: false
---


# Type System

The type system in Bracket is probably the most complicated part of the entire language, and as such, this documentation is going to be rather long. I've tried to break it into discrete sections to make it easier to understand, but before we get into the details, I want to explain why the type system is so important and why we've taken the approach we have.

Types are what tie a language together. In many ways, they almost define an entirely separate language alongside the runtime language you're used to, but they also provide a tremendous amount of power. The type system in Bracket has been carefully crafted from the ground up to provide as many proof-like guarantees as possible, while keeping that complexity out of your way and avoiding the need to learn all of the underlying theory.

## The Type System

Normally, when reading about a language's type system, you would expect to see its data types first. We're going to take a slightly different approach. Before getting into the individual types, I want to explain some of the underlying theory and how the system fits together. This should give you a better understanding of the types Bracket provides, why they exist, and what you can actually do with them.

I also want to preface this by saying that you probably aren't going to understand everything here, and that's okay. The goal isn't to teach you all of the theory behind the type system, but rather to give you a general idea of how it works and what makes it different.

At its core, Bracket's type system is based on the [Calculus of Constructions](https://en.wikipedia.org/wiki/Calculus_of_constructions) (CoC). This is a fairly powerful foundation, capable of describing relationships between types, values, and constraints in ways that go far beyond traditional type systems. However, exposing all of that power directly would make the language considerably more difficult to use. Instead, Bracket hides much of the underlying complexity behind powerful type inference, allowing the compiler to reason about these relationships without requiring you to specify everything yourself.

This approach isn't without its challenges, but it gives us something quite interesting: a type system that can prove properties about your programs that go far beyond simply checking whether a value is a number or a string, without requiring you to work directly with the theory that makes those guarantees possible.

## Basic Types

Now that we have a general understanding of the core of the type system and what it allows us to do, let's start looking at the basic types available in Bracket.

### Tuples

One of the simplest core types in Bracket is the tuple. You may already be familiar with tuples from other languages, but a simple way to think about them is as unnamed collections of values that can have different types.

In Bracket, a tuple type looks like `(Number, String, Bool)`. This describes a three-element tuple where the first element is a `Number`, the second is a `String`, and the third is a `Bool`. If you want to learn more about creating and working with tuples, we'll cover that later when discussing [expressions](<TODO>) and [patterns](<TODO>).

The basic idea behind a tuple is that sometimes you need to group multiple values together, but the individual values are simple enough that giving each of them a name isn't necessary. Rather than introducing a whole record type, you can simply group them together in a tuple.

Bracket doesn't impose a limit on how many elements a tuple can contain, but a good rule of thumb is that if you're working with more than five elements, you're probably better off using a record instead. Records give those values names, making larger collections easier to understand and work with.

### Records

We may have already given away what records are in the previous section, but a more precise explanation is still worthwhile. While tuples are useful for grouping values together, they can become difficult to work with when representing more complex data. This is where records come in.

Records work very similarly to tuples, with one important difference: instead of having unnamed elements, each element (or *field*) is given a name. This makes it much easier to understand what each value represents, especially when working with larger or more complex data structures.

A simple Bracket record looks like this:

```bra
record Vector {
  x: Number,
  y: Number,
  z: Number
}
```

In this example, we're defining a record named `Vector` with three distinct fields: `x`, `y`, and `z`. Each field has its own name and type, allowing us to represent a three-dimensional vector in a way that's both structured and easy to understand.

### Algebraic Data Types

Algebraic Data Types (ADTs) are where Bracket starts to get a little more complicated. This section primarily focuses on their syntax and their role within the type system, leaving a more complete explanation of how they work and what they can represent to the [ADT section](<TODO>).

An Algebraic Data Type is essentially a safe tagged union. In Bracket, ADTs are defined using the `enum` keyword. However, unlike the basic enums you may be familiar with, each value (called a *variant*) can optionally carry additional data. This data can be represented using either a record, when you want named fields, or a tuple, when unnamed fields are sufficient. Variants can also represent distinct values without carrying any additional data.

A basic example of an ADT in Bracket looks like this:

```bra
enum Color {
  /** A variant representing RGB data with explicitly named components using a record. */
  RGB{ red: Number, blue: Number, green: Number },

  /** A variant representing RGBA data with unnamed components using a tuple. */
  RGBA(Number, Number, Number, Number),

  /** A basic variant representing a distinct value. */
  Red,
}
```

As you can probably already imagine, these data structures are incredibly versatile. They can represent everything from simple compass `Direction`s to more complex structures like bytecode instructions and state machines. By combining distinct variants with optional associated data, ADTs give us a way to model a wide range of problems while keeping the possible states explicit and well-defined.

This ability to express and constrain the possible states of a program is one of the most important parts of Bracket's type system. It allows developers to encode program invariants directly into their data structures, giving the compiler more information to reason about and ultimately enabling much of the safety and expressiveness that Bracket aims to provide.

### Functions

The final core data type in Bracket is the function type. While we cover functions in much more detail in the [Function section](<TODO>), it's important to understand that function types play a major role in Bracket's type system.

Function types describe the relationship between a function's parameters and its return value. For example, a function accepting two `Number` values and returning another `Number` has the following type:

```bra
func (Number, Number) => Number
```

Because functions are first-class values in Bracket, their types are just as important as those of any other value. They allow the type system to reason about how functions interact, what arguments they accept, and what values they produce.

This becomes particularly important when working with higher-order functions, where functions themselves become inputs and outputs of other functions. Function types are therefore a fundamental part of how Bracket expresses and checks relationships between different parts of a program.

### Type Definitions

Alongside the core types, Bracket provides simple type definitions. While records and ADTs have their own self-contained definitions, type definitions allow you to give a name to an existing type, define tuple types, or attach additional constraints to a type through refinements (which we'll cover shortly).

The most basic form of a type definition is defining a named tuple type:

```bra id="m4a8x2"
type Vector = (Number, Number, Number);
```

You can also use type definitions to alias an existing type:

```bra id="d8j3qf"
type Key = Number;
```

It's important to note that, unless you make the type [abstract](<TODO>), this relationship remains visible to the outside world. Although `Number` isn't directly compatible with `Key`, users can explicitly coerce between them using the `as` expression. For example:

```bra
Key.make() as Number
```

This allows you to introduce meaningful names for types without necessarily hiding their underlying representation.

### Primitives

If you've been paying attention, you may have noticed that we haven't actually defined any of the primitive types like `Number`, `Bool`, or `String`. The reason for this is that these types are provided by the standard library and runtime rather than being built directly into the language itself.

Since these types are abstract to the user, their underlying implementations aren't particularly important. However, if you're curious, they're built on top of the existing type system using a combination of low-level built-in types and operations provided by the host environment. We won't go into those details here, as they're largely implementation details.

We'll discuss some of the properties of these types, along with numbers in particular, in [other sections](<TODO>).

And if you've been waiting for me to mention arrays, you'll have to keep waiting. We'll get to those in a bit.

## Key Concepts

Now that we have an understanding of the base types, we can introduce some of the modifications you can make to types to make them more powerful and provide many of the features people expect of a language and some people maybe don't expect?

### Polymorphism

The first thing we should discuss is polymorphism. Anyone who has spent much time programming knows that polymorphism is essential for writing reusable code. Without it, you'd often end up needing a separate implementation for every possible type you want to work with.

Bracket takes a somewhat different approach to polymorphism than you might be used to. We don't have traditional ad-hoc polymorphism, where you can provide different implementations of the same operation for different types. Instead, we primarily rely on parametric polymorphism. If you're familiar with functional languages like OCaml or Haskell, you've probably encountered this before.

Let's start with a simple example:

```bra
@recursive // We'll explain recursion shortly.
enum List<a> {
  Cons(a, List<a>),
  Nil
}
```

Here, `a` is what's known as a type parameter (they can exist on any type definition). It allows us to define a type that can be used with different types without having to define a separate `List` for each one. However, `a` is still bound to a particular type for each application of `List`. For example, when you create a list of numbers like `[1, 2, 3]`, its type is `List<Number>`. A list of strings would instead have the type `List<String>`.

If you want to write a function that is genuinely polymorphic over all types, you can use `forall` to explicitly quantify over a type parameter. For example:

```bra
toString: (forall a) => void
```

This allows a type variable to be quantified over rather than being tied to one particular type. There are, however, some edge cases around its application due to constraints in [type inference](<TODO>). We'll cover those in more detail later, but the compiler will help guide you through these cases and explain why certain applications aren't valid.

Parametric polymorphism is still incredibly powerful, but it doesn't solve every problem. For example, what if you want to represent a value that could be either a `Number` or a `String`? In some languages, you might use a subtyping-based approach, such as `Number | String`. In Bracket, we use ADTs to represent these alternatives explicitly:

```bra
enum Key {
  NumericKey(Number),
  StringKey(String)
}
```

This gives us a type that can represent either a numeric key or a string key, with each possibility represented by its own variant. Unlike simply treating one type as another through subtyping, this lets the compiler track which variant a value represents and allows you to safely match against it at runtime.

### Recursive Types

The next thing we should discuss is recursive types. If you've already read the documentation on functions, this should feel pretty familiar.

Just like functions, types in Bracket aren't recursive by default. This is a deliberate design decision that prevents accidental recursion and makes it easier to reason about how types are defined. When you do want a type to refer to itself, you can explicitly opt into recursion using `@recursive`.

For example, let's revisit the `List<a>` type from the previous section:

```bra
@recursive
enum List<a> {
  Cons(a, List<a>),
  Nil
}
```

Here, `List<a>` contains another `List<a>` as part of its `Cons` variant. This is what makes it recursive: each element can refer to another list, allowing us to represent collections of arbitrary length.

Recursion isn't limited to ADTs, either. Bracket also supports recursive definitions on basic types and records. For example, you can define a recursive tuple type like this:

```bra
@recursive
type TreeNode = (Number, Option<TreeNode>, Option<TreeNode>)
```

This defines a tree node containing a `Number` and two optional child nodes. Notice that we're using `Option` here rather than directly referencing `TreeNode`. This is important because it gives us a way to represent the absence of a child node, allowing the recursive definition to eventually terminate rather than requiring an infinite structure.

There is, however, an important constraint on recursive types: the recursive definition must eventually be able to resolve to a non-recursive component. In other words, there must be a way to construct a value without requiring another instance of the same recursive type indefinitely. This prevents the creation of infinite types that could never actually be constructed.

Bracket also supports mutual recursion, allowing multiple type definitions to refer to one another within the same recursive declaration:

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

This allows us to express relationships between types that would otherwise be difficult or impossible to define independently.

The important thing to remember is that recursion is always explicit. Rather than allowing types to accidentally refer back to themselves, Bracket requires you to declare when recursive definitions are intended.

### Refinements

Refinements may be where we lose some people, but the important thing to understand is that Bracket exposes a relatively simple syntax for what is actually a fairly complex feature.

One of the main reasons we chose such a powerful type system is that Bracket wants runtime errors to be extremely specific and, ideally, limited to things you would reasonably expect to fail. One of the biggest hurdles to achieving this is dealing with operations that are only valid for a portion of their input domain.

For example, consider accessing an array with `arr[i]`. This operation is only valid when `i` is within the bounds of the array. In many languages, this is something you have to remember to check yourself. In Bracket, we use refinements to express these constraints directly in the type system.

A regular language might describe an array access function with a signature like:

```bra
Array.get(length: Number, arr: Array<a>) => a
```

In Bracket, we can express the additional constraint like this:

```bra
Array.get(length: Number, arr: Array<a> where length < arr.length) => a
```

What this tells us is that the arguments must satisfy not only the function's ordinary type signature, but also the constraint placed on them. In this case, `length` must be less than the length of the array. If the compiler cannot prove that this constraint holds, it will warn you, and the operation will still be checked at runtime. This warning is intended to encourage you to establish that the operation is safe rather than simply relying on a runtime failure.

There are some interesting subtleties here, though. What happens when `length` comes from user input? We obviously can't know its value at compile time. This is where the real power of refinements comes in: the constraint doesn't necessarily require us to know the exact value of `length`, but instead allows the compiler to reason about its possible range of values.

For example, if we can establish that the range of possible values for `length` is always less than the length of the array, then we can prove the constraint without needing an additional runtime check.

Bracket does give up some of the power of more expressive refinement systems by exposing a relatively simple syntax. As a result, refinements don't automatically provide explicit compile-time guarantees in every situation. Instead, they give the compiler more information to reason about, allowing it to warn when a constraint cannot be established and eliminate runtime checks whenever it can prove that an operation is safe.

This is a big part of how Bracket aims to make runtime failures more predictable while keeping the type system practical to use.

We can also take advantage of a more expressive set of refinements in the compiler and runtime to ensure our standard library is far safer than the average language.

### Expansion & Arrays

Some of you may have noticed that I still haven't talked about arrays. Well, for the one person in the back of the room who's been waiting, here it is: Bracket has arrays by not having arrays. What do I mean by that?

Instead of implementing arrays as a distinct data structure, Bracket implements **type expansion**. Remember that everything is abstract to the execution environment. This means that, unless something is explicitly a reference, the compiler is free to expand its type and inline its structure.

Consider the following example:

```bracket
@recursive
enum List<a> {
  Cons(a, Ref<List<a>>),
  Nil
}
```

This defines a fairly standard linked list. The important detail here is `Ref`, which indicates that the connection between elements is a reference. Each element can therefore exist as a distinct object, connected to the next through a reference.

An array, on the other hand, can be defined like this:

```bracket
@recursive
enum Array<a, length: Number> {
  Cons(a, Array<a>) where length > 0,
  Nil where length == 0
}
```

Notice that we haven't used `Ref` here. Because of this, the compiler is free to expand the type during allocation. For example, an array with two elements could be expanded into `Cons(a, Cons(a, Nil))`, and stored inline as `a a Nil` in memory. Unlike the linked list, its elements don't need to be separate objects connected by references.

I keep emphasizing that everything is abstract because this doesn't mean Bracket guarantees that references always remain references, or that an inline value will never involve indirection. The compiler is free to choose whatever representation makes the most sense based on the optimizations it can perform. Type expansion simply gives it the flexibility to make those decisions.

You may have also noticed that we're using refinements when defining `Array`. These constraints let us describe how the structure of the type must correspond to its length. This is a particularly interesting property because it allows us to express the shape of a data structure in terms of a value.

A dynamic array can be thought of as a case where `length` is polymorphic over a range of values rather than being fixed to a particular type-level value. Its application is determined when the array is created. For example, `Array.make(input())` could use a length supplied by the user. If we can establish that an index is within the range of that length, we can prove that the access is valid, even when the length wasn't known ahead of time.

This is where expansion and refinements become particularly powerful together. Rather than needing a dedicated array implementation with its own special rules, we can describe arrays using the same type system and let the compiler determine how best to represent them.

### Subtyping

The final thing you should probably understand is how type hierarchies fit into Bracket. While Bracket doesn't provide traditional subtyping polymorphism, it does allow us to express relationships between types.

For example, we can define a numeric hierarchy using a union type:

```bracket
type Number = Int | Float;
```

This doesn't mean that `Number` is simply an `Int` or a `Float`. Instead, it describes a type whose possible values can belong to either of those types. This gives us a way to establish a relationship between `Int`, `Float`, and `Number`, without requiring the compiler to treat them as interchangeable.

However, this also means that we can't simply define a single implementation for `Number` and expect it to work for every type in the hierarchy. Instead, we define a mapping between the types, somewhat similar to how [type classes](https://en.wikipedia.org/wiki/Type_class) work.

For example, an implementation of addition might look something like this:

```bracket
let (+) = match (x: Number, y: Number) => {
  (x: Int, y: Int) => Int.add(x, y)
}
```

I won't go into too much detail here. If you want to understand the mechanics of pattern matching, you can read more about it in the [pattern matching section](<TODO>). The basic idea is that we can provide a monomorphic set of exhaustive behaviours for the possible combinations of types. These combinations can be determined statically at compile time or matched at runtime, allowing us to build fairly complex type hierarchies without introducing traditional subtyping polymorphism.

This isn't something we necessarily expect people to use extensively in everyday Bracket code. Its primary purpose is to enable convenient abstractions like our numeric type, while keeping the underlying type system relatively simple.

## Type Inference

Now that we understand the type system, it's time to talk about type inference. The basic idea is pretty simple: having a fully typed program is great because it helps prevent bugs, but writing out every type can be tedious and clutter your code. Most of the time, the compiler can figure out what types you intended anyway.

The nice thing about type inference is that you're still free to write explicit types whenever you want. You don't have to choose between inference and type annotations. However, I can pretty much guarantee that once you get comfortable leaning into inference, you'll appreciate how much cleaner it makes your code.

For anyone familiar with type inference in more traditional languages, such as C++ with `auto` or TypeScript, I want to take a moment to explain that Bracket's approach is quite different. While those languages do a reasonable job of inferring types, their inference systems have different limitations and sometimes rely on contextual assumptions or fallbacks like `any` when inference becomes difficult. This is partly because their type systems weren't designed around inference as a central property.

Many of the decisions we've made about Bracket's type system, types, and syntax are specifically intended to make inference work well. One of the most important properties here is **principality**. Put simply, principality means that inference should produce a most general valid type rather than arbitrarily choosing between multiple possibilities. In Bracket, this means that when we apply an operation to a type, there must be a uniquely determined most general type that satisfies the operation within the current scope.

For example, `(+)` can only be defined for `Number` within a given scope. This means that when the compiler encounters `x + y`, it knows that both operands must be `Number`s and that the result must also be a `Number`. This gets a little more complicated when we introduce type hierarchies, but because those are largely statically determined, with some runtime matching where necessary, each nominal type hierarchy can still be handled independently during inference.

So how does this actually work? At a high level, the compiler walks through your program and collects constraints about the types of different expressions. For example, when it encounters something like:

```bracket
let a = 1
```

It knows that `a` must be a `Number` because `1` is a `Number`. We can take this further with functions. Consider:

```bracket
func (x, y) => x + y
```

From the use of `+`, the compiler can infer that both `x` and `y` must be `Number`s. Since addition also produces a `Number`, it can infer the return type as well. By continuously collecting and applying these constraints, the compiler can eventually determine the types throughout the program without requiring explicit annotations.

Well, at least it could until you remember that Bracket also allows mutation. Consider this example:

```bracket
let mut x = None
print(x)
x = Some(1)
print(x)
```

If we tried to infer types purely by walking through the program linearly, we'd run into a problem. When we first encounter `x`, we can infer that it has the type `Option<a>`, but we don't yet know what `a` should be. We only discover that information later, when `x` is assigned `Some(1)`.

The solution is to initially give `x` the type `Option<Weak>`. A `Weak` type is essentially an unresolved type variable that can be filled in as more information becomes available. When we eventually encounter `Some(1)`, we can resolve `Weak` to `Number` and propagate that information back to the earlier uses of `x`. If we never find enough information to resolve it, it remains `Weak`, which essentially acts as an abstract type.

### Module Boundaries

There's another important part of inference that we haven't talked about yet: what happens when we reach the boundary of a module?

Not every unresolved type needs to be resolved to a concrete type. Sometimes, leaving a type unresolved is exactly what we want because it allows a function to remain polymorphic.

For example, consider `List.forEach`. Its implementation doesn't need to know what type of values the list contains. It simply needs to iterate over the elements and pass them to the function provided by the caller. Because the implementation never requires `a` to become a particular type, it can remain polymorphic.

This means that when we reach the module boundary, the compiler can preserve that unresolved type as a polymorphic type rather than trying to resolve it to something concrete. The user of the module can then instantiate it when they actually apply the function to a particular list.

For example, if a user calls `List.forEach` with a `List<Number>`, the compiler can instantiate `a` as `Number` for that application. If they instead pass a `List<String>`, it can instantiate `a` as `String`. The implementation doesn't need to know or care about either of those types.

This is an important distinction: an unresolved type isn't necessarily an incomplete inference. It can represent a perfectly valid polymorphic relationship that we intentionally preserve until more information is available.

### Errors and Diagnostics

One of the more difficult parts of building a good inference system isn't necessarily figuring out when something is wrong, but figuring out where to report it.

As constraints are collected and propagated throughout a program, a problem can become apparent somewhere other than where it was originally introduced. For example, a type might only become incompatible after several assignments or function applications have provided enough information to resolve it. Simply reporting the last operation that caused a conflict doesn't necessarily tell the user what they actually need to fix.

Good type errors need to identify the most useful location, explain which constraints couldn't be satisfied, and avoid burying the original problem under a collection of secondary errors. This is particularly difficult when inference is allowed to propagate information backwards, across mutations, or between different parts of a module.

There are also cases where an error is actually a good thing. If the compiler tells you that it couldn't infer a type because there isn't enough information, that can be much more useful than silently choosing an arbitrary type or falling back to something like `any`. Likewise, an error that points out an ambiguous operation can expose a problem in the way a function or type hierarchy was defined.

The goal isn't simply to make every program compile. It's to make sure that when something can't be inferred, the compiler can explain why, and ideally point you toward the place where you can provide the missing information. However there are very few cases where a value can't be inferred.

There are plenty of other complexities involved in making all of this work, but the general algorithm is based on the ideas behind the Calculus of Constructions, with some modifications to account for Bracket's language features. The actual implementation gets fairly complicated, so hopefully this high-level overview gives you a good enough idea of how inference works without getting too deep into the theory.