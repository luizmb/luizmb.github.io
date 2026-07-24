import CoreFP
import GeneratorCore

let lazyValuesArticle = Article(
    title: "Lazy Values: Functions of Zero Arguments",
    slug: "lazy-values",
    emphasis: .text,
    draft: true,
    number: 15,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .laziness, .currying],
    blocks: [
        .heading(level: .section, text: "Work you might not need"),
        .paragraph("""
        `let` runs its right-hand side immediately. If that right-hand side is expensive — and \
        the value might never be used — the work happens anyway:
        """),
        .code(language: .swift, source: """
        func expensiveReport() -> String {
            print("crunching...")
            return "42 pages"
        }

        let report = expensiveReport()   // prints "crunching..." right here, needed or not
        """),
        .paragraph("""
        Wrap the same computation in a function of zero arguments, and nothing runs until \
        somebody asks:
        """),
        .code(language: .swift, source: """
        let reportLater: () -> String = expensiveReport   // nothing printed

        print("nothing has run yet")
        print(reportLater())   // prints "crunching...", then "42 pages"
        """),
        .paragraph("""
        `reportLater` isn't a report — it's the recipe for one. Storing it costs nothing, passing \
        it around costs nothing, and if nobody ever calls it, the crunching never happens. Call \
        it twice and it crunches twice, though: a plain zero-argument function is deferral, not \
        caching.
        """),
        .heading(level: .section, text: "The limit of currying"),
        .paragraph("""
        The currying article showed partial application as trapping arguments one at a time: each \
        call captures one more input and defers the real work until the last one arrives. A \
        zero-argument function is that idea taken to its limit — every input already trapped (or \
        never needed in the first place), nothing left to supply except the go signal. The \
        `const` article built these without calling them out: `const("hello")` handed back a \
        `() -> String`, a value wearing a function's clothes, waiting to be asked.
        """),
        .heading(level: .section, text: "The algebra: a lazy A is just an A"),
        .paragraph("""
        The counting rule from the algebra of currying says a function type has as many \
        implementations as its output count raised to its input count. There's exactly one way \
        to call a zero-argument function — no choices to make — the same way `Void` has exactly \
        one value. Raise to the power of one and nothing happens:
        """),
        .equation(mrow(mconcat([
            mo("|"), mi("Void"), mo("→"), mi("A"), mo("|"),
            mo("="),
            msup(mi("A"), mn("1")),
            mo("="),
            mi("A"),
        ]))),
        .paragraph("""
        There are exactly as many zero-argument functions returning `A` as there are values of \
        `A` — each function is fully determined by the one value it returns. Wrapping a value in \
        `() ->` adds no information and loses none. The only thing it changes is when: an `A` \
        exists now; a `() -> A` is an `A` that exists on demand. That's the entire difference, \
        and the counting proves there is no other.
        """),
        .heading(level: .section, text: "Swift already does this"),
        .paragraph("""
        This pattern is built into the language in a few places, wearing sugar. `@autoclosure` \
        wraps an argument expression into a `() -> A` at the call site, so the callee decides \
        whether it ever runs:
        """),
        .code(language: .swift, source: """
        func log(_ message: @autoclosure () -> String, enabled: Bool) {
            if enabled {
                print(message())
            }
        }

        func buildDebugDump() -> String {
            print("building expensive dump")
            return "dump"
        }

        log(buildDebugDump(), enabled: false)   // prints nothing — the dump is never built
        log(buildDebugDump(), enabled: true)    // prints "building expensive dump", then "dump"
        """),
        .paragraph("""
        The call site reads like an eager call, but `buildDebugDump()` only executes when \
        `enabled` is true — with logging off, the expensive dump is never assembled at all. \
        `assert` does exactly this with its message parameter, which is why a costly description \
        in an assertion is free in release builds. And `lazy var` is the same idea again, plus \
        caching: defer the work until first access, then keep the result.
        """),
        .paragraph("""
        All of it is one move — the value you might need later, stored as the function that \
        produces it. Laziness isn't a feature bolted onto Swift; it falls out of functions being \
        values, applied at the degenerate case of zero arguments.
        """),
    ]
)
