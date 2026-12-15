# Expressions

The core of what lets Bracket run are expressions. They are what Bracket is in its entirety (or at least 99% of it).

## <TODO: Proper Name>

### return

### break

### continue

### fail

`fail <string>`

### assert

### use

## Iteration

For iteration, Bracket uses the same kind of iteration as a C-stlye language, including syntax.

## Control Flow

For two-way control flow, we have `if`-expressions. For multi-way control, we use `match`-expressions.

This section here is to show that expressions can control the flow of a program, though the specifics around these two ideas are reserved for the [Control Flow section](<TODO>).

## Operators

// thinking there needs to be more stuff here for the mathematical stuff

When trying to access from an array, Bracket does that via `[x]` as a post-fix operator to the array. Indexing begins at 0, though this is behaving more like an alias to a function on arrays.

If trying to access a field in a record, Bracket does that via `.xyz` as a post-fix operator with the record.

## Application

## Literals

The different kinds of literals we have in Bracket are as follows:

- Bool, i.e boolean (`true`/`false`)
- Number, though with a lot of subtypes
- String
- char
- Array
- List (`[a,b,c, ...spread]`)
- Functions, in a way; best described in the [Functions section](<TODO>)

## Let

If we want to bind a name to any of our literals, we use `let`.
