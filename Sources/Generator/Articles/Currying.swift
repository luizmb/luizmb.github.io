import GeneratorCore

let curryingArticle = Article(
    title: "Currying: One Argument at a Time",
    slug: "currying",
    emphasis: .text,
    blocks: [
        .heading(level: .section, text: "What currying does"),
        .paragraph("""
        Currying transforms a function that takes multiple arguments into a chain of \
        functions that each take a single argument. Take a function of type \
        `(Int, String) -> Bool`: currying turns it into `(Int) -> (String) -> Bool`. Instead of \
        calling `f(1, "text")`, you call `f(1)("text")` — `let bool = f(1, "text")` becomes \
        `let bool = f(1)("text")`. Once that shape is familiar, we can talk about it in general: \
        any `(A, B) -> C` becomes `A -> (B -> C)`.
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
        .heading(level: .section, text: "Curry anything"),
        .paragraph("""
        Every curried function so far — `curriedAdd`, `filter(by:)` — was written by hand: a \
        function returning a closure returning a closure. That nesting is entirely mechanical, so \
        it's worth writing once, generically, instead of by hand every time. This is FP's actual \
        `curry`:
        """),
        .code(language: .swift, source: """
        public func curry<A: Sendable, B, C>(
            _ function: @escaping @Sendable (A, B) -> C
        ) -> @Sendable (A) -> @Sendable (B) -> C {
            { (a: A) -> @Sendable (B) -> C in
                { (b: B) -> C in
                    function(a, b)
                }
            }
        }
        """),
        .paragraph("""
        `curry` takes any two-argument function and returns its curried form, generic over \
        whatever `A`, `B`, and `C` happen to be — the exact transformation from the first section, \
        done once instead of by hand each time. The `A: Sendable` constraint (and the `@Sendable` \
        on both closures) exist because `a` gets captured inside the inner closure: for that inner \
        closure to safely cross a concurrency boundary, whatever it closed over has to be safe to \
        send across one too. FP actually ships two overloads — this `Sendable` one, picked \
        automatically wherever a `@Sendable` closure is expected, and a plain version without the \
        constraint for contexts that don't need it.
        """),
        .code(language: .swift, source: """
        let curriedAdd2 = curry(add)      // (Int) -> (Int) -> Int — same as curriedAdd, for free
        curriedAdd2(2)(3)                 // 5

        let curriedContains = curry { (text: String, needle: String) in text.contains(needle) }
        let inGreeting = curriedContains("Hello, functional world")
        inGreeting("functional")          // true
        """),
        .paragraph("""
        FP's `partialApply` is built directly on top: `partialApply(function, value)` is just \
        `curry(function)(value)` — fixing the first argument and handing back the remaining \
        curried function in one call, instead of writing `curry(f)(a)` yourself.
        """),
        .heading(level: .subsection, text: "Where this shows up in FP"),
        .paragraph("""
        Swift dropped its built-in curried function syntax years ago, but the pattern is still \
        foundational — point-free composition and dependency injection via `Reader` both lean on \
        exactly this shape: a function that takes its dependencies one at a time, deferring the \
        real work until the last one arrives.
        """),
    ]
)
