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
        .heading(level: .section, text: "Laziness"),
        .paragraph("""
        Currying doesn't change what's being computed — `(A, B) -> C` and `A -> (B -> C)` carry \
        exactly the same algebra, the same total information. What changes is when the \
        computation actually runs. Each partial application returns a new closure that traps the \
        arguments supplied so far and does nothing else yet; the real work only happens on the \
        call that finally supplies the last argument.
        """),
        .code(language: .swift, source: """
        func filter(by category: String) -> (String) -> ([String]) -> [String] {
            { keyword in
                { items in
                    items.filter { $0.contains(category) && $0.contains(keyword) }
                }
            }
        }

        let byBooks = filter(by: "Books")     // traps "Books" — nothing evaluated yet
        let bookSearch = byBooks("Swift")     // traps "Swift" too — still nothing evaluated
        let results = bookSearch(catalog)     // only now does the actual filtering run
        """),
        .paragraph("""
        That's the same shape as the builder pattern — accumulate arguments across several calls, \
        then execute — built without any mutation. `QueryBuilder().category("Books").keyword("Swift").execute(catalog)` \
        needs a mutable object threading state between calls; `filter(by:)` needs nothing but \
        closures. `byBooks` and `bookSearch` are ordinary, referentially transparent values: you \
        can store them, hand them to something else, or call them again, because trapping an \
        argument in a closure captures it — it doesn't mutate anything shared.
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
