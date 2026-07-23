import GeneratorCore

let currying = Article(
    title: "Currying: One Argument at a Time",
    slug: "currying",
    emphasis: .text,
    blocks: [
        .heading(level: .section, text: "What currying does"),
        .paragraph("""
        Currying transforms a function that takes multiple arguments into a chain of \
        functions that each take a single argument. A function of type `(A, B) -> C` becomes \
        `A -> (B -> C)`: instead of calling `f(a, b)`, you call `f(a)(b)`.
        """),
        .code(language: .swift, source: """
        func add(_ a: Int, _ b: Int) -> Int { a + b }

        func curriedAdd(_ a: Int) -> (Int) -> Int {
            { b in a + b }
        }

        let addFive = curriedAdd(5)
        addFive(3) // 8
        """),
        .heading(level: .section, text: "Partial application"),
        .paragraph("""
        The value of currying is partial application: fixing the first argument produces a \
        new, reusable function. `addFive` isn't a call in progress — it's a first-class function \
        you can pass around, map over a collection, or compose with others.
        """),
        .code(language: .swift, source: """
        let numbers = [1, 2, 3, 4]
        let plusFive = numbers.map(addFive)
        // [6, 7, 8, 9]
        """),
        .heading(level: .subsection, text: "Where this shows up in FP"),
        .paragraph("""
        Swift dropped its built-in curried function syntax years ago, but the pattern is still \
        foundational — it's how partial application, point-free composition, and dependency \
        injection via `Reader` all work under the hood. FP's `curry` and `partialApply` helpers \
        convert an ordinary multi-argument function into this nested single-argument form without \
        you writing the nesting by hand.
        """),
    ]
)

let articles = [currying]

func report(_ path: String, _ result: Result<Void, GeneratorError>) {
    switch result {
    case .success:
        print("Wrote \(path)")
    case .failure(let error):
        print("Failed to write \(path): \(error)")
    }
}

report("dist/style.css", writeStylesheet(to: "dist/style.css").runReader(.live))
report("dist/fonts", writeFonts(into: "dist/fonts").runReader(.live))
report("dist/index.html", writeHomePage(articles, to: "dist/index.html").runReader(.live))

for article in articles {
    report("dist/articles/\(article.slug).html", writeArticle(article, into: "dist/articles").runReader(.live))
}
