import CoreFP
import GeneratorCore

let productTypesArticle = Article(
    title: "Product Types: Pairing Every Value with Every Value",
    slug: "product-types",
    emphasis: .text,
    draft: true,
    number: 10,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .algebraicDataTypes, .math, .dataStructures],
    blocks: [
        .heading(level: .section, text: "Two Bools, four values"),
        .paragraph("""
        `(Bool, Bool)` looks like it should hold "twice as much" as `Bool` on its own. It doesn't. \
        Write out every distinct value the type can hold:
        """),
        .code(language: .swift, source: """
        (false, false)
        (false, true)
        (true, false)
        (true, true)
        """),
        .paragraph("""
        Four values, not two. Each of the two possible first elements can be paired with each of \
        the two possible second elements — that's `2 * 2`, not `2 + 2`. The same holds for a \
        struct with two `Bool` fields; it's the same type in different clothing:
        """),
        .code(language: .swift, source: """
        struct Coordinate {
            let x: Bool
            let y: Bool
        }

        // Exactly 4 valid instances — same 4 combinations as the tuple above.
        Coordinate(x: false, y: false)
        Coordinate(x: false, y: true)
        Coordinate(x: true, y: false)
        Coordinate(x: true, y: true)
        """),
        .paragraph("""
        Nothing about `Coordinate` restricts which `x` can appear with which `y`. Every field is \
        independent of every other field, so every combination is a distinct, valid value of the \
        type.
        """),
        .heading(level: .section, text: "The general rule"),
        .paragraph("""
        This isn't a `Bool`-specific coincidence. For any two types `A` and `B`, a tuple `(A, B)` \
        — or a two-field struct with fields of those types — has one value for every pairing of an \
        `A` value with a `B` value:
        """),
        .equation(mrow(mconcat([
            mo("|"), mo("("), mi("A"), mo(","), mi("B"), mo(")"), mo("|"),
            mo("="),
            mo("|"), mi("A"), mo("|"), mo("×"), mo("|"), mi("B"), mo("|"),
        ]))),
        .paragraph("""
        That's why these are called product types: the size of the pair is the product of the \
        sizes of its parts. Some type combinations get their size by adding — a pair gets its size \
        by multiplying, and that difference is exactly what earns it the name.
        """),
        .heading(level: .section, text: "Not just tuples — any struct"),
        .paragraph("""
        The rule doesn't stop at two fields, and it doesn't care whether the fields have the same \
        type. Add a third field, of a different shape entirely:
        """),
        .code(language: .swift, source: """
        enum TrafficLight {
            case red, yellow, green
        }

        struct Signal {
            let isFlashing: Bool
            let isNight: Bool
            let color: TrafficLight
        }
        """),
        .paragraph("""
        `isFlashing` has 2 possible values, `isNight` has 2, `color` has 3 — and every combination \
        of the three is a distinct, valid `Signal`, because nothing links one field's value to \
        another's. The total count is the product of all three:
        """),
        .equation(mrow(mconcat([mn("2"), mo("×"), mn("2"), mo("×"), mn("3"), mo("="), mn("12")]))),
        .code(language: .swift, source: """
        // A few of the 12 distinct Signal values:
        Signal(isFlashing: false, isNight: false, color: .red)
        Signal(isFlashing: false, isNight: false, color: .yellow)
        Signal(isFlashing: true, isNight: true, color: .green)
        // ...9 more, and no others.
        """),
        .paragraph("""
        This generalizes to any number of fields, of any types: the size of a struct is the \
        product of the sizes of its fields, full stop. A tuple is just the special case with no \
        field names.
        """),
        .heading(level: .section, text: "Why \"product\""),
        .paragraph("""
        The name isn't a metaphor — it's the Cartesian product from set theory, the same operation \
        that builds a coordinate grid. Line up 3 possible row values against 4 possible column \
        values and every `(row, column)` pairing is one cell:
        """),
        .code(language: .swift, source: """
        struct Cell {
            let row: Int
            let column: Int
        }

        let rows = [0, 1, 2]
        let columns = [0, 1, 2, 3]

        var cells: [Cell] = []
        for row in rows {
            for column in columns {
                cells.append(Cell(row: row, column: column))
            }
        }

        cells.count   // 12 — one Cell for every (row, column) pairing
        """),
        .paragraph("""
        3 rows times 4 columns is 12 cells for the same reason 2 `isFlashing` values times 2 \
        `isNight` values times 3 `color` values is 12 `Signal` values: multiplication counts \
        pairings. `A * B` isn't borrowed language from arithmetic to describe types — arithmetic \
        and type sizes are counting the exact same thing, which is why "product type" is not a \
        metaphor but a literal description.
        """),
    ]
)
