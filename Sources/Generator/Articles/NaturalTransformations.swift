import CoreFP
import GeneratorCore

private func msub(_ base: HTML, _ subscriptChild: HTML) -> HTML {
    element("msub", mconcat([base, subscriptChild]))
}

let naturalTransformationsArticle = Article(
    title: "Natural Transformations",
    slug: "natural-transformations",
    emphasis: .text,
    draft: true,
    number: 31,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.advanced, .categoryTheory, .functor, .math],
    blocks: [
        .heading(level: .section, text: "Conversions you already write"),
        .paragraph("""
        Swift code converts between containers constantly. `array.first` turns an `Array` into an \
        `Optional`. `try? result.get()` turns a `Result` into an `Optional`. Wrapping an optional \
        value into a zero-or-one-element array goes the other way. None of these feel like theory; \
        they feel like plumbing. This article shows that the plumbing has a precise shape, a name, \
        and one law — and that Swift code obeys the law essentially by accident.
        """),
        .paragraph("""
        Two of these conversions will carry the whole article. First, `Optional` to `Array`: `nil` \
        becomes the empty array, a present value becomes a single-element array.
        """),
        .code(language: .swift, source: """
        func toArray<A>(_ value: A?) -> [A] {
            switch value {
            case .none: []
            case .some(let a): [a]
            }
        }

        toArray(nil as Int?)     // []
        toArray(7)               // [7]
        """),
        .paragraph("""
        Second, `Array` to `Optional` — Swift's `.first` property, wrapped as a free function so \
        its type is visible.
        """),
        .code(language: .swift, source: """
        func first<A>(_ xs: [A]) -> A? {
            xs.first
        }

        first([1, 2, 3])         // Optional(1)
        first([] as [Int])       // nil
        """),
        .heading(level: .section, text: "One function per type"),
        .paragraph("""
        Neither of these is really one function. `toArray` is generic: there is a `toArray` at \
        `Int` of type `(Int?) -> [Int]`, one at `String` of type `(String?) -> [String]`, one for \
        every type `A` — a whole family of functions, indexed by type, all cut from the same \
        pattern. Likewise `first` is a family: at each `A`, a function `([A]) -> A?`.
        """),
        .paragraph("""
        Look at where each member of the family goes. `Optional` and `Array` are both functors — \
        each sends a type `A` to a container type built from it, and sends a function to its \
        `map`. The member at `A` of the `toArray` family goes from `Optional`'s container of `A` \
        to `Array`'s container of `A`; the member at `A` of the `first` family goes the opposite \
        direction. Each family connects one functor to another, one type at a time.
        """),
        .heading(level: .section, text: "The definition"),
        .paragraph("""
        A natural transformation `α` between functors `F` and `G` is exactly such a family: for \
        every object `A`, one morphism from `F`'s image of `A` to `G`'s image of `A`,
        """),
        .equation(mrow(mconcat([
            msub(mi("α"), mi("A")),
            mo(":"),
            mi("F"), mo("("), mi("A"), mo(")"),
            mo("→"),
            mi("G"), mo("("), mi("A"), mo(")"),
        ]))),
        .paragraph("""
        subject to one condition, called naturality: for every morphism `f: A -> B`, transforming \
        and then mapping must equal mapping and then transforming.
        """),
        .equation(mrow(mconcat([
            mi("G"), mo("("), mi("f"), mo(")"),
            mo("∘"),
            msub(mi("α"), mi("A")),
            mo("="),
            msub(mi("α"), mi("B")),
            mo("∘"),
            mi("F"), mo("("), mi("f"), mo(")"),
        ]))),
        .paragraph("""
        Read it as two paths around a rectangle. The corners are `F(A)`, `F(B)`, `G(A)`, `G(B)`. \
        Starting from `F(A)`, the left-hand path converts first — apply the component at `A` to \
        land in `G(A)` — and then maps `f` inside `G`. The right-hand path maps `f` inside `F` \
        first, landing in `F(B)`, and then converts with the component at `B`. Naturality says the \
        two paths agree at `G(B)` — same answer, always, for every `f` and every starting value. \
        Note the subscripts: the two paths go through different members of the family, `α` at `A` \
        on one side and `α` at `B` on the other. The condition ties the whole family together; it \
        is not a fact about any single member.
        """),
        .heading(level: .section, text: "Checking the square"),
        .paragraph("""
        The condition is checkable in running code, so check it. Take a morphism that changes the \
        type on purpose — `describe: (Int) -> String` — so that the two paths visibly use \
        different members of the family: one path applies `first` to an array of `String`, the \
        other applies `first` to an array of `Int`.
        """),
        .code(language: .swift, source: """
        let describe: (Int) -> String = { "n\\($0)" }
        let xs = [1, 2, 3]

        first(xs.map(describe))       // Optional("n1") — map inside Array, then convert
        first(xs).map(describe)       // Optional("n1") — convert, then map inside Optional
        """),
        .paragraph("""
        Same answer. That is one corner of one square, though — the claim is every `f` and every \
        starting value, so at minimum the degenerate container needs its own check. For `first`, \
        the interesting edge is the empty array, where both paths must agree on `nil`.
        """),
        .code(language: .swift, source: """
        first(xs.map(describe)) == first(xs).map(describe)         // true

        let empty: [Int] = []
        first(empty.map(describe)) == first(empty).map(describe)   // true
        """),
        .paragraph("""
        And the same two checks for `toArray`, whose edge case is `nil`, where both paths must \
        agree on the empty array.
        """),
        .code(language: .swift, source: """
        let present: Int? = 5
        toArray(present.map(describe)) == toArray(present).map(describe)   // true

        let absent: Int? = nil
        toArray(absent.map(describe)) == toArray(absent).map(describe)     // true
        """),
        .paragraph("""
        Four checks, four `true` — populated and empty, both directions of conversion. Both \
        families are natural transformations: `toArray` from the `Optional` functor to the \
        `Array` functor, `first` from `Array` back to `Optional`.
        """),
        .heading(level: .section, text: "Why naturality came for free"),
        .paragraph("""
        Neither function was written with a square in mind, yet both passed. That is not luck. A \
        generic function over `<A>` never learns what `A` is. It cannot compare the elements, \
        parse them, or branch on their contents — with the purity discipline this series assumes, \
        the values of type `A` are opaque tokens. All such a function can do is rearrange the \
        container's structure: keep positions, drop positions, duplicate positions. `map(f)`, for \
        its part, touches only the values and never the structure. The two operations move on \
        separate axes — one reshuffles slots, the other rewrites contents — so performing them in \
        either order lands in the same place. `first` keeps slot zero and drops the rest whether \
        the slots hold `Int`s or `String`s; `map` fills the slots with new values whether or not \
        slot zero is about to be the only survivor.
        """),
        .paragraph("""
        Stated carefully: this is an intuition, backed here by checks, not a proof. Making it a \
        theorem — every function of this generic shape is automatically natural — is real \
        mathematics, and it belongs to the theory of parametricity. But the practical reading is \
        already solid: genericity plus purity make naturality the default, not an achievement. \
        Every honest container conversion a Swift developer writes is already a natural \
        transformation, whether or not anyone calls it one.
        """),
        .heading(level: .section, text: "Breaking it on purpose"),
        .paragraph("""
        A condition that nothing fails is not much of a condition, so it is worth seeing what a \
        non-natural family would look like. It would have to treat some type differently from the \
        others — say, a variant of `first` that refuses to answer for arrays of `Int` but behaves \
        normally for everything else. Swift's generics make this awkward to write, and the \
        awkwardness is the point: inside a generic function there is no honest way to ask what \
        `A` is. The only route is a runtime type test.
        """),
        .code(language: .swift, source: """
        func firstUnlessInt<A>(_ xs: [A]) -> A? {
            A.self == Int.self ? nil : xs.first
        }

        firstUnlessInt(xs.map(describe))     // Optional("n1") — [String], answered
        firstUnlessInt(xs).map(describe)     // nil            — [Int], refused

        firstUnlessInt(xs.map(describe)) == firstUnlessInt(xs).map(describe)   // false
        """),
        .paragraph("""
        The square breaks exactly because the family is inconsistent across types: the path that \
        maps first reaches the well-behaved member at `String`, while the path that converts \
        first hits the sabotaged member at `Int`. The naturality condition is precisely the \
        promise that no such inconsistency exists. Swift does permit the escape hatch — metatype \
        comparisons and casts are runtime type inspection, which is why parametricity in Swift is \
        a discipline rather than a guarantee — but the language's defaults steer hard toward \
        naturality: the natural version is the easy one to write, and the unnatural one has to \
        smuggle its type test in.
        """),
        .heading(level: .section, text: "One level up"),
        .paragraph("""
        The arc so far: functors are structure-preserving mappings between categories; natural \
        transformations are structure-preserving mappings between functors — one level up, same \
        game. Objects had morphisms between them, functors turned out to have morphisms between \
        them too, and the ladder does not stop there — which is where the next article picks up, \
        against the limits of what Swift can actually express.
        """),
    ]
)
