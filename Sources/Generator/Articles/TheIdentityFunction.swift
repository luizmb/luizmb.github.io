import GeneratorCore

let identityFunctionArticle = Article(
    title: "The Identity Function: Doing Nothing, Precisely",
    slug: "identity-function",
    emphasis: .text,
    draft: true,
    number: 19,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .helpers, .composition, .laws],
    blocks: [
        .heading(level: .section, text: "A function that does nothing"),
        .paragraph("""
        Here's the whole thing:
        """),
        .code(language: .swift, source: """
        func identity<A>(_ a: A) -> A { a }
        """),
        .paragraph("""
        Call it with anything, and you get exactly that thing back. Not a copy transformed \
        somehow, not a default — the same value, untouched:
        """),
        .code(language: .swift, source: """
        identity(42)        // 42
        identity("hello")   // "hello"
        identity(3.14)      // 3.14
        """),
        .paragraph("""
        There's no branch, no computation, nothing to get wrong. `identity` is as simple as a \
        function can be. Its day-to-day uses — plugging a do-nothing transform into `compactMap`, \
        `flatMap`, and friends — already came up alongside `absurd` and `ignore` earlier in the \
        series. This article is about something else: what `identity` means to composition itself.
        """),
        .heading(level: .section, text: "The neutral element for composition"),
        .paragraph("""
        Plugging `identity` into a pipeline should feel like adding a step that isn't there. To \
        check that, build a small `compose`:
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(
            _ f: @escaping (A) -> B,
            _ g: @escaping (B) -> C
        ) -> (A) -> C {
            { a in g(f(a)) }
        }
        """),
        .paragraph("""
        `compose(f, g)` builds a new function that runs `f` first, then feeds its result into `g`. \
        Now pick a real function and compose it with `identity` on both sides:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }

        let leftIdentity = compose(identity, double)   // run identity, then double
        let rightIdentity = compose(double, identity)  // run double, then identity
        """),
        .paragraph("""
        Run all three against the same inputs and compare:
        """),
        .code(language: .swift, source: """
        for x in [1, 2, 3, 100] {
            print(double(x), leftIdentity(x), rightIdentity(x))
        }
        // 2 2 2
        // 4 4 4
        // 6 6 6
        // 200 200 200
        """),
        .paragraph("""
        Every row matches. Composing `identity` in front of `double`, or behind it, produces a \
        function indistinguishable from `double` on its own. `identity` didn't contribute a step — \
        it contributed nothing, precisely, and that's the point: whatever function it's composed \
        with passes through unchanged.
        """),
        .heading(level: .section, text: "The same role 0 and 1 already play"),
        .paragraph("""
        This isn't a new idea — it's a familiar one wearing a different outfit. Adding `0` to a \
        number changes nothing. Multiplying by `1` changes nothing:
        """),
        .code(language: .swift, source: """
        0 + 5   // 5
        1 * 5   // 5
        """),
        .paragraph("""
        `0` is the do-nothing element for addition. `1` is the do-nothing element for \
        multiplication. `identity` is the do-nothing element for composition — the "chain \
        functions together" operation. Each one is defined by the same property: combine it with \
        anything, using that operation, and you get that anything back, unchanged.
        """),
        .paragraph("""
        That property has a name — a neutral element — and it isn't specific to numbers. Any time \
        an operation has a value that leaves everything else alone when combined with it, that \
        value is playing the same role `0` plays for `+` and `1` plays for `*`. `identity` plays \
        it for composition. Keep that in mind — it's the exact fact the laws waiting near the end \
        of this series, the ones every well-behaved transformation has to obey, are going to lean \
        on.
        """),
    ]
)
