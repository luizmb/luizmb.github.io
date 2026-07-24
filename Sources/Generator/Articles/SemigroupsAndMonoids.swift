import CoreFP
import GeneratorCore

let semigroupsAndMonoidsArticle = Article(
    title: "Semigroups and Monoids: Naming the Pattern",
    slug: "semigroups-and-monoids",
    emphasis: .text,
    draft: true,
    number: 20,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .semigroup, .monoid, .algebra, .laws],
    blocks: [
        .heading(level: .section, text: "You're already carrying the pieces"),
        .paragraph("""
        Two facts from the last two articles: composition combines two functions into one \
        function, and grouping never matters — `(f then g) then h` equals `f then (g then h)`. \
        And `identity` combines with any function without changing it, the same way `0` behaves \
        under `+` and `1` behaves under `*`. An operation that merges two things into one of the \
        same kind, associatively; an element that merging with is a no-op. That pair of \
        properties shows up so often it has a name — two names, actually, one per property.
        """),
        .heading(level: .section, text: "Semigroup: a type plus an associative combine"),
        .paragraph("""
        A semigroup is a type together with an operation that takes two values and returns one \
        of the same type, where grouping doesn't matter. That's the whole definition. Swift is \
        full of them:
        """),
        .code(language: .swift, source: """
        ("Hello" + " ") + "world" == "Hello" + (" " + "world")   // true
        ([1] + [2]) + [3] == [1] + ([2] + [3])                   // true
        (1 + 2) + 3 == 1 + (2 + 3)                               // true
        (2 * 3) * 4 == 2 * (3 * 4)                               // true
        min(min(3, 1), 2) == min(3, min(1, 2))                   // true
        max(max(3, 1), 2) == max(3, max(1, 2))                   // true
        """),
        .paragraph("""
        Six different combines — string concatenation, array concatenation, addition, \
        multiplication, `min`, `max` — and one shared shape. Note that a single type can be a \
        semigroup in several ways: `Int` shows up four separate times, once per operation. The \
        semigroup is the pair, type and operation, not the type alone.
        """),
        .paragraph("""
        Associativity is a real requirement, not a formality — plenty of obvious operations \
        flunk it. Subtraction takes two `Int`s and returns an `Int`, so it has the right \
        signature, but:
        """),
        .code(language: .swift, source: """
        (10 - 5) - 2   // 3
        10 - (5 - 2)   // 7
        """),
        .paragraph("""
        Different groupings, different answers. Subtraction is not a semigroup, and neither is \
        division or exponentiation. Having an operation of the right shape isn't enough; the \
        law is what earns the name.
        """),
        .heading(level: .section, text: "Monoid: a semigroup with a neutral element"),
        .paragraph("""
        A monoid is a semigroup that also has an identity element — a value that combines with \
        anything and leaves it unchanged, from either side. Every instance above has one:
        """),
        .code(language: .swift, source: """
        "swift" + "" == "swift"     // true
        [1, 2] + [] == [1, 2]       // true
        7 + 0 == 7                  // true
        7 * 1 == 7                  // true
        min(7, Int.max) == 7        // true
        max(7, Int.min) == 7        // true
        """),
        .paragraph("""
        The first four are old friends: the empty string, the empty array, `0` for `+`, `1` for \
        `*`. The last two are the sneaky ones. The identity for `min` is the largest value the \
        type can hold — `min` against `Int.max` can never win, so the other argument always \
        passes through. Symmetrically, `Int.min` is the identity for `max`. Two laws, then, \
        written with `⋄` standing for whichever combine is in play and `e` for its identity:
        """),
        .equation(mrow(mconcat([
            mi("(a ⋄ b) ⋄ c"),
            mo("="),
            mi("a ⋄ (b ⋄ c)"),
        ]))),
        .equation(mrow(mconcat([
            mi("e ⋄ a"),
            mo("="),
            mi("a"),
            mo("="),
            mi("a ⋄ e"),
        ]))),
        .heading(level: .section, text: "You already built one"),
        .paragraph("""
        Here's the reveal: the previous two articles constructed a monoid without ever saying \
        the word. Functions `(A) -> A` are the type. `compose` is the combine — it takes two of \
        them and returns one of them. Associativity was proven one article ago; the identity \
        laws — `identity` composed on either side changes nothing — were proven the article \
        before that. All three checks, in one place:
        """),
        .code(language: .swift, source: """
        func identity<A>(_ a: A) -> A { a }

        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }

        func increment(_ x: Int) -> Int { x + 1 }
        func double(_ x: Int) -> Int { x * 2 }
        func square(_ x: Int) -> Int { x * x }

        let leftGrouped = compose(compose(increment, double), square)
        let rightGrouped = compose(increment, compose(double, square))
        let padded = compose(identity, compose(leftGrouped, identity))

        leftGrouped(3)    // 64
        rightGrouped(3)   // 64
        padded(3)         // 64
        """),
        .paragraph("""
        Functions under composition sit in the same table as strings under concatenation and \
        integers under addition. That's the point of naming the pattern: `compose` isn't a \
        special trick for functions, it's one more instance of a structure you've been using \
        since arithmetic.
        """),
        .heading(level: .section, text: "Why it matters now: reduce"),
        .paragraph("""
        A monoid is exactly what `reduce` wants. The identity element is the only correct \
        starting value — anything else silently shifts every result:
        """),
        .code(language: .swift, source: """
        let xs = [3, 1, 4, 1, 5]

        xs.reduce(0, +)                  // 14
        xs.reduce(1, *)                  // 60
        ["a", "b", "c"].reduce("", +)    // "abc"
        """),
        .paragraph("""
        And the identity is what makes the empty collection a non-event instead of an edge \
        case. No crash, no optional, no special branch — folding nothing over a monoid just \
        returns the identity:
        """),
        .code(language: .swift, source: """
        [Int]().reduce(0, +)   // 0
        """),
        .paragraph("""
        Associativity contributes its own practical gift: regrouping freedom. Split the input \
        into chunks, reduce each chunk, then reduce the partial results — the answer is \
        identical to one flat pass:
        """),
        .code(language: .swift, source: """
        let numbers = Array(1...10)
        let flat = numbers.reduce(0, +)

        let chunks = [Array(1...4), Array(5...7), Array(8...10)]
        let partials = chunks.map { $0.reduce(0, +) }   // [10, 18, 27]
        let regrouped = partials.reduce(0, +)

        flat == regrouped   // true — both are 55
        """),
        .paragraph("""
        That equality is what makes parallel and incremental aggregation correct rather than \
        approximately-right: chunks can be reduced on different cores, or as data arrives, and \
        the combined result is guaranteed — not hoped — to match the sequential answer. The \
        guarantee holds only because the operation is associative and the seed is a true \
        identity. Try the same trick with subtraction and the chunked answer drifts.
        """),
        .heading(level: .section, text: "Why it matters later"),
        .paragraph("""
        This tiny structure keeps resurfacing in what's ahead for this series. Accumulating \
        every validation error instead of stopping at the first one — that's combining errors \
        with a monoid. Merging logs and summaries as data flows through a pipeline — combining \
        with a monoid. Folding an entire container down to a single value generically, and \
        eventually traversals — machinery that walks a structure and combines results as it \
        goes — none of it works unless the combining obeys exactly these two laws. Those topics \
        get their own articles; for now it's enough to know the monoid is the part they all \
        share.
        """),
        .paragraph("""
        Two laws, learned once, cashed in repeatedly.
        """),
    ]
)
