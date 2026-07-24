import CoreFP
import GeneratorCore

let countingTypesArticle = Article(
    title: "Counting Types",
    slug: "counting-types",
    emphasis: .text,
    draft: true,
    number: 9,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .algebraicDataTypes, .math],
    blocks: [
        .heading(level: .section, text: "Every type has a size"),
        .paragraph("""
        A type is just the set of values it can hold, and that set has a size — the number of \
        distinct values you could ever put in a variable of that type. `Bool` is the simplest \
        example: it has exactly two values.
        """),
        .code(language: .swift, source: """
        let a: Bool = true
        let b: Bool = false
        // No third value exists — those two cover every possible Bool.
        """),
        .equation(mrow(mconcat([mo("|"), mi("Bool"), mo("|"), mo("="), mn("2")]))),
        .paragraph("""
        Nothing else can go in a `Bool`. Not `nil`, not `2`, not some third mystery state — the \
        type is fully described by enumerating `true` and `false`.
        """),
        .heading(level: .section, text: "Enums count their cases"),
        .paragraph("""
        The same idea applies to any enum with no associated values: its size is just the number \
        of cases you wrote.
        """),
        .code(language: .swift, source: """
        enum TrafficLight {
            case red
            case yellow
            case green
        }
        // TrafficLight has exactly 3 values: .red, .yellow, .green — no more, no less.
        """),
        .equation(mrow(mconcat([mo("|"), mi("TrafficLight"), mo("|"), mo("="), mn("3")]))),
        .paragraph("""
        Two values for `Bool`, three for `TrafficLight` — counting a type is starting to look \
        mechanical. The next two cases are where it stops being obvious.
        """),
        .heading(level: .section, text: "The type with exactly one value"),
        .paragraph("""
        Swift has a type whose entire set of possible values has exactly one member: `Void`, \
        which is just another name for the empty tuple `()`.
        """),
        .code(language: .swift, source: """
        let onlyPossibleValue: Void = ()
        """),
        .equation(mrow(mconcat([mo("|"), mi("Void"), mo("|"), mo("="), mn("1")]))),
        .paragraph("""
        There's no second value `Void` could hold — `()` is it. That changes what it means for a \
        function to "return nothing". A function declared without a return type still has one: \
        `Void`, spelled out or not.
        """),
        .code(language: .swift, source: """
        func logMessage(_ text: String) {
            print(text)
        }

        // Written out in full, that's exactly this:
        func logMessageExplicit(_ text: String) -> Void {
            print(text)
            return ()
        }
        """),
        .paragraph("""
        `logMessage` isn't skipping a return value — it's returning the one value `Void` has. \
        The `return ()` is always there, just usually invisible, because there's only one thing \
        it could ever be.
        """),
        .heading(level: .section, text: "The type with no values at all"),
        .paragraph("""
        Swift also has a type at the opposite extreme: `Never`, whose set of possible values is \
        empty. Not "one value that happens to be a placeholder" like `Void` — genuinely zero. \
        Nothing in the language can construct an instance of `Never`.
        """),
        .equation(mrow(mconcat([mo("|"), mi("Never"), mo("|"), mo("="), mn("0")]))),
        .paragraph("""
        That has a sharp consequence for any function whose return type is `Never`: it can \
        never actually return, in the normal sense of producing a value and handing control back \
        to the caller. Producing a value would mean constructing an instance of a type that has \
        none to construct — a contradiction. So a `Never`-returning function has to do something \
        else instead: loop forever, or end the program some other way, before it ever reaches a \
        point where it would need to hand back a result. The type isn't a hint about intent — \
        it's a guarantee, checked by the compiler, that the function's normal control flow never \
        completes.
        """),
        .heading(level: .section, text: "Why the count matters"),
        .paragraph("""
        `Bool` at 2, `TrafficLight` at 3, `Void` at 1, `Never` at 0 — four numbers, but one idea: \
        every type has a precise size, and that size is something you can compute, not just \
        estimate. Once you can count the values a single type holds, you can count the values of \
        anything built out of several types combined — which is exactly what turns "how many \
        values" into "how many functions" or "how many possible structures", the subject of the \
        next two articles.
        """),
    ]
)
