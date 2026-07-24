import GeneratorCore

let firstClassFunctionsArticle = Article(
    title: "Functions as First-Class Values",
    slug: "first-class-functions",
    emphasis: .text,
    draft: true,
    number: 5,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .functions],
    blocks: [
        .heading(level: .section, text: "A function is just a value"),
        .paragraph("""
        `Int` is a type. `String` is a type. `(Int, Int) -> Int` is also a type — a function that \
        takes two `Int`s and returns an `Int`. There's nothing special about it. You can put a \
        value of that type in a constant, the same way you'd put `5` in one:
        """),
        .code(language: .swift, source: """
        let op: (Int, Int) -> Int = (+)

        op(2, 3)   // 5
        """),
        .paragraph("""
        `(+)` here isn't being called — the parentheses around it just let you refer to the \
        operator as a value instead of using it infix. `op` now holds that value. Calling `op(2, 3)` \
        calls whatever function `op` happens to hold, exactly like calling any other function \
        constant.
        """),
        .heading(level: .section, text: "Several functions, one array"),
        .paragraph("""
        If a function is a value, a collection of functions is just a collection, no different \
        from an array of integers:
        """),
        .code(language: .swift, source: """
        let operations: [(Int, Int) -> Int] = [(+), (-), (*)]

        for operation in operations {
            print(operation(10, 4))
        }
        // 14
        // 6
        // 40
        """),
        .paragraph("""
        Same two numbers, three different functions pulled one at a time out of the array and \
        applied. Nothing here is doing anything an `[Int]` loop doesn't already do — the elements \
        just happen to be functions instead of numbers.
        """),
        .heading(level: .section, text: "Passing a function in"),
        .paragraph("""
        Once functions are values, a function that takes a function as one of its parameters isn't \
        a special kind of function — it's the same kind of function as one that takes an `Int`, \
        with a function-shaped parameter instead of an `Int`-shaped one:
        """),
        .code(language: .swift, source: """
        func applyTwice(_ transform: (Int) -> Int, to value: Int) -> Int {
            transform(transform(value))
        }

        func double(_ x: Int) -> Int { x * 2 }

        applyTwice(double, to: 3)   // 12
        """),
        .paragraph("""
        `applyTwice` doesn't know or care that `transform` happens to be `double`. It just calls \
        whatever function it was handed, twice. Swap `double` for any other `(Int) -> Int` and \
        `applyTwice` keeps working without a single line changing — that's the entire point of \
        taking a function as a parameter instead of hardcoding one call inside the body.
        """),
        .heading(level: .section, text: "Returning a function out"),
        .paragraph("""
        The same reasoning runs in the other direction. A function that returns a function isn't \
        returning something exotic — it's returning a value, and that value's type happens to be a \
        function type:
        """),
        .code(language: .swift, source: """
        func adder(_ amount: Int) -> (Int) -> Int {
            { value in value + amount }
        }

        let addFive = adder(5)
        addFive(10)   // 15
        """),
        .paragraph("""
        `adder(5)` runs once and produces a function — `{ value in value + 5 }` — which gets \
        stored in `addFive`. `amount` is captured inside that closure the moment it's built, so \
        `addFive` remembers `5` without needing to be told again on every call.
        """),
        .paragraph("""
        And because `addFive` is a function value like any other, it can go straight back into the \
        higher-order function from before:
        """),
        .code(language: .swift, source: """
        applyTwice(addFive, to: 0)   // 10
        """),
        .paragraph("""
        `applyTwice` still has no idea where `addFive` came from — a top-level declaration, a \
        function that built it on the fly, it makes no difference. That's what it means for \
        functions to be first-class: a parameter or a return type that happens to be a function is \
        exactly as unremarkable as one that happens to be an `Int`. Everything ahead in this \
        series — currying's returned closures, composition's wiring, `map` itself — is built \
        entirely on that fact.
        """),
    ]
)
