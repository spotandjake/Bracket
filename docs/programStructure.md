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

Again, if you're interested in exactly how and why components are like this, you can read the [Component Section](<TODO>) for more information.

## Modules

Modules are the second level of this hierarchy, and they should become very familiar as they are the main construct for organizing and abstract your code. Bracket's modules are somewhat similar to static namespaces, expect they provide more explicit signatures than you may otherwise be used to.

Modules are best though of like libraries, though not every module is going to be a library some may just be a place you put code. Modules can exist at the top level, inside a component or even in another module. Modules provide a strict signature based on what is being exposed and can be used to abstract code or simply organize it.

Every component must have at least one module defined within it.

Declaring a module can be done as shown:

```
module ModuleName {
  // contents of the module
}
```

A module provides a signature when you `expose` values. By default, everything defined within a module is hidden and accessible only within the module itself. If you want to be able to access one of a module's elements from outside of it, you'd need to expose it, with the `expose` keyword. A lot of Bracket's features are designed to be opt-in to minimize the chance that you accidentally write code with unintended permissions or behaviours. Importantly, you can only use `expose` on named entities, as there's no sense in trying to directly refer to `1 + 2`, rather than a variable or function that describes that behaviour.

Just like components, modules aim to give us a nice way of organizing our software and making it reusable. Modules are more useful inside of Bracket because they exist completely within inside of the program, letting the compiler have a lot more information about values and their type. We can also nest modules together (define a module within a module) to create submodules, allowing for more separation and organization if so desired.

### Top Level Statements

Bracket has the following top level statements:

- type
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

The reason that there are so top-level statements because we want to make everything an expression. Unfortunately, that isn't quite possible for _everything_ needed with a program, so we've defined as small and diverse a set as possible of powerful operations to maintain programming constructs.

### Expressions

In Bracket, nearly every line of code you read or write is an expression. This makes it a lot easier to understand how a program is written in Bracket, as any lines dedicated to handling the structure of the program is an expression we evaluate (mathematical, logical, etc.). That power is also why there are so few top level statements in bracket, as most of the functionality of the language lies in our expressions.

Expressions are the body of any module you write, and are what lets us write dynamic code. Bracket's expressions are what you'll use to declare and call functions, define data types and create variable of those data, and a lot of other functionality that would be done by statements in another language.

There is a lot of important stuff around expressions in Bracket, which you can read about in the [Expressions Section](<TODO>).

## Linking

When projects start to grow large, it is good to be able to separate the different sections of code that build it into their own separate files. The same can be said if you're trying to use code that someone else has written somewhere. For Bracket, that location could be another file (Bracket, C#, Rust, or any other language), a JSON object, or some database query. Wherever you're pulling code from to link and use in your project, the `from` statement lets you get and use it.

The syntax for the `from` statement is as follows ([]'s == optional):

`from "source" include "module_name" [as "aliased_name"]`

Linking in Bracket is a rather semantic process, you tell the compiler you want to read data from a `source`, with the `from` statement like so: `from "source" include Module`, the compile reads the data from the source and pulls out the module. The `source` can be something local to your project, like another component or module, or search farther from your project via a parsed JSON object, hosted file, database hook, et cetera.

Now that we have the module we want we can inject it into your program in a rather semantic manner, <TODO, SHOW A BUNDLED PROGRAM>, this is very similar to bundling, however, because the compiler is able to separate your program into a static structure and a set of modules, we can still achieve similar performance to compilers that link later on. The static structure of your program actually gives Bracket a much better understanding of how your specific program fits together than most compilers would be able to deduce.

How `from` works is that, at compile time, we pull the text from our source, the method for which depends on what kind of source it is, and search through to find the defined module. Once we find the associated module, there are two things that Bracket does to process it. First, we take the module with its name, and a prepended hash of its contents as a way to ensure uniqueness if there are multiple modules with the same name from different sources, and stick it into a tree that defines the component-module hierarchy of the program for resolving scope. Secondly, we store the module's body in a separate tree, again for scoping purposes.

The optional `as` component we can add to the statement is just a way to change the name you refer to a module by for convenience of the programmer, alongside a little more control over the name that it is given the component-module hierarchy.
