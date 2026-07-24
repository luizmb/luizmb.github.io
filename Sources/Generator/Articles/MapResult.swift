import GeneratorCore

let mapResultArticle = Article(
    title: "map on Result: Transforming the Happy Path",
    slug: "map-result",
    emphasis: .text,
    draft: true,
    number: 23,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .functor, .dataStructures],
    blocks: [
        .heading(level: .section, text: "A container with two sides"),
        .paragraph("""
        `Optional` holds zero or one value; its shape is presence or absence. `Array` holds many; \
        its shape is length and order. `Result<Success, Failure>` holds exactly one value — but on \
        one of two sides. Its shape is which side it's on.
        """),
        .code(language: .swift, source: """
        enum FetchError: Error { case offline }

        let fetched: Result<Int, FetchError> = .success(21)
        let failed: Result<Int, FetchError> = .failure(.offline)
        """),
        .paragraph("""
        `map` follows the same rule it did on the previous two containers: transform the contents, \
        preserve the shape. On `Result`, the contents are the success value — so the transform runs \
        only on the success side, and a failure passes through completely untouched:
        """),
        .code(language: .swift, source: """
        fetched.map { $0 * 2 } == .success(42)       // true
        failed.map { $0 * 2 } == .failure(.offline)  // true
        """),
        .paragraph("""
        (`Result` is `Equatable` whenever both sides are — `Int` is, and an enum with no \
        associated values gets `==` for free — so both checks compile and pass.) In the second \
        line the closure never ran at all. And `map` never converts one side into the other: a \
        success stays a success, a failure stays a failure carrying the exact same error. The \
        shape you put in is the shape you get out.
        """),
        .heading(level: .section, text: "Why this matters: chains"),
        .paragraph("""
        Without `map`, every step of a computation over a `Result` means a `switch`: unwrap, check \
        which side you're on, transform, re-wrap. With `map`, you just keep transforming the happy \
        path — parse, convert, format — and never unwrap in between:
        """),
        .code(language: .swift, source: """
        let size: Result<Int, FetchError> = .success(48_000)

        let label = size
            .map { $0 / 1000 }     // .success(48)
            .map { "\\($0) KB" }    // .success("48 KB")

        label == .success("48 KB")  // true
        """),
        .paragraph("""
        Run the exact same chain over a failure and neither closure executes — the error just \
        rides along, unchanged, through every step:
        """),
        .code(language: .swift, source: """
        let offline: Result<Int, FetchError> = .failure(.offline)

        let noLabel = offline
            .map { $0 / 1000 }
            .map { "\\($0) KB" }

        noLabel == .failure(.offline)  // true
        """),
        .paragraph("""
        Note what changed and what didn't: the success type went from `Int` to `String`, but the \
        failure side is still the original `FetchError`, untouched. That's the deal `map` offers — \
        write the whole pipeline as if everything succeeds, and handle the error once, at the end, \
        instead of at every step.
        """),
        .heading(level: .section, text: "The mirror image: mapError"),
        .paragraph("""
        Swift also ships `mapError`, which does exactly the opposite: it transforms the failure \
        side and leaves a success untouched — useful for translating a low-level error into \
        whatever type your caller expects. Its existence sharpens what `map` alone promises: on a \
        type with two sides, `map` is the success-side transform, by definition.
        """),
        .paragraph("""
        That's three containers — `Optional`, `Array`, `Result` — and one rule: transform the \
        contents, preserve the shape. Every one of them held values that are already here. The \
        last stop is a container whose values haven't arrived yet: publishers.
        """),
    ]
)
