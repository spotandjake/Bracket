---
layout: default
title: Expressions
permalink: /expressions/
draft: false
---

# Expressions

Compared to most languages, Bracket does a lot of work through expressions. Most operations are expressions -- unless there's a good reason for them not to be. While some people may not like this, it greatly increases the composability of operations and makes the language highly orthogonal.

## General

### use

The `use` expression allows you to bring values, types, and submodules from another module into the current scope.

It takes the form `use <module>.{ <items> }`, where each item can optionally be prefixed with a keyword indicating what kind of item it is. For example:

```
use Map.{ type HashMap, module Immutable, make }
```

This brings the HashMap type, Immutable submodule, and make binding into the current scope.

This is particularly useful when a module contains utilities that you want to use without repeatedly qualifying them with the module name.

### assert

The `assert` expression can be used to test assumptions or establish constraints.

It takes the form `assert <expression>`, where `expression` is a condition. If the condition evaluates to `false`, execution fails with an assertion error; otherwise, evaluation continues.

In Bracket, `assert` is particularly useful because it can also establish refinements within the current context. This lets us make assumptions explicit and gives the compiler additional information to reason about, rather than relying on implicit assumptions.

### fail

The `fail` expression can be used to panic and terminate program execution when an undesired state is reached.

It takes the form `fail <string>`, where the provided string is written to `stderr` immediately before execution is terminated. See the [errors section](./errors.md) for more details on how it works and when it should be used.

## Iteration

Bracket provides traditional `while` and `for` loops, along with `continue` and `break`, much like other C-style languages. However, iteration often relies on mutable state, which isn't always the best fit for Bracket's type system and programming style. Recursion is generally preferred for repeated computations, as it often leads to cleaner and more composable code, though loops remain useful when mutation is appropriate or an iterative approach makes the implementation simpler.

## Control Flow

Bracket's `if` expression is similar to standard C-style control flow. It can be written in the form of `if (<condition>) <expression>` or `if (<condition>) <expression> else <expression>`. Since `if` is an expression, it will return a value. `if` always returns void in the simple single sided case, and will implicitly return the expression associated with the `else` case otherwise.

Bracket doesn't have traditional `switch` statements. Instead, it provides the `match` expression, which serves a similar purpose while offering considerably more flexibility. Before reading this section, you may want to familiarize yourself with [patterns](<TODO>), as they are fundamental to understanding matching.

A `match` expression begins with the `match` keyword and evaluates a value against a series of patterns. The first matching pattern determines which arm is evaluated. For example, to check whether a list is empty:

```
match (lst) {
  [] => print("isEmpty"),
  [head, ...lst] => print("Contains: " ++ toString(head))
}
```

Unlike traditional `switch` statements, patterns allow us to match against the structure of a value, rather than just its individual properties. When structural matching isn't enough, you can append `where <condition>` to a pattern to introduce an additional boolean check.

Match expressions never implicitly fall through, and are exhaustive, meaning the compiler checks that all possible cases are handled. This is particularly useful when working with algebraic data types, as adding a new variant can reveal matches that need updating. Since `match` is also an expression, every arm must produce a compatible type, with the selected arm's value becoming the result of the entire `match`. If you don't need to inspect a value, the `_` pattern can be used as a catch-all.

## Functions

### return

At a surface level, `return` in Bracket should be familiar to anyone coming from a C-style language, taking the form `return <expression>`. However, Bracket uses implicit returns by default, meaning the last expression in a function is automatically returned. Once you introduce an explicit return, Bracket requires every possible program path to end with one, ensuring that return behavior is always intentional and consistent.

### Partial Application

While strange to hear, there are times when we want to evaluate some of an expression, but then wait to finish evaluating it later. Bracket supports this partial application via the `partial` keyword.

This is not be the most intuitive concept, and so more information on partial application can be found in the [Partial section](./functions.md#partial-application).

## Operators

Bracket uses standard C-style math functions, though the precise semantics of our `Number` type needs to be considered around their implementation. Considering the length of the surrounding report and the banality of these implementations, we are omitting the exact semantics from our document.

We also borrow from C-style languages for comparison operators around booleans: `!=`, `<`, `>`, `<=`, `>=`, and `==`.

A note on `==`: when using this operator to test for equivalence, Bracket evaluates the expression through deep structural equality, going beyond check that the values themselves are equal.

When trying to access from an array, Bracket does that via `[x]` as a post-fix operator to the array. Indexing begins at 0, though this is behaving more like an alias to a function on arrays.

If trying to access a field in a record, Bracket does that via `.xyz` as a post-fix operator with the record.

## Literals

The different kinds of literals we have in Bracket are as follows:

- Bool, i.e boolean (`true`/`false`)
- Number, though with a lot of subtypes
- String
- char
- Array (`[> 1, 2, 3]`)
- List (`[a,b,c, ...spread]`)
- Functions; refer to the [`function` specification](<TODO>) for more details
- void

## Let Binds

Variables in Bracket are declared using a `let` binding expression. Yes, it's an expression that returns `void`. Keeping variable declarations as expressions helps maintain Bracket's orthogonality, allowing them to be used consistently alongside other expressions.

The simplest form of a let expression is `let a = b`, where `a` is the name of the binding and `b` is the value being assigned to it. You can also provide an explicit type constraint using `let a: Number = b` when you want to specify the expected type.

By default, bindings are immutable. If you need to modify a binding after its declaration, you can use the optional `mut` keyword, as in `let mut a = b`. We generally recommend avoiding mutation where possible, as it can introduce runtime bugs and make programs harder to reason about. Bracket is designed to make working with immutable data straightforward.

Finally, the and keyword allows you to declare multiple bindings within a single `let` expression, using the same syntax for each binding.

If you want to know more about Bracket's scoping semantics, check out the [scoping section](<TODO>).
