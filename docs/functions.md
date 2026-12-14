---
layout: default
title: Functions
permalink: /functions/
draft: false
---

# Functions

Beyond Bracket's main program structure, functions are the core utility provided for organizing expressions and making them reusable. In fact, they're really the only utility provided. While Bracket isn't a purely functional language, it's heavily modelled after functional languages and their programming practices. As such, function composition, application, and recursion are some of the primary programming patterns you'll encounter throughout the language.

Functions in Bracket are **first-class values**. In other words, they're treated just like any other piece of data and can be stored in variables, passed to other functions, and returned as values. While this might seem novel or frightening to some people, most of the languages you're already using support first-class functions. Bracket just leans into it.

A function in Bracket can be defined like so:

```bra
func (x, y) => x + y;
```

At first glance, you may notice a few things are missing (for instance: names, types, braces, and a `return` statement). We'll cover all of those shortly.

## Naming Functions

This section may be somewhat misleading, as functions in Bracket don't actually have names. Instead, functions are just pieces of data, and they're bound to identifiers just like any other value. If we want a function we can refer to as `add`, we simply bind it to a variable of that name:

```bra
let add = func (x, y) => x + y;
```

The important distinction is that we're not explicitly naming the function, we're saying that `add` refers to it. This might seem like a minor difference, but it gives us some additional flexibility. For instance, if you wanted to "change its name" in the future, you could simply write `let sum = add;`.

## Types

Like most values in Bracket, function signatures are implicitly inferred from their implementation. In the previous example, we can establish that `x` and `y` must be `Numeric` because the `+` operator expects numeric inputs. We can also establish that the result of `+` is `Numeric`, so the function signature must satisfy `(Numeric, Numeric) => Numeric`. If you want to learn more about this process, please see our documentation on [Type Inference](<TODO>).

If you want to write the signature more explicitly, the following example shows all the syntax you'll need. Note that you don't need to write the signature twice or annotate everything, you can specify as much or as little as you want, and Bracket will infer the rest.

```bra
let add: (Number, Number) => Number = func (x: Number, y: Number): Number => x + y;
```

This example shows two ways of annotating a function. The first is a function signature, `(Number, Number) => Number`, applied directly to the binding. The second is annotating the parameters and return type on the function itself: `func (x: Number, y: Number): Number => x + y`.

Normally, you'd only annotate the function itself. Annotating the binding as well is useful when you want to constrain the type of `add` independently of the specific implementation assigned to it, for example in the case of `let sum: (Number, Number) => Number = add;`.

## Braces & Returns

In the examples above, you may have noticed that the function body contains no braces, unlike what you might expect coming from a traditional C-like language. The reason for this is that everything in Bracket is an expression (you can read more about this in our [Expressions](<TODO>) section). As such, a function body is simply an expression that gets evaluated. This expression can be a basic expression, a block expression, or any other expression in the language, helping keep Bracket's syntax extremely orthogonal.

This raises some interesting questions about how returns work in Bracket. By default, Bracket uses **implicit returns**, meaning the result of the function body's expression is automatically returned. For instance:

```bra
func (a, b) => {
  1
}
```

This function will return `1`. If you want to return early from a function, you can use `return` explicitly. However, doing so disables implicit returns for that function, requiring every code path to end with an explicit `return` statement. This helps make return behavior more predictable and avoids mixing implicit and explicit returns within the same function.

## Labels & Defaults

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

## More Complex Features

Now that we understand the basics of how functions work in Bracket, it's time to explore what makes them so powerful. We'll look at higher-order functions, function composition, recursion, and partial application.

### Recursion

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

### Higher-Order Functions

Higher-order functions are essentially the idea that, instead of only having functions consume data, we can also have functions consume other functions (because they're just data). For example, our standard library provides `List.forEach(func (e) => print(e), lst)`. Here, we pass a user-defined function that performs an operation (printing) on every element in the list.

This allows us to build APIs that users can extend with their own behavior rather than simply consume. Higher-order functions can also return other functions, allowing us to build even more flexible and reusable abstractions.

### Composition

Function composition is the idea of combining multiple functions to produce a new operation. Rather than writing one large function that performs every step, we can break the problem into smaller functions and combine them together.

For example, imagine we have one function that converts a value to a string and another that wraps that string in quotes. We can combine these operations so that the output of the first function becomes the input of the second.

This makes it possible to build complex behavior from small, reusable pieces. It also encourages functions to have clear responsibilities, making code easier to understand, test, and maintain.

### Partial Application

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

## Syntax

The following isn't a formal grammar, but provides a good overview of the syntax used for defining functions, their parameters and signatures, as well as function application and partial application.

In the grammar below, `?` indicates an optional element, while `{}` indicates zero or more repetitions.

### Parameters

```ebnf
parameter = pattern, typeConstraint?, ("=", expression)? ;
```

A parameter can have a type constraint and a default value:

```bra
func (x: Number, y: Number = 0) => x + y;
```

### Function Expressions

```ebnf
function = "func", parameter, returnType?, "=>", expression, ";"
         | "func", "(", parameterList?, ")", typeConstraint?, "=>", expression ;

parameterList = parameter, {",", parameter} ;
returnType = ":", typeConstraint ;
```

Functions can be defined with a single parameter or a parenthesized parameter list:

```bra
func x => x + 1;

func (x, y) => x + y;
```

An optional return type can also be specified:

```bra
func (x: Number, y: Number): Number => x + y;
```

### Function Signatures

```ebnf
functionSignature = "func", parameterType, "=>", type
                  | "func", "(", parameterTypeList?, ")", "=>", type ;

parameterTypeList = parameterType, {",", parameterType} ;
parameterType = (label, "=")?, type ;
```

Function signatures describe the types of a function's parameters and return value:

```bra
func Number => Number;

func (Number, Number) => Number;
```

Labels can also be included in parameter types:

```bra
func (x=Number, y=Number) => Number;
```

### Function Application

```ebnf
application = expression, "(", argumentList?, ")" ;
argumentList = argument, {",", argument} ;
argument = (label, "=")?, expression ;
```

Functions are applied by providing arguments in parentheses. Arguments can be positional or labelled:

```bra
add(1, 2);

add(x=1, y=2);

add(x=1, 2);
```

### Partial Application

```ebnf
partialApplication = "partial", application ;
```

Partial application allows some arguments to be supplied while leaving others unspecified. The `_` placeholder indicates an argument that will be provided later.

```bra
let square = partial Number.pow(_, 2);

let printList = partial List.forEach(func (e) => print(e), _);

let iterList = partial List.forEach(_, lst);
```

The resulting function can then be applied with the remaining arguments:

```bra
square(4);
printList([1, 2, 3]);
iterList(func (e) => print(e));
```