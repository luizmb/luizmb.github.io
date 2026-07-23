import CoreFP
import GeneratorCore

let neverAndVoidArticle = Article(
    title: "Never and Void: The Algebra's Zero and One",
    slug: "never-and-void",
    emphasis: .text,
    draft: true,
    blocks: [
        .heading(level: .section, text: "Void multiplies like one"),
        .paragraph("""
        Counting Types established two boundary cases: `Void` has exactly one possible \
        value, `()`, and `Never` has none. Product Types gave multiplication a meaning — \
        `(A, B)` has as many values as `A` times `B`. Put those two facts together and \
        `Void` starts to look suspiciously like the number 1: multiplying by it should \
        change nothing.
        """),
        .code(language: .swift, source: """
        // (Bool, Void) has 2 * 1 = 2 possible values — the same 2 as Bool alone.
        let values: [(Bool, Void)] = [
            (false, ()),
            (true, ()),
        ]
        """),
        .paragraph("""
        Every one of `Bool`'s 2 values pairs with the single value `Void` has, `()`, and \
        nothing else — so pairing with `Void` multiplies the count by 1, changing nothing. \
        If that pairing really carries zero extra information, it should be possible to \
        convert back and forth between `Bool` and `(Bool, Void)` without losing anything:
        """),
        .code(language: .swift, source: """
        func pack(_ value: Bool) -> (Bool, Void) { (value, ()) }
        func unpack(_ pair: (Bool, Void)) -> Bool { pair.0 }

        [true, false].allSatisfy { unpack(pack($0)) == $0 }   // true
        """),
        .paragraph("""
        `pack` and `unpack` are exact inverses of each other for every possible `Bool` \
        value, which confirms `(Bool, Void)` carries no more information than `Bool` does \
        on its own. That's the multiplicative identity, stated as an equation instead of \
        an example:
        """),
        .equation(mrow(mconcat([mi("A"), mo("×"), mn("1"), mo("="), mi("A")]))),
        .heading(level: .section, text: "Never adds like zero"),
        .paragraph("""
        `Never` sits at the other end. It has no values at all, so any type built around \
        holding a `Never` inherits that same impossibility. Take a small two-case enum \
        where one case wraps a real payload and the other wraps a `Never`:
        """),
        .code(language: .swift, source: """
        enum Sourced<A> {
            case fetched(A)
            case impossible(Never)
        }
        """),
        .paragraph("""
        There is no value of type `Never` to build an `.impossible` case with — so despite \
        that case existing in the enum's definition, no actual value of `Sourced<A>` can \
        ever be `.impossible`. Every value that exists has to be `.fetched`. The compiler \
        can prove this well enough that a `switch` doesn't even need to mention the other \
        case:
        """),
        .code(language: .swift, source: """
        func unwrap<A>(_ value: Sourced<A>) -> A {
            switch value {
            case .fetched(let a): a
            }
        }

        unwrap(Sourced.fetched("payload"))   // "payload"
        """),
        .paragraph("""
        No `default:`, no case left unhandled — the switch is exhaustive as written \
        because `.impossible` is uninhabited, not because anyone promised to skip it. \
        `Sourced<A>` behaves exactly like `A` alone: adding a `Never`-shaped case doesn't \
        add any real alternative, the same way adding 0 to a sum changes nothing:
        """),
        .equation(mrow(mconcat([mi("A"), mo("+"), mn("0"), mo("="), mi("A")]))),
        .heading(level: .section, text: "The same zero and one as arithmetic"),
        .paragraph("""
        That's the whole pattern. `Void` is the multiplicative identity: pairing any type \
        with it, `(A, Void)`, leaves the count unchanged — `A * 1 = A`. `Never` is the \
        additive identity: adding a `Never`-carrying case to any enum, the way `Sourced` \
        did above, leaves the count unchanged too — `A + 0 = A`.
        """),
        .paragraph("""
        `Never` also has a second life, as a multiplicative zero. A product with an actual \
        `Never` field, `(A, Never)`, can't be constructed at all no matter what `A` is — \
        there's still no value to put in the `Never` slot, so the whole tuple is as \
        uninhabited as `Never` itself. That's `A * 0 = 0`, the same reason anything times \
        zero is zero, now showing up as a fact about which types can be constructed in the \
        first place.
        """),
        .equation(mrow(mconcat([mi("A"), mo("×"), mn("0"), mo("="), mn("0")]))),
    ]
)
