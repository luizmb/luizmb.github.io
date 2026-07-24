import CoreFP
import GeneratorCore

let whatIsACategoryArticle = Article(
    title: "What a Category Is",
    slug: "what-is-a-category",
    emphasis: .text,
    draft: true,
    number: 28,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.advanced, .categoryTheory, .math],
    blocks: [
        .heading(level: .section, text: "The definition"),
        .paragraph("""
        This article opens a more formal stretch of the series. The last twenty-five articles \
        built machinery and checked its laws with running code; the next five name the mathematics \
        that machinery lives in. First definition: a category. It consists of two kinds of data \
        and two laws.
        """),
        .paragraph("""
        The data. First, a collection of objects. Second, for every pair of objects `A` and `B`, a \
        collection of morphisms — arrows — from `A` to `B`. An arrow `f` from `A` to `B` is \
        written `f: A -> B`; `A` is its source, `B` its target. That is everything an arrow is \
        required to have: a source and a target.
        """),
        .paragraph("""
        The first law: composition. Whenever the target of one arrow matches the source of another \
        — `f: A -> B` and `g: B -> C` — the category must supply a composite arrow \
        `g ∘ f: A -> C`. And composition must be associative — for any three arrows that line up \
        end to end:
        """),
        .equation(mrow(mconcat([
            mo("("), mi("h"), mo("∘"), mi("g"), mo(")"), mo("∘"), mi("f"),
            mo("="),
            mi("h"), mo("∘"), mo("("), mi("g"), mo("∘"), mi("f"), mo(")"),
        ]))),
        .paragraph("""
        The second law: identities. Every object `A` must carry an identity arrow `id: A -> A` \
        that is a left and right unit for composition — composing with it, on either side, changes \
        nothing:
        """),
        .equation(mrow(mconcat([
            mi("id"), mo("∘"), mi("f"),
            mo("="),
            mi("f"),
            mo("="),
            mi("f"), mo("∘"), mi("id"),
        ]))),
        .paragraph("""
        One notational wrinkle: `g ∘ f` reads right to left — apply `f` first, then `g` — the \
        reverse of the `compose(f, g)` convention this series has used throughout. Same operation, \
        opposite reading direction; nothing deeper than that.
        """),
        .paragraph("""
        That is the whole definition. Notice what it does not say. No sets, no numbers, no \
        elements — the word "function" has not appeared. Objects and arrows are undefined terms; \
        anything that supplies this data and satisfies these two laws is a category.
        """),
        .heading(level: .section, text: "You have already verified one"),
        .paragraph("""
        Now instantiate it. Take Swift's types as the objects, and pure functions between them as \
        the arrows. The toolkit is two functions this series has been carrying since its earliest \
        articles:
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }

        func identity<A>(_ a: A) -> A { a }
        """),
        .paragraph("""
        Check the four requirements off. Objects: types — `Int`, `String`, `[User]`, all of them. \
        Arrows: pure functions, each with a source (its parameter type) and a target (its return \
        type). Composition: `compose`, which only type-checks when the return type of `f` is the \
        parameter type of `g` — the compiler itself enforces the source-target matching the \
        definition demands. Identity: `identity`, one arrow per type, all from a single generic \
        definition.
        """),
        .paragraph("""
        Data supplied. That leaves the two laws — and both were verified with running code, \
        earlier in this series, in articles that never used the word "category". \
        [[composition-is-associative|Composition Is Associative]] checked the first law across \
        three- and four-function chains. [[identity-function|The Identity Function]] checked \
        the second, composing `identity` on both sides of a real function. So this article \
        stands alone as proof, here is one instance of each, compact. Associativity:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }
        func describe(_ x: Int) -> String { "\\(x)" }
        func exclaim(_ s: String) -> String { s + "!" }

        let leftGrouped = compose(compose(double, describe), exclaim)
        let rightGrouped = compose(double, compose(describe, exclaim))

        leftGrouped(21)   // "42!"
        rightGrouped(21)  // "42!"

        leftGrouped(21) == rightGrouped(21)   // true
        """),
        .paragraph("""
        And the unit laws:
        """),
        .code(language: .swift, source: """
        let leftUnit = compose(identity, double)    // identity first, then double
        let rightUnit = compose(double, identity)   // double first, then identity

        double(21)     // 42
        leftUnit(21)   // 42
        rightUnit(21)  // 42
        """),
        .paragraph("""
        Both laws hold. Swift's types and pure functions form a category — and the earliest \
        discipline in this series turns out to be the load-bearing word in that sentence. The two \
        laws compare arrows by their outputs, and that comparison only means something when \
        producing an output is all a function does. An impure function — one that logs, mutates \
        shared state, reads a clock — can return equal values while remaining observably \
        different, and the substitution the laws license (replace `leftGrouped` with \
        `rightGrouped` anywhere it appears) stops being safe. Purity is not a style preference \
        here; it is the condition under which the equations are true.
        """),
        .heading(level: .section, text: "Objects are opaque"),
        .paragraph("""
        Look back at the definition once more. Objects have no elements, no fields, no internal \
        structure — nothing in the definition ever lets you open one up. Every statement category \
        theory can make about an object is a statement about the arrows into it and out of it. \
        Two objects with the same arrows are, from inside the theory, the same object; there is \
        no further fact to distinguish them.
        """),
        .paragraph("""
        That sounds like a limitation. It is actually a familiar engineering position, stated as \
        mathematics: a type's meaning is the functions that exist to and from it. A caller of a \
        well-designed module lives this daily — they never see a type's insides, only the \
        operations it ships with, and those operations are the type as far as any caller can \
        tell. Category theory takes that stance as an axiom and asks how far it goes. The answer \
        is: surprisingly far. The next article re-reads `Void` — the type every type has exactly \
        one arrow into — and `Never` — the type with no values at all, out of which an arrow to \
        every type nonetheless exists — purely through their arrows.
        """),
        .heading(level: .section, text: "Why the abstraction earns its keep"),
        .paragraph("""
        A definition this spare has instances that look nothing like types and functions. Take \
        the natural numbers as objects and let an arrow from `m` to `n` be an m-by-n matrix, with \
        matrix multiplication as composition and the identity matrix as the identity — a \
        category. Take the elements of any ordering as objects and let an arrow from `a` to `b` \
        exist exactly when `a ≤ b`, with transitivity as composition and reflexivity as identity \
        — also a category, one where no arrow computes anything at all.
        """),
        .paragraph("""
        That range is the payoff. Anything proved from the four requirements alone — using only \
        objects, arrows, associativity, and units — is instantly true for matrices, for \
        orderings, for Swift's types and pure functions, and for every instance nobody has \
        written down yet. Prove once, hold everywhere. The next four articles work entirely at \
        that level: special objects characterised only by their arrows, structure-preserving maps \
        between whole categories, maps between those maps — and everything they establish lands \
        back in Swift for free, up to the one wall Swift's type system cannot cross.
        """),
    ]
)
