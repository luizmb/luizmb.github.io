import CoreFP
import GeneratorCore

let functorsCategoricallyArticle = Article(
    title: "Functors, Categorically",
    slug: "functors-categorically",
    emphasis: .text,
    draft: true,
    number: 30,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.advanced, .categoryTheory, .functor, .math, .laws],
    blocks: [
        .heading(level: .section, text: "The definition, stated properly"),
        .paragraph("""
        Two articles ago, Swift became a category: types are the objects, pure functions are \
        the morphisms, composition is associative, and every type carries an identity function. \
        In a separate arc, the two functor laws were stated and verified for `Optional`, \
        `Array`, `Result`, and publishers — as facts about `map`, with no category theory in \
        sight. This article states the categorical definition of a functor and shows that those \
        were the same thread all along.
        """),
        .paragraph("""
        A functor `F` from a category `C` to a category `D` is a mapping with two components. \
        On objects: every object `A` of `C` is sent to an object `F(A)` of `D`. On morphisms: \
        every morphism `f: A -> B` of `C` is sent to a morphism `F(f): F(A) -> F(B)` of `D`. \
        Read the endpoints carefully — the image of `f` runs between the images of `A` and `B`, \
        not between `A` and `B` themselves. Two equations make the mapping lawful rather than \
        arbitrary. Identities map to identities, where `id_A` is the identity morphism on `A`:
        """),
        .equation(mrow(mconcat([
            mi("F(id_A)"),
            mo("="),
            mi("id_F(A)"),
        ]))),
        .paragraph("""
        And composition is preserved, where `g ∘ f` is standard mathematical order — `f` first, \
        then `g`:
        """),
        .equation(mrow(mconcat([
            mi("F(g ∘ f)"),
            mo("="),
            mi("F(g)"),
            mo("∘"),
            mi("F(f)"),
        ]))),
        .paragraph("""
        That's the entire definition: an object mapping, a morphism mapping, two equations. \
        Anything satisfying it is a functor; nothing else is.
        """),
        .heading(level: .section, text: "Optional, read categorically"),
        .paragraph("""
        `Optional` is a functor on the category of Swift types. The object mapping is the type \
        constructor itself: `Int` is sent to `Int?`, `String` to `String?`, `[Bool]` to \
        `[Bool]?`. This is not an analogy. Objects are types, and `Optional` is a perfectly \
        good mapping from types to types — hand it any object and it hands back another.
        """),
        .paragraph("""
        The morphism mapping has to send every function `(A) -> B` to a function \
        `(A?) -> B?`. That mapping is `map` — visible once it's written as a standalone \
        function instead of a method:
        """),
        .code(language: .swift, source: """
        func lift<A, B>(_ f: @escaping (A) -> B) -> (A?) -> B? {
            { a in a.map(f) }
        }

        func describe(_ x: Int) -> String { "\\(x)" }

        let lifted: (Int?) -> String? = lift(describe)

        lifted(21)    // Optional("21")
        lifted(nil)   // nil
        """),
        .paragraph("""
        The everyday reading of `map` is "a method that applies a closure when there's a value \
        inside." True, but it hides the categorical content. `lift(describe)` — the closure \
        `{ opt in opt.map(describe) }` — is not merely code that happens to use `describe`. It \
        is the image of `describe` under the functor: a genuine morphism \
        `F(describe): Int? -> String?`, an arrow running between the mapped objects. `map` is \
        the morphism half of `Optional`'s functor structure, packaged as method syntax; `lift` \
        just unpackages it.
        """),
        .heading(level: .section, text: "The laws were the definition"),
        .paragraph("""
        Now put the two preservation equations next to the two functor laws from the practical \
        arc. `F(id_A) = id_F(A)` says: send the identity function through `map` and the result \
        is the identity function on the mapped type — mapping with identity changes nothing. \
        That is the identity law, word for word. `F(g ∘ f) = F(g) ∘ F(f)` says: mapping a \
        composite function equals composing the two mapped functions — two maps fuse into one. \
        That is the composition law, word for word.
        """),
        .paragraph("""
        So the laws were never arbitrary rules to memorize. They are the definition of being a \
        functor, translated from arrows into method calls — and because the practical arc \
        already verified both for `Optional`, `Array`, `Result`, and publishers, those four \
        were proven functors before the word was ever introduced. Both checks re-run compactly \
        here, with `identity` written out. First, preservation of identities, for two \
        different functors at once:
        """),
        .code(language: .swift, source: """
        func identity<A>(_ a: A) -> A { a }

        let xs = [1, 2, 3]
        let maybe: Int? = 4

        xs.map(identity) == identity(xs)         // true
        maybe.map(identity) == identity(maybe)   // true
        """),
        .paragraph("""
        Then preservation of composition — remembering that `compose` reads left to right, so \
        `compose(addOne, double)` is the composite `double ∘ addOne` written in application \
        order:
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }

        func addOne(_ x: Int) -> Int { x + 1 }
        func double(_ x: Int) -> Int { x * 2 }

        xs.map(compose(addOne, double)) == xs.map(addOne).map(double)         // true, both [4, 6, 8]
        maybe.map(compose(addOne, double)) == maybe.map(addOne).map(double)   // true, both Optional(10)
        """),
        .heading(level: .section, text: "Endofunctors, to be precise"),
        .paragraph("""
        One refinement. A functor runs between two categories, and nothing in the definition \
        requires them to differ. When source and target are the same category, the functor is \
        called an endofunctor. `Optional` is one — Swift types to Swift types — and so is \
        `Array`, and so is everything else a Swift program can express, because Swift offers \
        exactly one category to work in. Functors between genuinely different categories are \
        everywhere in mathematics; they just aren't expressible here. That's not a limitation \
        worth mourning: both preservation equations hold with full force inside a single \
        category, and every structure the rest of this arc builds on lives entirely in the \
        endofunctor case.
        """),
        .heading(level: .section, text: "From one functor to two"),
        .paragraph("""
        `Optional` and `Array` are now two functors on the same category, and that makes a new \
        question well-posed: what would a principled conversion from one to the other look \
        like — a family of functions, one for every type `A`, taking `[A]` to `A?` (think \
        `first`), constrained to play fair with every `map` in existence? That constraint can \
        be written as a single equation, the families satisfying it have a name — natural \
        transformations — and they're the next article.
        """),
    ]
)
