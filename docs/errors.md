---
layout: default
title: Errors
permalink: /errors/
draft: false
---

# Errors

Error handling in Bracket is relatively simple, largely because the language doesn't have runtime exceptions. Instead, errors are represented using well-typed `Result` and `Option` values, with panics reserved for cases where those aren't appropriate.

Bracket's refinement system complements this approach by encouraging, and in many cases requiring, you to prove that your code won't violate invariants that could cause a panic.

## Result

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

## Option

`Option` is similar to `Result` and is also defined as an ADT:

```bra
enum Option<a> {
  Some(a),
  None
}
```

`Option` is useful when a value may or may not exist, such as when retrieving an entry with `Map.get`. It replaces nullable values like `null`, `nil`, or `undefined` with an explicit type-level representation. This means you won't encounter traditional null-reference errors in Bracket, as the possibility of a missing value must be handled explicitly.

## Panic

The final way to handle errors in Bracket is through panics, which are triggered using `fail`. This emits the supplied message to `stderr` and terminates the program. Panics are generally reserved for unrecoverable situations, such as runtime failures or cases where you explicitly want execution to stop.

They are also used as a last line of defense for operations such as division by zero and out-of-bounds indexing. Bracket's refinement system encourages you to check for these cases before performing the operation, but runtime checks are still necessary when those guarantees aren't established.

## Exception Handling

Bracket intentionally does not support exceptions or exception handling. While exceptions can be useful, they also introduce implicit control flow and can lead to unexpected propagation or unhandled errors. By using explicit `Result` and `Option` types instead, Bracket makes error handling visible in the type system and easier to reason about.