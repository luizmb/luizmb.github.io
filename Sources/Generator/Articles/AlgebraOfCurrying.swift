import CoreFP
import GeneratorCore

let algebraOfCurryingArticle = Article(
    title: "The Algebra of Currying",
    slug: "algebra-of-currying",
    emphasis: .text,
    draft: true,
    number: 14,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .currying, .algebra, .math],
    blocks: [
        .heading(level: .section, text: "How many functions are there?"),
        .paragraph("""
        Every type has a size: the number of distinct values it can hold. `Bool` has 2. A custom \
        enum with three cases has 3. Function types have a size too — and once you can count them, \
        proving that `(A, B) -> C` and `A -> (B -> C)` are literally the same type, not just \
        similar, becomes arithmetic instead of hand-waving.
        """),
        .heading(level: .subsection, text: "Counting a function type"),
        .paragraph("""
        A function of type `A -> B` maps every value of `A` to some value of `B`. Each of the \
        `A` inputs can independently land on any of the `B` outputs, so the number of distinct \
        implementations is `B` multiplied by itself `A` times: `B ^ A`.
        """),
        .code(language: .swift, source: """
        // (Bool) -> Bool: |Bool| = 2, so there are 2^2 = 4 possible implementations.
        let identity: (Bool) -> Bool = { $0 }
        let negate: (Bool) -> Bool = { !$0 }
        let alwaysTrue: (Bool) -> Bool = { _ in true }
        let alwaysFalse: (Bool) -> Bool = { _ in false }
        // No fifth implementation exists — that's what 2^2 = 4 is telling you.
        """),
        .heading(level: .subsection, text: "Counting a tuple type"),
        .paragraph("""
        A tuple `(A, B)` pairs every value of `A` with every value of `B`, so its size is the \
        product: `A * B`.
        """),
        .code(language: .swift, source: """
        // (Bool, Bool) has 2 * 2 = 4 possible values:
        (false, false)
        (false, true)
        (true, false)
        (true, true)
        """),
        .heading(level: .section, text: "The uncurried count"),
        .paragraph("""
        Put those two rules together. `(A, B) -> C` is a function whose domain is the tuple \
        `(A, B)`, so its size is `C` raised to the size of that domain:
        """),
        .equation(msup(mi("C"), mrow(mconcat([mi("A"), mo("×"), mi("B")])))),
        .code(language: .swift, source: """
        // (Bool, Bool) -> Bool: domain size is 2 * 2 = 4, so there are 2^4 = 16 implementations —
        // every two-input boolean operator that exists (AND, OR, XOR, NAND, NOR, XNOR, both
        // constants, both projections, and their negations).
        let and: (Bool, Bool) -> Bool = { $0 && $1 }
        let or: (Bool, Bool) -> Bool = { $0 || $1 }
        let xor: (Bool, Bool) -> Bool = { $0 != $1 }
        // ...13 more, and no others — that's what 2^4 = 16 is telling you.
        """),
        .heading(level: .section, text: "The curried count"),
        .paragraph("""
        Now count `A -> (B -> C)` the same way, from the inside out. `(B -> C)` is itself a \
        function type, so it has size `C ^ B`. `A -> (B -> C)` is then a function from `A` into \
        something of size `C ^ B`, so its size is:
        """),
        .equation(msup(
            mrow(mconcat([mo("("), msup(mi("C"), mi("B")), mo(")")])),
            mi("A")
        )),
        .code(language: .swift, source: """
        // (Bool) -> Bool has size 2^2 = 4 (see the very first example above), so
        // (Bool) -> (Bool) -> Bool has size 4^2 = 16 — the same 16.
        let curriedAnd: (Bool) -> (Bool) -> Bool = { a in { b in a && b } }
        """),
        .heading(level: .section, text: "Why they're always equal"),
        .paragraph("""
        The two counts aren't just equal for `Bool` — they're equal for any `A`, `B`, `C`, by the \
        same exponent rule you learned before functions were involved: raising a power to a power \
        multiplies the exponents.
        """),
        .equation(mrow(mconcat([
            msup(mrow(mconcat([mo("("), msup(mi("x"), mi("y")), mo(")")])), mi("z")),
            mo("="),
            msup(mi("x"), mrow(mconcat([mi("y"), mo("×"), mi("z")]))),
        ]))),
        .paragraph("""
        Applied to the curried count, with multiplication not caring about argument order either:
        """),
        .equation(mrow(mconcat([
            msup(mrow(mconcat([mo("("), msup(mi("C"), mi("B")), mo(")")])), mi("A")),
            mo("="),
            msup(mi("C"), mrow(mconcat([mi("B"), mo("×"), mi("A")]))),
            mo("="),
            msup(mi("C"), mrow(mconcat([mi("A"), mo("×"), mi("B")]))),
        ]))),
        .paragraph("""
        Same count, every time — which means currying isn't losing or adding any information. \
        It's a relabeling: the exact same set of possible functions, just packaged as nested \
        single-argument closures instead of one multi-argument one.
        """),
        .heading(level: .section, text: "Flipping is free"),
        .paragraph("""
        The same arithmetic settles one more question from the currying article: why does `flip` \
        never cost or lose anything? Because `(A, B) -> C` and `(B, A) -> C` have identical \
        sizes — multiplication doesn't care about order:
        """),
        .equation(mrow(mconcat([
            msup(mi("C"), mrow(mconcat([mi("A"), mo("×"), mi("B")]))),
            mo("="),
            msup(mi("C"), mrow(mconcat([mi("B"), mo("×"), mi("A")]))),
        ]))),
        .paragraph("""
        Same count means the two types carry exactly the same information, so swapping argument \
        order is another relabeling — a perfect back-and-forth pairing between the two function \
        types, with `flip` as the function that walks it in either direction. Nothing is gained, \
        nothing is lost, nothing needs recomputing. That's why flipping and currying compose so \
        freely: both are moves that rearrange the same set of functions without ever changing \
        its size.
        """),
        .paragraph("""
        That's the algebra behind the claim that currying doesn't change what's computable, only \
        how it's shaped — and that flipping doesn't either.
        """),
    ]
)
