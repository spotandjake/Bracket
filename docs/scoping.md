---
layout: default
title: Scoping
permalink: /scoping/
draft: false
---

# Scoping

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

## Module Closures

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

## Function Closures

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

## Recursion

Recursion and mutual recursion are two special cases in Bracket's scoping rules. Normally, when resolving a binding, Bracket looks outwards through the enclosing scopes until it finds a matching declaration. However, when resolving a recursive declaration, we need to account for the binding currently being defined.

For ordinary recursion, this is relatively simple. When recursion is not enabled, the compiler ignores the binding currently being defined during lookup. When recursion is enabled, the current binding is included, allowing the declaration to refer to itself.

Mutual recursion makes this a little more complicated. Instead of including only the current binding, the compiler includes all bindings that are part of the same `and` declaration chain. This allows those bindings to reference each other, enabling mutually recursive definitions.

## Shadowing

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