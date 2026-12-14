---
layout: default
title: Program Structure
permalink: /program-structure/
---
## Program Structure

When writing code in any programming language the first problem you'll encounter is how do you structure your program? Bracket tries to solve this problem from the start by keeping things simple with a small number of utilities and patterns.

## Sources

In most languages you start by organizing your code into files, Bracket takes a different approach, and the compiler doesn't actually know about files. Instead we have abstract sources, so what is a source and how is it different? A short description is that a source is like a container, that contains a textual representation of your code, it could be a file, a URL, or even a database connection as long as the compiler is provided with the needed tools to understand it.

So, does Bracket have files then? Yes, you have to put your code somewhere; but the main difference is that while most compilers compile files, we compile program constructs (`modules` & `components`) which come from files. This separation is really important for correctness, and the semantic differences have a meaningful impact on how you should read and interpret a program. Bracket will never arbitrarily access random files on your disk unless you specifically tell it the location of a source and to look there.

## Components

The highest level construct in our program is a Component, every program has a Component at it's heart if you want to know more about the specific of what Components are and how they work please read the [Component Section](<TODO>), the main goal of this section is to establish where components fit into our programs structure.

In most Bracket programs you are only going to have one component, likely named `Program` or with the name of your project, if you don't write one down the compiler will automatically wrap your entry module in a component for distribution. Components aim at providing a re-usable and cross language definition of a package that can be composed with other components to create an application.

Components re-imagine the way software is built from the ground up. When building an application, normally you might grab the libraries you need from your language's package manager and build an app. Instead of that, Bracket gives you the utilities to compose your own application out of smaller and re-usable packages. Bracket aims to make the process of building an app a matter of picking right pieces of functionality you need and composing them together. Since components sit at the highest level of code organization in Bracket, above modules and functions, they let us structure our software as a set of independent blocks that are responsible for a segment of the application's functionality.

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

### Top Level Statements

Bracket has the following top level statements:

- module
- from
- expose
- abstract
- type
- enum
- record

As stated above, modules are a way to organize code within Bracket, and a quite pivotal in its structure.

`expose` and `abstract` are keywords that let us reveal certain modules, variables, functions, etc. to external code. While `expose` is flexible in being applied to anything in a module or the module itself, `abstract` is limited to being applied to any ADTs or data types defined within a module.

For example, let's say you're writing code which needs to work a type you've defined in another module called `User`:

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

The reason that there are so top-level statements is that you don't really need that many. After giving the tools for users to define their own types, modify the different tiers of access data can have, and means to configure the structure of a program, anything extra would make harder to focus on building the tools needed to solve problems. Plus, there doesn't need to be a lot of top level statements when you have the kind of expressions that Bracket has.

### Expressions

In Bracket, nearly every line of code you read or write _is_ an expression. This makes it a lot easier to understand how a program is written in Bracket, as any lines dedicated to handling the structure of the program is an expression we evaluate (mathematical, logical, etc.). That power is also why there are so few top level statements in bracket, as most of the functionality of the language lies in our expressions.

Expressions are the body of any module you write, and are what lets us write dynamic code. Bracket's expressions are what you'll use to declare and call functions, define data types and create variable of those data, and a lot of other functionality that would be done by statements in another language.

There is a lot of important stuff around expressions in Bracket, which you can read about in the [Expressions Section](<TODO>).

## Linking

When projects start to grow large, it is good to be able to separate the different sections of code that build it into their own separate files. The same can be said if you're trying to use code that someone else has written somewhere. For Bracket, that location could be another file (Bracket, C#, Rust, or any other language), a JSON object, or some database query. Wherever you're pulling code from to link and use in your project, the `from` statement lets you get and use it.

The syntax for the `from` statement is as follows ([]'s == optional):

`from "source" include "module_name" [as "aliased_name"]`

We link the specified code from the source by interfacing with whatever method is needed based on the source (file reading, database query, JSON parsing), add that module's contents to a tree of modules bodies we create during compilation, and end by adding the module's name to another tree that handles the scoping of our components and modules.

How `from` works is that, at compile time, we pull the text from our source, the method for which depends on what kind of source it is, and search through to find the defined module. Once we find the associated module, there are two things that Bracket does to process it. First, we take the module with its name, and a prepended hash of its contents as a way to ensure uniqueness if there are multiple modules with the same name from different sources, and stick it into a tree that defines the component-module hierarchy of the program for resolving scope. Secondly, we store the module's body in a separate tree, again for scoping purposes.

The optional `as` component we can add to the statement is just a way to change the name you refer to a module by for convenience of the programmer, alongside a little more control over the name that it is given the component-module hierarchy.
