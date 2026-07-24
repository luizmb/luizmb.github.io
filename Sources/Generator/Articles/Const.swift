import GeneratorCore

let constArticle = Article(
    title: "const: Ignoring Arguments on Purpose",
    slug: "const",
    emphasis: .text,
    draft: true,
    number: 8,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .helpers],
    blocks: [
        .heading(level: .section, text: "Ignoring the input"),
        .paragraph("""
        Some functions transform their input. Others just don't. `const` builds a function that \
        ignores whatever it's given and always returns the same value — useful more often than it \
        sounds.
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }

        [1, 2, 3].map(double)     // [2, 4, 6]
        """),
        .paragraph("""
        Compare that with a function that ignores its input completely:
        """),
        .code(language: .swift, source: """
        func const<Ignore, Return>(_ returnValue: Return) -> (Ignore) -> Return {
            { _ in returnValue }
        }

        [1, 2, 3].map(const(4))   // [4, 4, 4]
        """),
        .paragraph("""
        `const(4)` builds a brand-new function — of type `(Int) -> Int` here — that throws away \
        whatever it's handed and always returns `4`. The body is nothing more than \
        `{ _ in returnValue }`; `const` just gives that one-line pattern a name, so the intent — \
        ignore this, return that — is legible at the call site instead of buried in an inline \
        closure.
        """),
        .heading(level: .section, text: "Where this actually matters: tests"),
        .paragraph("""
        The inline-closure version reads fine for a one-off. It earns its keep once the function \
        you're replacing is a dependency — something injected so a real implementation can be \
        swapped for a fake one in tests.
        """),
        .code(language: .swift, source: """
        struct World {
            var api: (URL) -> Result<String, Error>
        }
        """),
        .paragraph("""
        In production, `api` hits the network. In a test, it doesn't need to — it just needs to \
        return something predictable:
        """),
        .code(language: .swift, source: """
        let world = World(api: const(.success("It worked")))
        """),
        .paragraph("""
        No `URLSession`, no server, no `{ _ in .success("It worked") }` repeated across every test \
        that needs this shape — `const` says exactly what's happening: whatever URL gets asked \
        for, the answer is always this one.
        """),
        .heading(level: .section, text: "One const, any number of arguments"),
        .paragraph("""
        The version above only ignores one argument. A dependency might take zero, two, or five — \
        writing a separate `const` for every arity gets old fast. Swift's parameter packs let you \
        write it once, for any number of ignored arguments at all:
        """),
        .code(language: .swift, source: """
        func const<each Ignore, Return>(
            _ returnValue: Return
        ) -> (repeat each Ignore) -> Return {
            { (_: repeat each Ignore) in returnValue }
        }
        """),
        .paragraph("""
        `each Ignore` stands for zero or more type parameters at once — the compiler fills in \
        however many the call site needs. The same `const` now covers every shape:
        """),
        .code(language: .swift, source: """
        let alwaysHello: () -> String = const("hello")
        let alwaysFour: (Int) -> Int = const(4)
        let ignoreThree: (Int, String, Bool) -> Double = const(3.14)
        """),
        .paragraph("""
        This relies on parameter packs, a relatively recent Swift feature, and the exact pattern \
        above has had rough edges on some compiler versions — if it crashes your build, a handful \
        of fixed-arity overloads (zero, one, two, three arguments) covers the same ground with \
        none of the risk.
        """),
    ]
)
