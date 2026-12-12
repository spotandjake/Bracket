---
layout: default
title: Numbers
permalink: /numbers/
draft: false
---

# Numbers

Traditionally, numbers are one of the harder things to get right in programming languages. The reason for this is the enormous range of applications numbers are used for, and the different guarantees that each application requires.

Sometimes numbers are used for relatively simple things, such as indexing into a collection. In these cases, you generally want integers, and the particular representation or range of those integers might not matter very much. However, there are situations where the range is important, such as when indexing into a fixed-size buffer or working with values that must never exceed a particular bound.

Sometimes numbers are used for mathematical operations. In these cases, you might want to work across the entire range of integers, floating point numbers, and arbitrarily large integers, ideally without introducing unnecessary loss of precision.

Sometimes numbers are used for a mixture of these things, in which case you want all of the above, alongside good performance and predictable behavior.

The problem is that optimizing for any one of these use cases often comes at the expense of the others. If we provide a number type that is convenient for general mathematics but also use it for indexing, we might end up in a situation where indexing with a floating point number is perfectly valid from the type system's perspective. On the other hand, if we provide a number type capable of representing an extremely large range of values, the moment we want to perform a bitwise operation, the underlying representation and number of bits suddenly become important.

These aren't just differences in representation, they're differences in the guarantees we want the type system to provide. A floating point number has different precision and arithmetic properties from an integer, and an arbitrary precision integer has different performance characteristics from a fixed-width integer. Trying to hide all of these distinctions behind a single concrete representation either sacrifices useful guarantees or introduces unnecessary overhead.

There isn't one universally correct solution to this problem. However, Bracket's numeric design takes a practical approach to providing these different capabilities through what appears to be "one type", or, more precisely, a hierarchy of related types.

## The Type Hierarchy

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

## Coercion

In a sense, because Bracket has a numeric type hierarchy, it doesn't need implicit numeric coercion in the traditional sense. Instead, it makes use of subtyping relationships to allow values to be used as more general types without necessarily changing their underlying representation.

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

## What This Gets Us

In practice, this hierarchy allows us to achieve relatively fast numeric operations across a wide range of values, while minimizing unnecessary loss of precision and giving users control over the guarantees they want from their numbers.

Instead of forcing users to choose between a single general purpose number type and a collection of disconnected primitive types, we can provide both. Generic functions can operate over broader numeric types without needing to know their underlying representations, while performance sensitive code can work with more specific types when those guarantees matter.

This is particularly useful for things like indexing, where we might want to ensure that a value is an integer, or even that it falls within a particular range. We don't need to sacrifice the flexibility of general numeric operations just to get those guarantees.

When combined with Bracket's refinement system, we can take this even further and describe much more specific subsets of existing numeric types. For example, if we wanted a type representing integers between `0` and `4`, we could define:

```typescript
type UInt = UInt8 where 0 <= n <= 4;
```

This doesn't require introducing another primitive numeric representation. Instead, we're taking an existing type and restricting the values it can describe. The underlying representation is still `UInt8`, but the type system can now enforce a much stronger guarantee about the values it contains.

This means we can build increasingly precise numeric types without needing to introduce a new primitive for every possible use case. Whether we're working with general mathematical operations, fixed-width integers, exact rational arithmetic, or application-specific ranges, the same underlying hierarchy gives us a consistent way to describe and reason about them, the abstract nature of these types also provides room for the compiler to choose the best representation for the type as long the behavior is transparent to the user.