# Expressions

The core of what lets Bracket run are expressions. They are what Bracket is in its entirety (or at least 99% of it).

## General

### fail

We can explicitly end programming exception by panicing via the `fail` expression.

The syntax is as follows:

`fail <string>`

This is something that is best discussed in the context of how Bracket does errors, and is thus covered in depth within the [Errors section](<TODO>)

### assert

While Bracket's inference system is very strong, it is still useful to be able to give context directly to it for identifying details and behaviours of your program. `assert` lets you, well, assert certain claims to our refinement system via an expression.

The syntax is as follows:

`assert <expression>`

### use

It can get annoying to constantly re-access content from a module over and over again via lines like `Number.add` or `Number.y`. This is because these values, functions, etc. are not available in the scope you're working with.

A fix that Bracket provides for this problem comes from the `use` expression, which lets you signal to the compiler what scope you are getting stuff from.

The syntax for use is as follows ([] == optional, () == one-or-more):

`use <module>. { <thing> }`

The exact syntax for the thing(s) you're using does vary, where submodules being used by writing `module SubmoduleName`, type by writing `type TypeName`, or values simply by writing `valueName`. You can get multiple things by writing `use`'s contents as a comma-separated list: `use HashMap.{module AssociateTable, type Key, keyList}`.

## Iteration

For iteration, Bracket uses the same kind of iteration as a C-stlye language, including syntax.

We also have `break` and `continue` for manipulating each iteration, as borrowed from other traditional languages like C#.

## Control Flow

For two-way control flow, we have `if`-expressions. For multi-way control, we use `match`-expressions.

This section here is to show that expressions can control the flow of a program, though the specifics around these two ideas are reserved for the [Control Flow section](<TODO>).

## Functions

### return

Bracket's `return` works similarly to how other languages define it, as returns the value of whatever operand is listed on its right to the original caller.

It is important to note though that a `return`, when none is present, will implicitly place a `return` at the the front of the last expression of an expression block, returning whatever is evaluated. It is still possible to explicitly write `return`(s) into your code, though their inclusion will negate the implicit `return` behaviour.

### Application

## Operators

// thinking there needs to be more stuff here for the mathematical stuff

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
- Functions, in a way; best described in the [Functions section](<TODO>)

## Let

Whenever you want to declare a new variable, you'll do it via a let-expression that's started by writing `let`. This makes creating your own stuff in Bracket very orthogonal, as there's only one way to do it.

When declaring stuff in Bracket, the default behaviour is that the value of what you made is immutable, and cannot be changed after declaration, as it helps prevent accidental run-time errors from overwriting a value and encourages good programming habits. We do recognize that there is still a need for mutable values though, which is why Bracket has the `mut` qualifier that can be placed immediately after a `let` to allow the associated value to be mutated.
