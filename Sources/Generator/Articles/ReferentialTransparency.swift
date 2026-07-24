import GeneratorCore

let referentialTransparencyArticle = Article(
    title: "Referential Transparency: Swapping an Expression for Its Value",
    slug: "referential-transparency",
    emphasis: .text,
    draft: true,
    number: 4,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity, .laws],
    blocks: [
        .heading(level: .section, text: "The definition"),
        .paragraph("""
        An expression is referentially transparent if it can be replaced by the value it \
        produces, everywhere it appears, without changing what the program does. That's the \
        entire definition — no exceptions, no "usually." If substituting the value changes \
        behavior anywhere, the expression already failed to be referentially transparent.
        """),
        .code(language: .swift, source: """
        import Foundation

        let first = Date().timeIntervalSince1970
        let second = Date().timeIntervalSince1970

        print(first)            // 1784823644.559175
        print(second)           // 1784823644.559176
        print(first == second)  // false
        """),
        .paragraph("""
        Same expression, `Date().timeIntervalSince1970`, written twice, one line apart. Two \
        different numbers come back. That means neither call can be replaced by the number it \
        happened to produce and still leave the program behaving the same — the two calls \
        aren't interchangeable, even though they're the exact same code.
        """),
        .heading(level: .section, text: "A bug hiding in that assumption"),
        .paragraph("""
        This isn't just a definitional nitpick — treating two calls as interchangeable when \
        they aren't is a real bug waiting to happen. Here's a function that measures elapsed \
        time:
        """),
        .code(language: .swift, source: """
        func measure() -> Double {
            let start = Date().timeIntervalSince1970
            Thread.sleep(forTimeInterval: 0.01)
            let end = Date().timeIntervalSince1970
            return end - start
        }

        print(measure())   // 0.010114908218383789
        """),
        .paragraph("""
        Now "simplify" it by treating `end` as if it were just `start`'s value, on the \
        reasoning that they're both "the current time":
        """),
        .code(language: .swift, source: """
        func measureAssumingSameInstant() -> Double {
            let start = Date().timeIntervalSince1970
            let end = start   // treating the second Date() read as the first one's value
            return end - start
        }

        print(measureAssumingSameInstant())   // 0.0
        """),
        .paragraph("""
        Elapsed time is now always zero, no matter how long the work in between actually took. \
        That's what "not referentially transparent" costs in practice: substitute the wrong \
        thing for a `Date()` call and the bug isn't a crash — it's a number that's silently, \
        permanently wrong.
        """),
        .heading(level: .section, text: "A call that really is its value"),
        .paragraph("""
        Compare all that with an ordinary arithmetic function:
        """),
        .code(language: .swift, source: """
        func square(_ x: Int) -> Int { x * x }

        let first = square(7)
        let second = square(7)

        print(first == second)   // true
        """),
        .paragraph("""
        `square(7)` returns `49`, every time, forever. Every occurrence of `square(7)` in the \
        program could be deleted and replaced with the literal `49`, and nothing would change \
        — no test would fail, no behavior would shift anywhere else. `square` is referentially \
        transparent: the call and its result really are interchangeable, not just usually the \
        same.
        """),
        .heading(level: .section, text: "Two ways to break it, one reason it matters"),
        .paragraph("""
        The previous two articles already showed this without naming it. `previewTotal` broke \
        the substitution by mutating hidden state — after it ran, `total(of: cart)` stopped \
        being replaceable by the `100.0` it had produced all along, because the object it \
        silently depended on had been edited by a function that promised to only look. \
        `parsePrice` broke it by reading hidden state — the same call on the same string stands \
        for `19.99` on one phone and `nil` on another, because a region setting nobody wrote \
        down was an input all along. A side effect hides what the call changes; a co-effect \
        hides what the call depends on. Both are different doors into the same room: an \
        expression that isn't a reliable stand-in for its value.
        """),
        .paragraph("""
        That's why the formal definition earns its keep. A referentially transparent call is \
        truly substitutable — reasoning about it means reasoning about one value, not about \
        when or how many times it runs. It's testable without a clock, a mock server, or a \
        seeded random number generator standing in the way, because the value is the whole \
        story. And it's what makes composition safe: feeding one function's output into another \
        only behaves predictably if neither side is quietly depending on, or quietly changing, \
        anything beyond its arguments. Everything from here on — currying, composition, and \
        eventually `map` — is built on that guarantee.
        """),
    ]
)
