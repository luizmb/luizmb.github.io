import CoreFP
import GeneratorCore

let compositionIsAssociativeArticle = Article(
    title: "Composition Is Associative",
    slug: "composition-is-associative",
    emphasis: .text,
    draft: true,
    number: 17,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .composition, .laws, .math],
    blocks: [
        .heading(level: .section, text: "Two groupings, one answer"),
        .paragraph("""
        Take three small functions: double an `Int`, turn it into a `String`, then wrap that \
        string in a greeting. Chained together they form a little pipeline — but a pipeline of \
        three functions can be built two different ways, depending on which pair you compose \
        first.
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }

        func double(_ x: Int) -> Int { x * 2 }
        func describe(_ x: Int) -> String { "\\(x)" }
        func greet(_ s: String) -> String { "Value: \\(s)" }
        """),
        .paragraph("""
        Compose `double` with `describe` first, then compose the result with `greet`. Or compose \
        `describe` with `greet` first, then compose `double` with that. Two different call \
        trees, built in two different orders:
        """),
        .code(language: .swift, source: """
        let leftGrouped = compose(compose(double, describe), greet)
        let rightGrouped = compose(double, compose(describe, greet))

        leftGrouped(21)   // "Value: 42"
        rightGrouped(21)  // "Value: 42"

        leftGrouped(21) == rightGrouped(21)   // true
        """),
        .paragraph("""
        Same input, same output, regardless of which pair got composed first. That's not a \
        coincidence specific to these three functions — it holds for any `f`, `g`, `h` whose \
        types line up end to end.
        """),
        .heading(level: .section, text: "The associative law"),
        .paragraph("""
        Composition is associative: grouping the calls one way or the other never changes the \
        result. Written as an equation, with `f then g` meaning "run `f`, then feed its output \
        into `g`":
        """),
        .equation(mrow(mconcat([
            mi("(f then g) then h"),
            mo("="),
            mi("f then (g then h)"),
        ]))),
        .paragraph("""
        This isn't limited to three functions — it extends to a chain of any length. Take the \
        leftmost possible grouping of four functions and the rightmost possible grouping of the \
        same four functions, in the same order:
        """),
        .code(language: .swift, source: """
        func increment(_ x: Int) -> Int { x + 1 }
        func square(_ x: Int) -> Int { x * x }
        func exclaim(_ s: String) -> String { s + "!" }

        let leftmost = compose(compose(compose(increment, square), describe), exclaim)
        let rightmost = compose(increment, compose(square, compose(describe, exclaim)))

        leftmost(3)   // "16!"
        rightmost(3)  // "16!"

        leftmost(3) == rightmost(3)   // true
        """),
        .paragraph("""
        Every grouping in between — and there are several for four functions — lands on the \
        same `"16!"` too. Associativity applies pairwise, all the way through a chain of any \
        length.
        """),
        .heading(level: .section, text: "Why it matters: no parentheses to track"),
        .paragraph("""
        Because grouping never changes the outcome, a chain of composed functions isn't really a \
        tree of nested calls — it behaves like one flat sequence. You never have to stop and ask \
        "wait, does this compose with the two functions before it, or the two after it?" The \
        answer is: it doesn't matter, so stop asking.
        """),
        .paragraph("""
        That's what makes long pipelines tractable. Whether you're building one up left to right, \
        right to left, or assembling pieces in the middle and gluing them to the ends, the result \
        is the same function. Associativity is what lets you think of composition as concatenation \
        — one function after another after another — instead of a decision tree you have to get \
        right.
        """),
    ]
)
