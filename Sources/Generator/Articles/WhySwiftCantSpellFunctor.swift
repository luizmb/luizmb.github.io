import GeneratorCore

let whySwiftCantSpellFunctorArticle = Article(
    title: "Why Swift Can't Spell Functor",
    slug: "why-swift-cant-spell-functor",
    emphasis: .text,
    draft: true,
    number: 32,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.advanced, .categoryTheory, .functor, .swift],
    blocks: [
        .heading(level: .section, text: "The step that looks inevitable"),
        .paragraph("""
        The categorical account of a functor was a two-part package: a mapping of objects and a \
        mapping of arrows, subject to the identity and composition laws. `Optional`, `Array`, and \
        `Result` each supply exactly that package — send the type `A` to `Optional<A>`, send the \
        function `f` to `map(f)` — and the laws were checked for each, one at a time. Three \
        instances of one definition. In Swift, three types sharing one contract is the textbook \
        cue for a protocol: `Equatable` abstracts over "has `==`", and every generic algorithm \
        over `Equatable` is written once. The next move writes itself — declare `Functor` once, \
        conform all three, and never state `map`'s contract per type again.
        """),
        .paragraph("""
        Here is that protocol, transcribed as directly as Swift's syntax allows, together with \
        the compiler's verdict — both error messages are the Swift 6.3 compiler's, verbatim:
        """),
        .code(language: .swift, source: """
        // does not compile:
        protocol Functor {
            associatedtype F<A>
            // error: associated types must not have a generic parameter list
            func map<A, B>(_ transform: (A) -> B) -> F<B>
            // error: cannot specialize non-generic type 'Self.F'
        }
        """),
        .paragraph("""
        Neither message is a syntax nitpick with a workaround one search away. They are the \
        surface of a genuine boundary in Swift's generics, and this article — the last of the \
        formal stretch — is about naming that boundary precisely, measuring what it costs, and \
        then measuring what it does not cost.
        """),
        .heading(level: .section, text: "Types versus type constructors"),
        .paragraph("""
        Start with a distinction the series has used informally since the practical tour of \
        `map`. `Optional<Int>` is a type: it has values, `.some(5)` and `.none`, and a variable \
        can hold one. `Optional` by itself is not a type — no value in any running program has \
        type `Optional`, full stop. It is an operation on types: hand it `Int`, get back \
        `Optional<Int>`. The categorical article called this the object half of the functor — a \
        mapping of objects, which for Swift's category means a mapping of types to types. The \
        standard name for such a thing is a type constructor.
        """),
        .paragraph("""
        Swift's generic parameters quantify over types — complete ones. Every `<T>` ever written \
        in this series stands for something like `Int` or `[String]` or `Optional<Data>`: a \
        finished type, argument slots filled. The `F<A>` in the failed protocol asks for \
        something different — a parameter that stands for the constructor itself, argument slot \
        still open. A hole in the shape of a generic type. Swift has no variable that ranges \
        over those, and the missing capability has a name: higher-kinded types. The "kind" is \
        the type system one level up — complete types like `Int` have kind `*`, while `Optional` \
        and `Array` have kind `* -> *`, functions from types to types. Swift's generics quantify \
        over kind `*` only.
        """),
        .paragraph("""
        The protocol is not even required to hit the wall. Drop to a free function and ask for \
        the template signature directly — the one the practical tour wrote as a comment, \
        `(Container<A>, (A) -> B) -> Container<B>`:
        """),
        .code(language: .swift, source: """
        // does not compile:
        func mapAny<F, A, B>(_ container: F<A>, _ transform: (A) -> B) -> F<B>
        // error: cannot specialize non-generic type 'F'   (at F<A>)
        // error: cannot specialize non-generic type 'F'   (at F<B>)
        """),
        .paragraph("""
        "Cannot specialize non-generic type" is the whole story in five words. Having declared \
        `F` as an ordinary type parameter, the compiler can only read it as a complete type, and \
        a complete type takes no argument — so `F<A>` parses as nonsense. The declaration that \
        would fix it, "let `F` range over one-argument type constructors", has no Swift \
        spelling. That is the entire wall, stated once. What follows is a tour of hitting it \
        from the other directions.
        """),
        .heading(level: .section, text: "How close a protocol can get"),
        .paragraph("""
        Swift's associated types get surprisingly close, and it is instructive to watch exactly \
        where they stop. Here is a version that compiles, runs, and is genuinely generic over \
        the container:
        """),
        .code(language: .swift, source: """
        protocol EndoMappable {
            associatedtype Element
            func endoMap(_ transform: (Element) -> Element) -> Self
        }

        extension Array: EndoMappable {
            func endoMap(_ transform: (Element) -> Element) -> [Element] { map(transform) }
        }

        extension Optional: EndoMappable {
            func endoMap(_ transform: (Wrapped) -> Wrapped) -> Wrapped? { map(transform) }
        }

        func doubled<C: EndoMappable>(_ container: C) -> C where C.Element == Int {
            container.endoMap { $0 * 2 }
        }

        doubled([1, 2, 3])       // [2, 4, 6]
        doubled(Optional(5))     // Optional(10)
        """),
        .paragraph("""
        `doubled` is written once and runs against both containers — real abstraction, no \
        tricks. But read the requirement's type. The transform is `(Element) -> Element`: \
        whatever it is given, it must return the same type. The name `endoMap` is honest about \
        the concession. Half of `map` — the half where the cargo changes type while the shape is \
        frozen, `Int` in, `String` out — is gone, because stating it requires the return type \
        "same constructor, applied to `B`". Try to say that and the wall reappears:
        """),
        .code(language: .swift, source: """
        // does not compile:
        protocol Functor {
            associatedtype Element
            func map<B>(_ transform: (Element) -> B) -> Self<B>
            // error: cannot specialize non-generic type 'Self'
        }
        """),
        .paragraph("""
        Same error, new spelling. `Self` names one complete type — for the `Array` conformance \
        it is `Array<Element>`, whole, slot filled. So does every associated type. What `map`'s \
        signature needs is a name for the constructor with its argument left open, and every \
        route to one — `F<B>`, `Self<B>`, an associated type with its own parameter — is the \
        same absent feature wearing a different syntax.
        """),
        .heading(level: .section, text: "What the wall costs"),
        .paragraph("""
        The cost is concrete and worth stating without softening. First, `map` is defined once \
        per container, forever — this series wrote it for `Optional`, `Array`, `Result`, and a \
        publisher, four bodies for one idea, and every future container pays the same tax. \
        Second, and more expensive: no function can be written against "any functor". The most \
        ordinary utility imaginable — given any container of numbers and a formatting function, \
        map the formatter over it — has an unwritable signature:
        """),
        .code(language: .swift, source: """
        // Not expressible in Swift today — F cannot range over containers:
        // func formatted<F: Functor>(_ numbers: F<Int>, _ format: (Int) -> String) -> F<String>
        """),
        .paragraph("""
        Not hard to write — impossible to state. Every caller instead picks a concrete \
        container first and calls that container's own `map`, which works, and duplicates.
        """),
        .paragraph("""
        This is not a limit on the idea, only on the venue. Haskell declares the abstraction in \
        one line — `fmap` is written once with type `Functor f => (a -> b) -> f a -> f b`, the \
        lowercase `f` ranging over exactly the type constructors Swift cannot quantify over — \
        and Scala does the same with a type parameter declared `F[_]`, the underscore marking \
        the open argument slot. The concept is real, precise, and implemented in production \
        languages. And the boundary is a fact about Swift's type system as it stands, not a law \
        of nature: kinds and constructor polymorphism are well-understood theory, other \
        compilers ship them, and nothing prevents some future Swift from joining them. Today's \
        Swift has not.
        """),
        .heading(level: .section, text: "What the wall does not cost"),
        .paragraph("""
        A finale about a missing feature risks reading as a retraction, so look back at what the \
        formal stretch actually claimed — and notice that none of it needed the feature. The \
        category of Swift types landed as `compose` and `identity` plus two laws, checked with \
        running code. Initial and terminal objects landed as `Never` and `Void`, characterised \
        by counting arrows. Functors landed as per-type `map` implementations with per-type law \
        checks. Natural transformations landed as ordinary generic functions between concrete \
        containers, their naturality squares checkable the same way. Four articles of category \
        theory, zero higher-kinded types required.
        """),
        .paragraph("""
        That is because the theory's contribution was never a shared implementation. It was the \
        knowledge of what every implementation must satisfy. The two laws are stated per type \
        and checked per type — mechanically, the same shape every time:
        """),
        .code(language: .swift, source: """
        func double(_ x: Int) -> Int { x * 2 }
        func describe(_ x: Int) -> String { "#\\(x)" }

        // Identity: mapping the identity function changes nothing — per type.
        Optional(5).map { $0 } == Optional(5)   // true
        [1, 2, 3].map { $0 } == [1, 2, 3]       // true

        // Composition: map f, then map g, equals mapping the composite — per type.
        Optional(5).map(double).map(describe) == Optional(5).map { describe(double($0)) }   // true
        [1, 2, 3].map(double).map(describe) == [1, 2, 3].map { describe(double($0)) }       // true
        """),
        .paragraph("""
        Duplication, yes — the same two checks, once per container, where Haskell would state \
        them once. But nothing about the checks is guesswork. Which laws to test, why the same \
        two keep appearing across containers that share no code, what a principled conversion \
        between containers has to preserve — all of that came from the theory, and all of it \
        survived the translation into a language that cannot name the abstraction it came from.
        """),
        .paragraph("""
        So the honest summary of the wall: it costs deduplication, not understanding. You cannot \
        write `map` once for every functor. You can know exactly what every hand-written `map` \
        must satisfy, and check it — which is precisely what this series has been doing since \
        long before the word "functor" appeared. Swift can't spell `Functor`. Every functor in \
        these articles obeyed the laws anyway, and the proof was never the protocol. It was the \
        checks.
        """),
    ]
)
