import GeneratorCore

let functionCompositionArticle = Article(
    title: "Function Composition: Chaining A -> B and B -> C",
    slug: "function-composition",
    emphasis: .text,
    draft: true,
    number: 16,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .composition],
    blocks: [
        .heading(level: .section, text: "Two functions, chained by hand"),
        .paragraph("""
        Take two ordinary functions. One turns an `Int` into another `Int`, the other turns an \
        `Int` into a `String`:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }
        func describe(_ x: Int) -> String { "value is \\(x)" }
        """),
        .paragraph("""
        Nothing stops you from feeding the output of one straight into the other:
        """),
        .code(language: .swift, source: """
        describe(double(5))   // "value is 10"
        """),
        .paragraph("""
        `double(5)` produces `10`. `describe(10)` produces `"value is 10"`. Read right to left, \
        the call already tells the whole story: take a number, double it, then describe it. \
        There's no new concept here — just two calls, one nested inside the other.
        """),
        .heading(level: .section, text: "Naming the chain"),
        .paragraph("""
        The nested call works, but it only exists at the call site — write `describe(double(5))` \
        again somewhere else and you're re-deriving the same shape from scratch. What you actually \
        want is a single function, of type `(Int) -> String`, that does both steps. Building one \
        is a two-line wrapper:
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }
        """),
        .paragraph("""
        `compose` takes a function from `A` to `B` and a function from `B` to `C`, and hands back \
        a function from `A` to `C`. The body does exactly what the manual version did — call `f`, \
        then call `g` on the result — just wrapped in a closure instead of written out at every \
        call site:
        """),
        .code(language: .swift, source: """
        let describeDouble = compose(double, describe)

        describeDouble(5)          // "value is 10"
        describe(double(5))        // "value is 10" — same result, same steps
        """),
        .paragraph("""
        `describeDouble` is not a call — it's a value, of type `(Int) -> String`, that you can \
        pass to `map`, store in a struct, or hand to another function, exactly like `double` or \
        `describe` themselves.
        """),
        .heading(level: .section, text: "Why give the pipeline a name"),
        .paragraph("""
        The payoff isn't visible with just one pair of functions — it shows up once you have \
        several small ones lying around and start combining them differently. `compose` doesn't \
        care what `A`, `B`, and `C` are, so the same function builds any A-to-C pipeline out of any \
        A-to-B and B-to-C pair you already have:
        """),
        .code(language: .swift, source: """
        func isEven(_ x: Int) -> Bool { x % 2 == 0 }
        func flagged(_ b: Bool) -> String { b ? "yes" : "no" }

        let describeParity = compose(isEven, flagged)

        describeParity(5)   // "no"
        describeParity(6)   // "yes"
        """),
        .paragraph("""
        `describeParity` was never written directly — it fell out of two functions that already \
        existed. That's the actual value of `compose`: once it exists, building a new function \
        out of two old ones stops being a closure you open and hand-derive, and becomes a single \
        call whose result you can name and reuse. Some languages give this pattern its own infix \
        operator symbol so pipelines read left to right instead of nesting parentheses — the idea \
        is the same either way, just the spelling changes.
        """),
        .paragraph("""
        This article only covers chaining two functions end to end. Whether `compose(f, g)` then \
        composed with `h` gives the same result as `f` composed with `compose(g, h)`, and how far \
        you can push this style before the code stops reading like normal function calls, are the \
        next two questions — not this one.
        """),
    ]
)
