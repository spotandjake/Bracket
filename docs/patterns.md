---
layout: default
title: Patterns
permalink: /patterns/
draft: false
---

# Patterns

Patterns are a common functional programming concept used to destructure and analyze data. In Bracket, they can be used in parameter definitions, bindings, and match expressions to extract values or inspect their structure.

Bracket provides several forms of patterns, which can be composed together to perform deep structural checks with very little code.

## Wildcard Patterns

The wildcard pattern, represented by `_`, matches any value without binding it. It can be thought of as a hole in a pattern where the value doesn't matter.

## Named Bindings

A named binding is a pattern consisting of a single identifier, such as `v` or `result`. It matches any value and binds it to that name. Named bindings can also be combined with other patterns to extract individual components of a value.

## Or Patterns

Or patterns use the `|` operator to match against multiple alternatives. For example, `RGB(r, _, _) | RGBA(r, _, _, _, _)` matches either variant while binding its red component to `r`.

The important restriction is that any bindings must exist in both alternatives. This ensures that regardless of which pattern matches, the same variables are available.

## Alias Patterns

Alias patterns, also known as `as` patterns, allow you to bind a name to an entire value while also destructuring it. They use the `as` keyword and can be combined with any pattern. For example, `(red, green, blue) as color` destructures a tuple into its individual components while also binding the entire tuple to `color`.

You can also use `_ as b` to match any value and bind it to `b`, which is equivalent to a named binding pattern `b`.

## Tuple Patterns

Tuple patterns allow you to destructure tuples by matching each of their components individually. For example, given a color tuple such as `type Color = (Number, Number, Number)`, the pattern `(red, green, blue)` binds each component to its corresponding name.

## Record Patterns

Record patterns work similarly to tuple patterns, but allow you to destructure record types by field name. For example, `{ red, green, blue }` binds each field to its corresponding name.

Record patterns also support the spread operator (`...`), allowing you to ignore remaining fields. For example, `{ red, ..._ }` matches a record while only extracting its `red` field. By default, record patterns are exhaustive, requiring every field to be explicitly handled. This helps catch omissions when making changes to record types.

## Constructor Patterns

Constructor patterns allow you to match and destructure algebraic data types. For example, given the variant `RGB{ red: Number, green: Number, blue: Number }`, the pattern `RGB{ red, green, blue }` matches that variant and binds its fields.

Constructor patterns can be combined with other patterns to match their contents. For record variants, this means using an inline record pattern, while tuple variants require an inline tuple pattern. You can also use wildcard patterns to ignore the contents, such as `RGB(_, _, _)` for a tuple variant or `RGB{ ..._ }` for a record variant. Variants without associated data, such as `Red`, can simply be matched by their name.

## Literal Patterns

Bracket provides built-in patterns for its literal types. Some allow you to destructure values, while others simply let you match against specific literal values.

### Chars, Numbers, Booleans, and Strings

These literal patterns mirror the syntax of their respective types and allow you to match specific values without destructuring them. They are particularly useful for matching simple cases, providing the equivalent of traditional switch statements. For example:

```bra
match (x) {
  1 => print("one"),
  2 => print("two"),
  _ => print("anything else")
};
```

### Lists and Arrays

List and array patterns share nearly the same syntax except arrays use `[>` instead of `[`, for simplicity we'll use lists for the examples below.

The simplest list pattern is `[]`, which matches an empty list. You can also match specific elements using patterns such as `[a, b, c]`, which matches a list containing exactly three elements and binds each one.

Spread patterns (`...`) allow you to match a portion of a list while capturing the remainder. For example, `[head, ...tail]` binds the first element to `head` and the remaining list to `tail`. You can also match multiple elements before the spread, as in `[a, b, ...tail]`.
