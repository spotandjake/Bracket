# Abstract and Algebraic Data Types

Bracket has relatively few primitive data types compared to most languages, just `records`, `tuples`, `enums` and `functions`, with everything else being derived from these. What makes them expressive is Bracket's powerful understanding of invariants, and whether a representation is abstract and visible. 

## Abstract Data Types

### The idea

An abstract data type is a type defined by its operations rather than its representation. A client knows that values of the type exist, that certain functions accept and return them, and that those functions behave as specified. It does not know (and cannot discover) what a value is made of.

Everything else follows from taking that ignorance seriously. If the representation is invisible it can be replaced. If it can be replaced, the code that uses the type need not be rewritten. If it need not be rewritten, it can be understood without reading the implementation. The classic formulation, from Liskov and Zilles and from Guttag, is that a type is a set of operations together with the laws they satisfy. Bracket does not ask programmers to write the laws down. It relies on the boundary and on refinement types, which let the compiler enforce what a specification would otherwise only describe.

Bracket has no `private` and no `public`. Instead, visibility is a property of where the declaration sits. A program is a tree of components and modules, and one statement moves things across its edges: `expose`. Anything not exposed is invisible to the other side and completely unnameable.

- A **component** is the outermost boundary: the unit of linking and distribution, and the point at which Bracket meets another language or a host runtime. Every type that crosses it must be nameable on the other side.
- A **module** is a static namespace inside a component. It exposes a signature that other modules can consume, the signature can include `modules`, `values` and `types`.

### Two kinds of exposure

`expose` does two very different things depending on what it is applied to.

| Declaration | What crosses the boundary |
| --- | --- |
| `expose let f = ...` | the value `f` and its type |
| `expose enum E { ... }` | `E` **and** its variants — transparent |
| `expose record R { ... }` | `R` **and** its fields — transparent |
| `expose E` | the name `E` and its kind — **abstract** |

The last row is the mechanism. `expose E` publishes that a type called `E` exists and that values of it may be passed, stored, and returned. It publishes nothing about how one is built or what is inside one. Outside the module `E` is a type you can hold but not open. The only things you can do with an `E` are what the module exposed alongside it.

#### An example

This module implements a set of integers. Its representation is a linked chain, its interface is three functions, and only the name of the type crosses the boundary.

```bra
module Set {
  // A chain of distinct integers, most recent first. Private:
  // clients cannot see the order, the sharing, or the box.
  @recursive
  enum Chain<a> {
    End,
    Link(a, Box<Chain<a>>)
  }
  abstract record Set {
    items: Chain<Int>
  }

  // The name crosses the boundary. The definition does not.
  expose Set

  @recursive
  let containsIn = func (chain, value) => {
    match (chain) {
      Link(head, rest) when head == value => true,
      Link(head, rest) => containsIn(unbox(reset), value),
      End => false,
    }
  }

  expose let empty = func () => Set(End);
  expose let contains = func (set, value) => containsIn(set.items, value);
  expose let insert = func (set, value) => {
    if (contains(set, value)) {
      set
    } else {
      Set(Link(value, box(set.items)))
    }
  };
}
```

Inside the module, `set.items` is ordinary field access and `Set(...)` is an ordinary constructor call. Outside, neither exists. A client sees exactly this:

```text
Set                 // a type; no fields, no variants, no constructor
empty    : () -> Set
insert   : (Set, Int) -> Set
contains : (Set, Int) -> Bool
```

### Invariants

Hiding the representation is half the benefit. A field may carry a refinement — a constraint every value of it must satisfy — written with the `where` keyword.

```bra
type Day = Int where 1 <= day <= 31;

record Month {
  day: Day,
  month: Int where 1 <= month <= 12
};
```

A `Day` is an `Int` known to be in range, and the knowledge is part of the type. A function that accepts a `Day` need not re-check it, and a function that produces one must establish the constraint or be rejected.

Now combine the two mechanisms. If `Day` is exposed by name only, the only `Day` values that can exist are the ones the module created, and it created them through a constructor that had to follow the constraint. The hidden representation makes the constructor the only entry point, and the refinement constrains that entry point such that any `Day` a client holds is in range.

The same argument works without refinement types. The `Set` above has an invariant (no duplicates) and `insert` maintains it by checking `contains` first. Nothing in the compiler reads that invariant; it merely holds because `insert` is the only exposed function that returns a new `Set`, and the only other way to get one is `empty`. Restricting construction to one point is what makes an invariant holdable, and that is exactly what a private representation does.

### Boundary promises

**Representation independence:** A client that uses only the exposed interface is valid against any implementation of it. The `Set` above can be rebuilt with any other algorithm (like a binary search tree):

```bra
record Set {
  root: Tree<Int>          // private: a search tree of the elements
}
expose Set
expose let insert   = func (set, value) => Set(bstInsert(set.root, value));
expose let contains = func (set, value) => bstContains(set.root, value);
```

The names, the types, and the observable behavior of `insert` and `contains` are unchanged, while `contains` has gone from linear to logarithmic time without any surrounding changes.

**Substitutability:** Two implementations with the same interface are interchangeable, because no client can distinguish them. That is true for the type checker and the programmer, but definitely *not* true for the build system: two modules are equivalent only when they share an identifier, an interface, and a content hash. Swapping the representation therefore produces a different module. Clients need no source change, but the compiler sees the change and rebuilds dependents.

**No leaks:** The boundary is only as strong as what is exposed. A signature cannot mention a type the client cannot use, so a helper that takes a `Chain` cannot be exposed unless `Chain` is exposed with it. The compiler forces that choice into the open rather than letting a private type ride along in a public signature.

### Interfaces without traits

Bracket has no high level primitives for [ad-hoc polymorphism](https://en.wikipedia.org/wiki/Ad_hoc_polymorphism). In plain english, Bracket provides no classes, traits or any other higher level form of abstraction that you may be used to. However, this is a key part of its language design, since the goal of Bracket is to be simple. Instead, we provide facilities to make functions as composable as possible, allowing functions to fill the gap.

Imagine a simple generic `Set`: in most cases it's fine if you have a simple `Set<Number>` or `Set<UserData>`. However, you may eventually want to override how equality is handled. In another language you may make a subclass `class UserDataSet extends Set` and override the equality operator. In Bracket, you pass the equality function as a function: `contains: (eq=(a, a) => Bool, value: a, set: Set<a>) => Bool`, and you might call it like `contains(eq=(a, b) => a - b == 0, 1, set)`. 

## Algebraic Data Types

An algebraic data type is a type whose values are built by constructing them, and whose set of shapes is closed. Bracket calls them `enum`, paired with `record` and tuples for the product half.

- A **product** of `n` parts has the product of their sizes. A tuple `(Bool, Bool)` has `2 × 2 = 4` values.
- A **sum** of variants has the sum of their sizes, because a value is exactly one variant. `Option<a>` has `1 + |a|` values: one `None`, or one `Some` per `a`.
- A **function** `A -> B` has `|B|^|A|` values, which is why functions are the exponential, and why Bracket's first-class functions are a third operation on types rather than a special case.

Every type you can write in Bracket is a sum of products, plus functions and references. That closure is what makes the types algebraic rather than merely structured. An example is the search tree:

```bra
@recursive
expose enum Tree<a> {
  Leaf(a),
  Node(Option<Box<Tree<a>>>, a, Option<Box<Tree<a>>>)
}
```

Read it as arithmetic and the design becomes visible. `Tree<a>` is a sum of two variants. `Leaf` carries one `a`; `Node` carries a product of three things: an optional left child, the element, and an optional right child. `Option` is itself a sum, so "no child" is a value rather than a null; `Box` is Bracket's explicit reference, so a child is behind a pointer rather than inline. Neither absence nor indirection is implicit, which is why `@recursive` is needed at all: the type mentions itself, and only the explicit `Box` makes the definition finite.

Construction and destruction are two views of one declaration. The variants construct; `match` destroys, and it is the only way to take an enum apart. Because the variants are closed and no module can add one later, the compiler can check that a match covers every case:

```bra
match (tree) {
  Node(_, value, _) | Leaf(value) where value == target => true,
  Node(_, value, Some(right)) where value < target =>
    contains(unbox(right), target),
  Node(Some(left), value, _) where value > target =>
    contains(unbox(left), target),
  Leaf(_) | Node(_, _, _) => false,
}
```

Four things happen here, and all four follow from the type being algebraic. Patterns nest, so `Some(left)` reaches through the option and the box in one step. Patterns alternate, so `Node(_, value, _) | Leaf(value)` binds `value` in either shape. Patterns guard, so `where` refines a case by a condition the compiler carries into the right-hand side. And the last case makes the match total, which the compiler verifies and which would fail to compile the day a third variant were added.

In conclusion, an algebraic type publishes its structure: the variants are part of the interface and anyone may match on them. An abstract type withholds its structure: the name is the interface, and matching is impossible because the variants are not nameable. They are not rivals but the two ends of one "dial", and in Bracket the dial is a single declaration. Changing `expose enum Tree<a> { ... }` to `expose Tree` is the entire migration from "clients may match on this" to "clients may only call these functions". The type, its variants, and every internal `match` stay exactly as they were. Only what crosses the boundary changes. Thus, algebraic data types describe what a value is, and abstract data types decide who is allowed to know.
