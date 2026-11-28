<!-- TODO: Language name header -->
<!-- TODO: Basic language description -->

## Program Organization

This section describes the higher level syntax used for organizing programs, while some languages have many abstractions such as `traits`, `namespaces`, `classes`, `modules`, `files` these abstractions often make things more complicated then we otherwise need them to be.

The goal of these organizational constructs it to group related code and logic while providing abstraction and isolation from other parts of the code base.

### Files

While files are explicitly not a feature of our language I still figured we should discuss their role in organizing code.

Most languages make little separation between modules and files, or make no separation between files. Both of these models have major issues in the case of no separation, files have no isolation so modifying one can directly break another and it's not clear where things like globals are introduced into scope. The problem with making each file implicitly a module is that when you move to other file systems or to something like the web where there is no file system the entire model breaks down and many compilers introduce hacks. Instead we suggest that each file can contain a module or a component at it's root and when a file is included, you don't include the file but rather explicitly include the module in the file.

### Components

The component is the heart of our language, it provide a language level boundary to our program in such a way where components can be connected to host runtimes or other modules seamlessly, this is achieved by disallowing higher level concepts like generics at the interface and requiring all types be well defined.

Components are allowed to contain both other components and other modules, if no component exists within your project one will be introduced called `Program` or `Library` depending on the target of your project. 

Components are completely abstract they can be swapped in and out either at compile time or dynamically at runtime depending on compilation settings.

Modules expose an interface consisting of the following:
* Components
* Modules

```
component Program {
  component HashMap {
    module Main {}
  }
  module Main {}
}
```

### Modules

Modules on the other hand provide a scope level boundary to our program, they are completely static and can be thought of in a similar sense to namespaces, they are not first class however they can be nested as deeply as you want though a good sign that you are writing good code is that you are likely only nesting modules 2 levels deep.

Modules often have a very specific scope implementing a specific micro library or related subset of features, submodules can be used to further subdivide a larger module.

The body of modules contains module definitions, type definitions, variable definitions, and can contain generic top level code, when these definitions are exposed they are added to the modules interface.

Modules and components can access any exposed identifier along it's parents root path, this is to say that they follow similar scoping mechanics to regular code block scopes.

Two modules are considered equivalent if the three conditions are met:
* They share the same identifier
* They share the same interface
* They share the same content hash (A hash of the modules raw ast)

Modules expose an interface consisting of the following:
* Modules
* Values (Including functions)
* Types

```
module Main {
  module Hashmap {
    
    let toString = (rec) => {
      toString
    }
  }
  let x = 1;

  expose let z = 2;
}
```

## Module Body concepts

Below are some explanations of the code that can exist within a module.
### Top Level Statements
Our language treats most things are traditionally statements as expressions, however there is a small subset of restricted statements that can only appear directly within the body of a module. We refer to these as top level statements, for all intensive purposes they are the only statements in our language.

#### Includes
The include statement looks like `from "<Source>" include <Identifier>`, where `Source` is where included module or component is coming from normally this would be a file however in theory it could be a url, or really anything else the build tool can resolve. The `Identifier` is the name of the `module` or `component` itself and must match the name used in the `module` or `component`s definition, while this might seem annoying at first glance is requires you to duplicate the identifier, the compiler will give you an error if you use an incorrect name and the lsp will autofill the name for you, you can use `as <Identifier>` to alias the module to a new identifer, it is a convention to ensure that the name of a module or component matches the display name of the containing file or source. 

When a module is included it is automatically injected into the parent component and a reference is created to it.

The main code in modules is executed the first time a module is included based on the topological ordering of the dependency graph itself.

```
from "./file" include HashMap
from "./file" include HashSet as Set
```

#### Expose
The expose statement (name TBD), is used to expose an item outside to the outside world, either at the component level or at the module level. 

It is defined at the following syntax:
* `expose <let statement>`
* `expose <variable identifier>`
* `expose <module>`
* `expose <module identifier>`
* `expose <component>`
* `expose <component identifier>`
* `expose <type definition>`
* `expose <type identifier>`

There is also a packed form allowing people to expose multiple identifiers in a manner like `expose { a, b, c }`

The key similarity is that everything exposed must have a directly corresponding name to disambiguate it's use outside of the module, notably the name must be unique, (no duplicate values in the interface).

```
expose module Main {}
```

### Type Definitions

<!-- TODO: -->
### Variable Declarations

<!-- TODO: -->
### Expressions

<!-- TODO: -->
