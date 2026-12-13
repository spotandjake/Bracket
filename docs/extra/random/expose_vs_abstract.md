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
