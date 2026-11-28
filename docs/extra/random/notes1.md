## Program Structure and File Representation

## Grammatical Simplicity 
1) Almost everything that can be an expression is an expression (exceptions, `include`, `expose`)
2) No classes and traits, or higher order data types beyond (records types, adts types, tuples types)
3) The most complicated syntax is our patterning syntax for pattern matching ()
4) Arrays are just inlined records (Expand on this)
5) No explicit paradigm just paradamic idioms

## Explicit behavior and references
1) Inference either needs to be very predictable or we don't attempt it.
2) References must be explicitly defined on the type otherwise they are value types.
  1) To clarify the user has no control over what is actually on the heap or stack, just control over the indirection.
3) Immutable data is the default

## Protection
1) No Unexpected/Unwarned Runtime Errors (Beyond required oom errors)
  1) Type checking that enforces above
  2) No exceptions (only panic and results)


## Slide 0 - Title Slide
* Bracket
* Jake, Paul, Liam

## Slide 1 - Motivation
* High level abstractions that do not leak system behavior
* Safe code with basically no unexpected runtime exceptions
* Simplistic representations to make learning simple.
  * No Classes, No Traits, every datatype is simple.
* Simplistic user semantics that make writing code simple.
* Correct idioms by default
* A language is a sandbox (Every input should be well defined including IO and system Behaviors)
* Marks

## Slide 2 - Intended Audience and Applications
* High level

## Slide 3 - Key Features
* First class Functions
* Strong Typechecking (Entirely compile time)
* Dynamic Scoping and static program structure
* Explicit Program Structure / Tree / "NameSpacing" mechanics
* Powerful Types (Simple to the user)
* Powerful Type Inference
* Explicit reference mechanics & abstract references (References are indirection and views)
* Garbage collection

## Slide 4 - Program Structure and Modules
* Files contain code they are not modules (No concept of files beyond imports)
* Components are language level boundaries (These can be linked with other languages, component model or such)
* Modules (static namespaces, not first class)
  * TODO: Expand on this

## Slide 5 - Data Types

## Slide 6 - Patterns

## Slide 7 - 

## Slide 8 - Type System

## Slide 9 - Type Refinements

## Slide 10 - Inspirations
* Typing the numeric tower paper racket
* Liquid haskell paper
* ReasonML
* Wasm# Important Stuff

```re
type Array<a, length> =
  | { value: a, next: Array<a, length - 1> } where length > 0
  | { value: a };

type Vec3 = (Number, Number, Number);

type Option<a> =
  | Some(x)
  | None;

type Direction = 
  | North = 0
  | South = 1
  | East  = 2
  | West  = 3

type Box<a> = {
  mut value: a
}
```

## Program Structure and File Representation

## Grammatical Simplicity 
1) Almost everything that can be an expression is an expression (exceptions, `include`, `expose`)
2) No classes and traits, or higher order data types beyond (records types, adts types, tuples types)
3) The most complicated syntax is our patterning syntax for pattern matching ()
4) Arrays are just inlined records (Expand on this)
5) No explicit paradigm just paradamic idioms

## Explicit behavior and references
1) Inference either needs to be very predictable or we don't attempt it.
2) References must be explicitly defined on the type otherwise they are value types.
  1) To clarify the user has no control over what is actually on the heap or stack, just control over the indirection.
3) Immutable data is the default

## Protection
1) No Unexpected/Unwarned Runtime Errors (Beyond required oom errors)
  1) Type checking that enforces above
  2) No exceptions (only panic and results)


## Slide 0 - Title Slide
* Bracket
* Jake, Paul, Liam

## Slide 1 - Motivation
* High level abstractions that do not leak system behavior
* Safe code with basically no unexpected runtime exceptions
* Simplistic representations to make learning simple.
  * No Classes, No Traits, every datatype is simple.
* Simplistic user semantics that make writing code simple.
* Correct idioms by default
* A language is a sandbox (Every input should be well defined including IO and system Behaviors)
* Marks

## Slide 2 - Intended Audience and Applications
* High level

## Slide 3 - Key Features
* First class Functions
* Strong Typechecking (Entirely compile time)
* Dynamic Scoping and static program structure
* Explicit Program Structure / Tree / "NameSpacing" mechanics
* Powerful Types (Simple to the user)
* Powerful Type Inference
* Explicit reference mechanics & abstract references (References are indirection and views)
* Garbage collection

## Slide 4 - Program Structure and Modules
* Files contain code they are not modules (No concept of files beyond imports)
* Components are language level boundaries (These can be linked with other languages, component model or such)
* Modules (static namespaces, not first class)
  * TODO: Expand on this

## Slide 5 - Data Types
* number
	* integers
	* floats
* boolean
* record
* option
* box/ref


## Slide 6 - Patterns
* not done via regular expressions
	* supported in our language as a means of pattern matching?
* lets us respond to data without having to always know its exact structure or data

## Slide 7 - 

## Slide 8 - Type System
* want a very strong inference system with strong types
* never want a programmer to have to declare a type directly for simple applications
	* inference is strong enough that it never makes an incorrect inference either
* want this inference to also extend to a type-instance's value as well
	* leads into the next slide...

## Slide 9 - Type Refinements
* want to be able to make assertions about what the value of a variable can be
	* directly through .assert statements
		* wanting to hide this mainly on the development of the language
		* discourage programmers from having to use these themselves
	* implicitly from a statement's relation to if-statements or "where" keyword


## Slide 10 - Inspirations
* Typing the numeric tower paper racket
* Liquid haskell paper
* ReasonML
* Wasm
