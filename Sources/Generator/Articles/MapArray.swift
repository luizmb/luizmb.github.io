import GeneratorCore

let mapArrayArticle = Article(
    title: "map on Array: Same Length, Same Order, New Values",
    slug: "map-array",
    emphasis: .text,
    draft: true,
    number: 22,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .functor, .dataStructures],
    blocks: [
        .heading(level: .section, text: "From one slot to many"),
        .paragraph("""
        The previous article looked at `map` on `Optional`: transform the contents, preserve the \
        container's shape. For `Optional`, the shape was binary — a value or nothing. `Array` is \
        the same idea with more slots:
        """),
        .code(language: .swift, source: """
        [1, 2, 3].map { $0 * 2 }   // [2, 4, 6]
        """),
        .paragraph("""
        Every element goes through the closure; every result lands in the same position it came \
        from. For an array, "shape" means two things: how many elements there are, and what order \
        they're in. `map` touches neither. Three elements in, three elements out, first stays \
        first, last stays last. Only the values change — and, possibly, their type: mapping \
        `String.init` over `[Int]` yields a `[String]` of the same length.
        """),
        .heading(level: .section, text: "What map refuses to do"),
        .paragraph("""
        That guarantee is easiest to see next to an operation that doesn't make it. `filter` is \
        allowed to drop elements — that's its whole job:
        """),
        .code(language: .swift, source: """
        [1, 2, 3].filter { $0 % 2 == 0 }                    // [2]

        [1, 2, 3].map { $0 * 2 }.count == [1, 2, 3].count   // true
        """),
        .paragraph("""
        `filter` took three elements and returned one. `map` can't do that — it never drops, never \
        duplicates, never reorders. The `count` comparison isn't true just for this example; \
        it's true for every array and every closure you'll ever pass. If you find yourself wanting fewer \
        elements out than in, you don't want `map`.
        """),
        .heading(level: .section, text: "Closures aren't required"),
        .paragraph("""
        `map` takes a function from element to result. A trailing closure is the habitual way to \
        hand it one, but any function with the right signature works — including one with a name:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }

        [1, 2, 3].map(double)      // [2, 4, 6]
        [1, 2, 3].map { $0 * 2 }   // [2, 4, 6]
        """),
        .paragraph("""
        Same call, same result. The named version often reads better once the transformation is \
        worth naming — `map(double)` says what happens; the closure says how.
        """),
        .heading(level: .section, text: "Two maps, one traversal"),
        .paragraph("""
        Named functions also make chaining honest. Two `map` calls in a row walk the array twice, \
        and the first walk allocates an intermediate array that exists only to be fed to the \
        second and thrown away. Composing the functions inside a single `map` does one walk and \
        one allocation:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }
        func increment(_ x: Int) -> Int { x + 1 }

        let twoPasses = [1, 2, 3].map(double).map(increment)
        let onePass = [1, 2, 3].map { increment(double($0)) }

        twoPasses              // [3, 5, 7]
        onePass                // [3, 5, 7]
        twoPasses == onePass   // true
        """),
        .paragraph("""
        The two-pass version reads better — one step per line. The one-pass version works less. \
        What makes the choice free is that they always produce identical output: rewriting \
        `.map(f).map(g)` as `.map { g(f($0)) }` is not an optimization that happens to hold for \
        this example, it's a property of `map` itself. A later article proves exactly why that \
        swap is always safe — for now, it's enough to know you can lean on it.
        """),
        .paragraph("""
        Next in the tour: `Result`, where the shape `map` preserves isn't a length or an order — \
        it's whether the value is a success or a failure.
        """),
    ]
)
