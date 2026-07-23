import GeneratorCore

let mapArticle = Article(
    title: "map: Transforming What's Inside",
    slug: "map",
    emphasis: .text,
    draft: true,
    blocks: [
        .heading(level: .section, text: "Same container, new contents"),
        .paragraph("""
        Take an array of numbers and double each one:
        """),
        .code(language: .swift, source: """
        [1, 2, 3].map { $0 * 2 }   // [2, 4, 6]
        """),
        .paragraph("""
        Three numbers went in, three numbers came out, in the same order. Nothing about the \
        array itself changed — not its length, not the position of any element. Only the values \
        living inside it changed. That's the whole contract of `map`: transform every value \
        inside a container, and leave the container's own shape untouched.
        """),
        .heading(level: .section, text: "What \"shape\" excludes"),
        .paragraph("""
        `filter` is a useful contrast, precisely because it doesn't make that promise:
        """),
        .code(language: .swift, source: """
        [1, 2, 3].filter { $0 % 2 == 0 }   // [2]
        """),
        .paragraph("""
        Three elements in, one element out. `filter` is allowed to drop things — that's the \
        point of it. `map` is not. One array in, one array of the exact same length out, every \
        single time, no matter what the transforming function does:
        """),
        .code(language: .swift, source: """
        let source = [1, 2, 3]
        let mapped = source.map { $0 * 2 }

        source.count == mapped.count   // true, always
        """),
        .paragraph("""
        That guarantee is what makes `map` predictable to reason about. You never need to check \
        whether the result is shorter, longer, or reordered — the shape is invariant, by \
        construction.
        """),
        .heading(level: .section, text: "The same idea on Optional"),
        .paragraph("""
        Arrays aren't the only container. `Optional<Int>` is a container that holds either one \
        value or none, and it has the same `map`:
        """),
        .code(language: .swift, source: """
        let some5: Int? = 5
        some5.map { $0 * 2 }   // Optional(10)
        """),
        .paragraph("""
        No manual unwrap, no manual rewrap into `.some` — `map` reaches into the `Optional`, \
        transforms the value if there is one, and puts the result back in the same kind of \
        container. And when there's nothing inside:
        """),
        .code(language: .swift, source: """
        let none5: Int? = nil
        none5.map { $0 * 2 }   // nil
        """),
        .paragraph("""
        `map` correctly does nothing. There's no value to transform, so the function you passed \
        never even runs — you get `.none` handed straight back. This is the exact same shape \
        as the array case: array-shape is length, `Optional`-shape is "present or absent", and \
        in both cases `map` changes only what's inside, never the shape itself.
        """),
        .heading(level: .section, text: "map composes"),
        .paragraph("""
        Composing functions before mapping and mapping twice give identical results — this \
        follows from function composition, which earlier articles already established:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }
        func describe(_ x: Int) -> String { "value: \\(x)" }

        [1, 2, 3].map(double).map(describe)
        // ["value: 2", "value: 4", "value: 6"]

        [1, 2, 3].map { describe(double($0)) }
        // ["value: 2", "value: 4", "value: 6"]
        """),
        .paragraph("""
        Two passes over the array or one — the output is the same array of strings, element \
        for element. Mapping with `f` and then mapping with `g` is the same as mapping once \
        with `g` composed after `f`. `map` doesn't just transform contents; it does so in a way \
        that respects composition, which is what makes chains of `map` calls safe to fuse into a \
        single pass — one traversal of the array, one result allocated, no intermediate copy that \
        exists only to be thrown away. The two-pass version reads better; the one-pass version \
        works less; the guarantee that they're interchangeable is what lets you pick freely.
        """),
        .heading(level: .section, text: "The general shape: Functor"),
        .paragraph("""
        `Array` and `Optional` look unrelated on the surface — one holds many values, the other \
        holds at most one. But both give you a container, a `map` that reaches inside without \
        you unwrapping anything by hand, a guarantee that the container's own shape survives \
        untouched, and a `map` that respects composition. Any type with that shape is called a \
        Functor in the broader field — it's not specific to arrays or optionals, and it's not \
        tied to any particular library. What makes a `map` implementation actually lawful — \
        beyond "it compiles and looks right" — is exactly what the next article covers.
        """),
    ]
)
