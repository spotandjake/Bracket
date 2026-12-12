# Program Structure

When writing code in any programming language the first problem you'll encounter is how do you structure that code? Bracket tries to solve this problem from the start by keeping things simple with a small number of utilities.

## Sources

Unlike most languages, Bracket doesn't actually give files any semantic role, instead we define abstract sources? So what is a source and how is this different? In short a source is a container, that can hold a textual representation of your code, it could be a file, a URL, or even a database connection as long as the compiler is provided with the needed tools to understand it.

So, does Bracket have files then? Yes, you have to put your code somewhere; but the main difference is that while most compilers compile files, we compile program constructs which come from files. This separation is really important for correctness, and the semantic differences have a meaningful impact on how you should read and interpret a program. Bracket will never arbitrarily access random files on your disk unless you specifically tell it the location of a source and to look there.

## Components

The highest level construct in our program is a Component, every program has a Component at it's heart if you want to know more about the specific of what Components are and how they work please read the [Component Section](<TODO>), the main goal of this section is to establish where components fit into our language structure.

In most Bracket programs you are only going to have one program, liked named `Program` or with the name of your library, if you don't write one down the compiler will automatically wrap your entry module in a component for distribution. Components aim at providing a re-usable and cross language definition of a package that can be composed with other components to create an application.

What Bracket's component system does is make designing software by composition smooth and simple. Ideally, you can build an application just by identifying what functionality you need and finding components which implement that behaviour. Since components sit at the highest level of code organization in Bracket, above modules and functions, they let us structure our software as a set of independent blocks that are responsible for a segment of the application's functionality.

The implementation of a component, where it comes from, and even the language it was written in should be largely irrelevant to the program consuming it. Components provide a boundary between independently developed pieces of software, allowing them to be composed into a single application without requiring them to share a language, compiler, or implementation. For example, want a solution for interacting with eCommerce; simply link the one component defining that system and you have everything you need, regardless of which ecosystem it was written for (C, Python, JS, etc.).

Again, if you're interested in exactly how and why components are like this, you can read the [Component Section](<TODO>) for more information.

## Modules

Modules are the second level, and you'll **need** to be familar with these. Bracket's modules are extremely similar to static namespaces, but with more explicit signatures than you may be used to.

Modules are a collection of expressions and literals. The exact contents can simply be a list of expressions that we run in-order, or can be as complex as a library for implementing a collection of different data structures. They're a way to name different certain blocks of code within the language, organize code into small, portable units, and as a way to abstract and privatize information.

Every component must have at least one module defined within it.

Declaring a module is as follows:

```
module ModuleName {
  // contents of the module
}
```

A module provides a signature when you `expose` values. By default, everything defined within a modules is private and accessible only by the module itself and anything defined within it. If you want to be able to access one of a module's elements from outside of it, you'd need to expose it by putting the `expose` keyword at the start of the expression you want to make public. A lot of Bracket's features are designed to be opt-in to minimize the chance that you accidentally write code with unintended permissions or behaviours. `expose` can, in a way, be thought of as Bracket's version of the `public` access modifier from a language like C#, except that it only works on a per-statement level (exposing a module does not expose everything defined within that module implicitly).

Like components, modules also give us a nice way to compose different sections of code, but with the ability to directly understand that code. When we `expose` something from a module, we're giving access to that expression or submodule to everything above that module within the component. We can also nest modules together (define a module within a module) to create submodules, allowing for more separation and organization if so desired.

An important note with `expose` is that exposes everything about the associated expression, which might not always be what you want. For example, let's say you're writing code which needs to work a type you've defined in another module called `User`:

```bra
expose record User {
  name: String
}
```

While you know now what this type is within your context and can write the code you need, the module you're pulling this from never wanted to show the exact definition of `User` and its properties. Bracket lets you solve this problem with the `abstract` keyword, which can be used like so in our example:

```
abstract record User {
  name: String
}
```

This still lets the module sourcing `User` give access to the type, while hiding the properties which define it.

### Top Level Statements

// can't really remember myself what these are in our language
<Explain some of the top level statements>

<enter into why there are so few> 

### Expressions

In Bracket, nearly every line of code you read or write _is_ an expression.

<Finish why there are so few statements and how most things can just be an expression>
<Enter into expressions and how they are the start of dynamic code and the body of a module>
<Give enough info so people understand expressions but then link to an expressions page for their description>

There is a lot of important stuff around expressions in Bracket, which you can read about in the [Expressions Section](<TODO>).

## Linking

`from "source" include "module_name"`

We link the specified code from the source by interfacing with whatever method is needed based on the source (file reading, database query, JSON parsing), add that module's contents to a tree of modules bodies we create during compilation, and end by adding the module's name to another tree that handles the scoping of our components and modules. // `as` keyword //
<Explain how linking takes from a source>
<Linking pulls a module from the source and then we refer to the module by its name from there on out not via the file or location>
<Explain how the program can be broken into two sets of a tree's a bunch of module bodies and then a tree of component and modules>
