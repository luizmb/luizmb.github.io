import GeneratorCore

let identityAbsurdIgnoreArticle = Article(
    title: "identity, absurd, ignore: Doing Nothing on Purpose",
    slug: "identity-absurd-ignore",
    emphasis: .text,
    draft: true,
    number: 13,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .helpers, .fun],
    blocks: [
        .heading(level: .section, text: "Three one-liners"),
        .paragraph("""
        These are three functions that compute almost nothing, and that's not a weakness. Like \
        `const` before them, what they add is not computation but semantics: a name at the call \
        site that says exactly what's intended, where an anonymous closure says "look closer".
        """),
        .code(language: .swift, source: """
        func identity<A>(_ a: A) -> A { a }
        """),
        .paragraph("""
        `identity` returns its input untouched. Whatever comes in goes out, unchanged, for any \
        type at all.
        """),
        .code(language: .swift, source: """
        func ignore<A>(_ a: A) { }
        """),
        .paragraph("""
        `ignore` accepts its input and returns `Void` — the value-shaped nothing from two \
        articles ago. It's the mirror of `const`: `const` ignores the input and keeps a chosen \
        output; `ignore` accepts the input and keeps nothing.
        """),
        .code(language: .swift, source: """
        func absurd<A>(_ never: Never) -> A { switch never {} }
        """),
        .paragraph("""
        `absurd` promises to produce any type you like from a `Never` — from the impossible, \
        anything. The empty `switch` compiles because `Never` has no cases, exactly the move the \
        previous article used to discharge an impossible enum case. The compiler even warns that \
        the body will never be executed. It's right. That's the point.
        """),
        .heading(level: .section, text: "Worse ways to spell nothing"),
        .paragraph("""
        Swift already has two other spellings of `identity`, and both behave identically:
        """),
        .code(language: .swift, source: """
        [1, 2, 3].map(identity)   // [1, 2, 3]
        [1, 2, 3].map { $0 }      // [1, 2, 3]
        [1, 2, 3].map(\\.self)     // [1, 2, 3]
        """),
        .paragraph("""
        Same result, worse reading. `{ $0 }` is an anonymous closure the reader must open and \
        evaluate before concluding it does nothing. `\\.self` drags key-path machinery in to \
        express "nothing happens". `identity` costs the same and says what it means. It's the \
        same argument as `{ _ in }` versus `ignore`, and `{ _ in value }` versus `const(value)` — \
        this whole family of functions exists to make do-nothing intent unmistakable at a glance.
        """),
        .heading(level: .section, text: "Where they earn their keep"),
        .paragraph("""
        `identity` shows up wherever an API takes a transform and you want no transformation — \
        just the operation's own effect. `compactMap` transforms and drops `nil`s; plug in \
        `identity` and it just drops `nil`s. `flatMap` transforms and flattens; plug in \
        `identity` and it just flattens.
        """),
        .code(language: .swift, source: """
        [1, nil, 3].compactMap(identity)   // [1, 3]
        [[1, 2], [3]].flatMap(identity)    // [1, 2, 3]
        """),
        .paragraph("""
        `ignore` earns its keep when an API demands a handler and there's genuinely nothing to \
        do with what it delivers:
        """),
        .code(language: .swift, source: """
        func fetchCount(onComplete: (Int) -> Void) {
            onComplete(42)
        }

        fetchCount(onComplete: ignore)
        """),
        .paragraph("""
        `{ _ in }` would compile too, but it reads as a shrug — did someone forget to handle \
        this? `ignore` reads as a decision: this value is deliberately discarded.
        """),
        .paragraph("""
        `absurd` is type plumbing for impossibility. A `Result<Int, Never>` is a result that \
        provably cannot fail — but an API expecting `Result<Int, LoadError>` won't accept it as \
        is. `mapError(absurd)` converts the error channel from "impossible" to any concrete \
        error type, and it type-checks precisely because the conversion can never actually run:
        """),
        .code(language: .swift, source: """
        enum LoadError: Error { case network, decoding }

        let cached: Result<Int, Never> = .success(7)
        let widened: Result<Int, LoadError> = cached.mapError(absurd)   // .success(7)
        """),
        .heading(level: .section, text: "The whole job"),
        .paragraph("""
        None of the three did any work. Every one of them made a call site say what it meant — \
        drop the `nil`s, discard this on purpose, this error cannot happen. That's the whole \
        job, though `identity` in particular has a deeper structural story, coming later in the \
        series.
        """),
    ]
)
