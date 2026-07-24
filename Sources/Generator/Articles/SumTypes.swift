import CoreFP
import GeneratorCore

let sumTypesArticle = Article(
    title: "Sum Types: Why Enums Add",
    slug: "sum-types",
    emphasis: .text,
    draft: true,
    number: 11,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .algebraicDataTypes, .math, .dataStructures],
    blocks: [
        .heading(level: .section, text: "Enums add, they don't multiply"),
        .paragraph("""
        Every type has a size — the number of distinct values it can hold. Tuples and structs \
        multiply their field sizes together, because every field's values coexist: for any value \
        of the first field, any value of the second is still possible. Enums are the other basic \
        way to combine types, and they use the other arithmetic operation. Their size is a sum, \
        not a product — which is exactly why they're called sum types.
        """),
        .code(language: .swift, source: """
        enum TrafficLight {
            case red
            case yellow
            case green
        }
        """),
        .paragraph("""
        None of these three cases carries any data. Each one contributes exactly one value — \
        itself. Three cases, three values: `TrafficLight` has size 3, and the case list you just \
        wrote out already is the exhaustive list of values — there's nothing left to count.
        """),
        .heading(level: .section, text: "Cases with payloads: add the payload sizes"),
        .paragraph("""
        A case with no payload behaves like it carries a type with exactly one value — it always \
        contributes 1, the way `.red`, `.yellow`, and `.green` did above. A case that does carry \
        data contributes as many values as that payload type has, because the case can be paired \
        with any of them.
        """),
        .code(language: .swift, source: """
        enum Answer {
            case yesOrNo(Bool)
            case maybe
        }
        """),
        .paragraph("""
        `yesOrNo` carries a `Bool`, so it contributes 2 values — one for every possible `Bool`. \
        `maybe` carries nothing, so it contributes 1, exactly like a no-payload case. The size of \
        `Answer` is the sum of those two numbers:
        """),
        .equation(mrow(mconcat([
            mo("|"), mi("Answer"), mo("|"),
            mo("="),
            mo("|"), mi("Bool"), mo("|"),
            mo("+"),
            mn("1"),
            mo("="),
            mn("2"),
            mo("+"),
            mn("1"),
            mo("="),
            mn("3"),
        ]))),
        .code(language: .swift, source: """
        // The 3 values Answer can hold, and no others:
        Answer.yesOrNo(true)
        Answer.yesOrNo(false)
        Answer.maybe
        """),
        .paragraph("""
        No fourth value exists — that's what `2 + 1 = 3` is telling you.
        """),
        .heading(level: .section, text: "Optional is a sum type in disguise"),
        .paragraph("""
        `Optional` isn't special syntax bolted onto the language. It's an ordinary enum with two \
        cases, shaped almost exactly like this:
        """),
        .code(language: .swift, source: """
        enum Maybe<Wrapped> {
            case none
            case some(Wrapped)
        }
        """),
        .paragraph("""
        `none` carries nothing, so it contributes 1 value — the same way `maybe` did above. \
        `some(Wrapped)` carries a `Wrapped`, so it contributes as many values as `Wrapped` has. \
        Substitute `Bool` for `Wrapped` and the count is identical to `Answer`:
        """),
        .equation(mrow(mconcat([
            mo("|"), mi("Bool?"), mo("|"),
            mo("="),
            mo("|"), mi("Bool"), mo("|"),
            mo("+"),
            mn("1"),
            mo("="),
            mn("2"),
            mo("+"),
            mn("1"),
            mo("="),
            mn("3"),
        ]))),
        .code(language: .swift, source: """
        // The 3 values Optional<Bool> can hold, and no others:
        let allOptionalBools: [Bool?] = [
            nil,
            .some(true),
            .some(false),
        ]
        """),
        .paragraph("""
        `nil` is the `none` case. The other two are every possible `Bool`, each wrapped in \
        `some`. Three values total, and `Optional<Bool>` can't hold a fourth — the same 2 + 1 = 3 \
        as `Answer`, just spelled with library types instead of a custom enum.
        """),
        .heading(level: .section, text: "Why \"sum\""),
        .paragraph("""
        An enum's cases are mutually exclusive alternatives — a disjoint union, in set-theory \
        terms. A value of `Answer` is either `.yesOrNo` or `.maybe`, never both at once, so \
        counting its possibilities means adding the alternatives rather than multiplying them. \
        Contrast that with a struct: every field holds a value simultaneously, so every \
        combination of field values is itself a distinct value, and sizes multiply. An enum only \
        ever has one case present at a time — that's the entire reason addition replaces \
        multiplication.
        """),
    ]
)
