import CoreFP
import GeneratorCore

let neverAndVoidArticle = Article(
    title: "Never and Void: The Algebra's Zero and One",
    slug: "never-and-void",
    emphasis: .text,
    draft: true,
    number: 12,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .algebraicDataTypes, .algebra, .math],
    blocks: [
        .heading(level: .section, text: "Void multiplies like one"),
        .paragraph("""
        [[counting-types|Counting Types]] established two boundary cases: `Void` has exactly \
        one possible value, `()`, and `Never` has none. [[product-types|Product Types]] gave \
        multiplication a meaning — `(A, B)` has as many values as `A` times `B`. Put those two \
        facts together and `Void` starts to look suspiciously like the number 1: multiplying \
        by it should change nothing.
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
        .heading(level: .section, text: "A zero in a product kills the whole product"),
        .paragraph("""
        `Never` also has a second life, as a multiplicative zero — and here the algebra turns \
        sharp. Put a `Never` inside an enum and it kills one case. Put the same `Never` inside a \
        struct and it kills the entire struct. Watch:
        """),
        .code(language: .swift, source: """
        struct SignedPayload {
            let payload: String
            let signature: Never
        }
        """),
        .paragraph("""
        The declaration compiles — Swift has no objection to describing this type. But no value \
        of it can ever exist: constructing a struct means supplying every field, and there is no \
        `Never` to supply. The `payload` field's millions of possible strings don't help; every \
        single one of them would need a `signature` to pair with, and zero signatures exist. \
        That's multiplication by zero doing exactly what it does in arithmetic:
        """),
        .equation(mrow(mconcat([mi("A"), mo("×"), mn("0"), mo("="), mn("0")]))),
        .paragraph("""
        Contrast the enum. Drop that same uninhabited struct into one case of a sum and only \
        that alternative dies — the type as a whole is fine:
        """),
        .code(language: .swift, source: """
        enum Message {
            case plain(String)
            case signed(SignedPayload)
        }

        func unreachable<A>(_ impossible: SignedPayload) -> A {
            switch impossible.signature {}
        }

        func text(of message: Message) -> String {
            switch message {
            case .plain(let string): string
            case .signed(let payload): unreachable(payload)
            }
        }

        text(of: .plain("hello"))   // "hello"
        """),
        .paragraph("""
        `Message` lives on with exactly as many values as `String` — the `.signed` alternative \
        contributes `String × 0 = 0` to the sum, and adding zero changes nothing. The asymmetry \
        is the whole lesson: a product needs every field present, so one impossible field poisons \
        everything; a sum only ever holds one case at a time, so an impossible alternative simply \
        never comes up. One rotten factor kills a product. A dead alternative just drops out of \
        the sum.
        """),
        .paragraph("""
        One honest wrinkle: the compiler's exhaustiveness checker isn't as good at this algebra \
        as you now are. Give a case a `Never` payload directly — like `Sourced` above — and the \
        `switch` may omit it. Bury the `Never` one level down inside a struct, and the checker \
        stops looking: it still demands the `.signed` case, even though no `Message.signed` can \
        ever exist. The `unreachable` function is how you discharge it — switch on the impossible \
        field, and the empty switch satisfies the compiler for the same reason it did for \
        `Sourced`: there is nothing to handle. The algebra knew the case was dead; the function \
        is just the paperwork.
        """),
    ]
)
