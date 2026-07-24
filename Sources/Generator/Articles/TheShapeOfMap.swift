import GeneratorCore

let theShapeOfMapArticle = Article(
    title: "The Shape of map",
    slug: "the-shape-of-map",
    emphasis: .text,
    draft: true,
    number: 25,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .functor],
    blocks: [
        .heading(level: .section, text: "Four containers, one closure"),
        .paragraph("""
        The last four articles walked through `map` one container at a time: `Optional`, `Array`, \
        `Result`, and Combine's publishers. Each made sense on its own terms. Put them next to \
        each other and something else shows up.
        """),
        .code(language: .swift, source: """
        import Combine

        func double(_ x: Int) -> Int { x * 2 }
        enum LoadError: Error { case notFound }

        Optional(5).map(double)                          // Optional(10)
        [1, 2, 3].map(double)                            // [2, 4, 6]
        Result<Int, LoadError>.success(5).map(double)    // success(10)

        [1, 2, 3].publisher
            .map(double)
            .sink { print($0) }                          // prints 2, then 4, then 6
        """),
        .paragraph("""
        Same `double`, untouched, four times. Nothing about `double` knows it is inside an \
        optional, an array, a result, or a stream — it is `(Int) -> Int` and nothing more. Each \
        container takes that plain function and applies it to whatever values it happens to be \
        holding, in whatever way "holding" means for that container: maybe one value, maybe \
        several, maybe one that arrived instead of an error, maybe a few spread out over time.
        """),
        .heading(level: .section, text: "Read the signatures"),
        .paragraph("""
        Write out what each call actually is — a container of `Int` and a transform go in, a \
        container of something comes out:
        """),
        .code(language: .swift, source: """
        // (Int?, (Int) -> String) -> String?
        // ([Int], (Int) -> String) -> [String]
        // (Result<Int, E>, (Int) -> String) -> Result<String, E>
        // (Publisher of Int, (Int) -> String) -> Publisher of String
        """),
        .paragraph("""
        Four containers, one template. Give `map` a function `(A) -> B` and it hands back the \
        same kind of container it started with, now holding `B`:
        """),
        .code(language: .swift, source: """
        // (Container<A>, (A) -> B) -> Container<B>
        """),
        .paragraph("""
        `Container` is not something you can write in Swift — there is no way to make a function \
        generic over the container itself — but that line is exactly what all four signatures \
        instantiate. The template is real even where the language can't spell it.
        """),
        .heading(level: .section, text: "What stays fixed, what changes"),
        .paragraph("""
        The word to hold on to is shape. Each container has structure that `map` refuses to \
        touch. `Optional` keeps present-or-absent: `nil` stays `nil`, a value stays a value. \
        `Array` keeps length and order: three elements in, three elements out, same positions. \
        `Result` keeps which side you're on: a success stays a success, and a failure passes \
        through with the function never called. A publisher keeps the number and order of its \
        emissions. In no case does `map` add, drop, reorder, retry, or fail. The shape is frozen.
        """),
        .paragraph("""
        The one thing that does change is the values inside — and "change" includes the type. \
        The tour mostly doubled `Int`s, but nothing pins the output type to the input type:
        """),
        .code(language: .swift, source: """
        func describe(_ x: Int) -> String { "#\\(x)" }

        let maybeLabel: String? = Optional(5).map(describe)
        // Optional("#5")

        let labels: [String] = [1, 2, 3].map(describe)
        // ["#1", "#2", "#3"]

        let outcome: Result<String, LoadError> = Result<Int, LoadError>.success(5).map(describe)
        // success("#5")
        """),
        .paragraph("""
        Same shapes as before — still one optional slot, still three array positions, still the \
        success side — but the cargo went from `Int` to `String`. The container's type parameter \
        changed; everything structural about the container did not.
        """),
        .heading(level: .section, text: "One idea, four coats"),
        .paragraph("""
        So this is not four features that happen to share a method name. It is one idea wearing \
        four coats: a container with a fixed shape, plus a way to transform the cargo without \
        disturbing that shape. And it isn't a Swift coincidence either — the same pattern, with \
        the same template signature, shows up across languages and libraries that have never \
        heard of each other. A pattern that repeatable doesn't stay anonymous: it has a proper \
        name, and two laws any implementation must obey to deserve it. Both are the next article.
        """),
    ]
)
