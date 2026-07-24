import GeneratorCore

let mapOptionalArticle = Article(
    title: "map on Optional: Transforming What Might Not Be There",
    slug: "map-optional",
    emphasis: .text,
    draft: true,
    number: 21,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .functor, .dataStructures],
    blocks: [
        .heading(level: .section, text: "The unwrap–transform–rewrap dance"),
        .paragraph("""
        Swift keeps handing you values wrapped in containers: an `Optional` that may hold \
        nothing, an `Array` that may hold many, a `Result` that may hold a failure, a Combine \
        `Publisher` that holds values you don't have yet. All four answer the same question the \
        same way — you want to transform the value without disturbing its wrapper — and the \
        answer is called `map`. This article starts a short tour through those containers with \
        the simplest one: `Optional`.
        """),
        .paragraph("""
        Say you parsed a number from user input. Parsing can fail, so you're holding an `Int?`, \
        and you want to double the value — if it's there:
        """),
        .code(language: .swift, source: """
        let scanned: Int? = Int("21")   // Optional(21)

        let doubled: Int?
        if let value = scanned {
            doubled = value * 2
        } else {
            doubled = nil
        }
        // doubled == Optional(42)
        """),
        .paragraph("""
        Eight lines, three steps: check whether a value is present, transform it, wrap the \
        result back up. Only one of those lines — `value * 2` — is the actual work. Everything \
        else is ceremony, and it repeats every single time you touch an optional this way.
        """),
        .paragraph("""
        `map` is that ceremony, packaged. You hand it just the transformation:
        """),
        .code(language: .swift, source: """
        let doubled = scanned.map { $0 * 2 }   // Optional(42)
        """),
        .paragraph("""
        And when parsing fails, there's nothing to transform — `nil` goes in, `nil` comes out, \
        and the closure is never called at all:
        """),
        .code(language: .swift, source: """
        let junk = Int("twenty-one")         // nil
        let stillNil = junk.map { $0 * 2 }   // nil — the closure never runs
        """),
        .heading(level: .section, text: "The shape never changes"),
        .paragraph("""
        Think of `Optional` as a container that holds zero or one value. `map` transforms what's \
        inside without touching the container's own shape: present stays present, absent stays \
        absent. It can never turn `.some` into `.none`, and it certainly can't conjure a value \
        out of `.none`. What can change is the type of the thing inside:
        """),
        .code(language: .swift, source: """
        let count: Int? = 3
        let label = count.map { "\\($0) items" }   // Optional("3 items")
        """),
        .paragraph("""
        An `Int?` went in, a `String?` came out — the payload changed type, the container did \
        not. That guarantee is what makes `map` safe to reach for without thinking: it moves \
        exactly as much risk through your code as was already there, no more.
        """),
        .heading(level: .section, text: "It's just a switch"),
        .paragraph("""
        There's no magic behind the method. If the standard library didn't ship it, you could \
        write it yourself in five lines:
        """),
        .code(language: .swift, source: """
        func map<Wrapped, NewWrapped>(
            _ optional: Wrapped?,
            _ transform: (Wrapped) -> NewWrapped
        ) -> NewWrapped? {
            switch optional {
            case .some(let value): .some(transform(value))
            case .none: .none
            }
        }
        """),
        .paragraph("""
        Both cases are right there: `.some` unwraps, transforms, rewraps; `.none` passes \
        through untouched. The `if let` dance from the top of the article, given a name.
        """),
        .heading(level: .section, text: "In the wild"),
        .paragraph("""
        Real models are full of optional fields, and `map` keeps the optionality at the edges \
        instead of spreading `if let` blocks through your logic:
        """),
        .code(language: .swift, source: """
        struct User {
            let firstName: String
            let middleName: String?
        }

        let grace = User(firstName: "Grace", middleName: "brewster")
        let alan = User(firstName: "Alan", middleName: nil)

        grace.middleName.map { $0.uppercased() }   // Optional("BREWSTER")
        alan.middleName.map { $0.uppercased() }    // nil
        """),
        .paragraph("""
        One expression per user, and the absent case handles itself. `Optional` won't be the \
        only container that works this way — next up, the exact same `map` idea on `Array`, \
        where the container holds not zero-or-one value but any number of them.
        """),
    ]
)
