import GeneratorCore

let pureFunctionsArticle = Article(
    title: "Pure Functions: The Same Answer, Every Time",
    slug: "pure-functions",
    emphasis: .text,
    draft: true,
    number: 1,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity],
    blocks: [
        .heading(level: .section, text: "A function that never surprises you"),
        .paragraph("""
        Here's a function that adds 8% tax to a subtotal:
        """),
        .code(language: .swift, source: """
        func priceWithTax(_ subtotal: Double, taxRate: Double) -> Double {
            subtotal * (1 + taxRate)
        }
        """),
        .paragraph("""
        Call it three times with the same arguments:
        """),
        .code(language: .swift, source: """
        priceWithTax(100, taxRate: 0.08)   // 108.0
        priceWithTax(100, taxRate: 0.08)   // 108.0
        priceWithTax(100, taxRate: 0.08)   // 108.0
        """),
        .paragraph("""
        Same answer, every time. That's not an accident of this particular example — it's true no \
        matter when you call it, how many times you've called it before, what else is running in \
        the program, or what today's date happens to be. `priceWithTax` only looks at the two \
        values you hand it, and it only communicates back through its return value. It doesn't read \
        a clock, a network connection, a global variable, or anything else sitting outside its own \
        parameter list. That's what "pure" means: same inputs, same output, and no observable \
        interaction with the world other than taking arguments in and handing a result back.
        """),
        .heading(level: .section, text: "What impure looks like"),
        .paragraph("""
        Contrast that with a version that logs every call:
        """),
        .code(language: .swift, source: """
        var callCount = 0

        func priceWithTaxLogged(_ subtotal: Double, taxRate: Double) -> Double {
            callCount += 1
            print("call #\\(callCount)")
            return subtotal * (1 + taxRate)
        }
        """),
        .paragraph("""
        Run this three times and the return value is still `108.0` every time — but that's no \
        longer the whole story. Each call also mutates `callCount` and prints to the console. \
        Those are side effects: changes to the world that happen outside the return value, and \
        that anyone else touching `callCount` or watching stdout can observe. The output is honest \
        proof of the same input producing the same result, but the function did more than compute \
        that result — it left tracks. A pure function leaves none.
        """),
        .heading(level: .section, text: "Why this is worth caring about"),
        .paragraph("""
        Pure functions are easy to test. `priceWithTax` needs no setup, no fake network layer, no \
        mock clock — you call it and check the answer:
        """),
        .code(language: .swift, source: """
        assert(priceWithTax(100, taxRate: 0.08) == 108.0)
        """),
        .paragraph("""
        `priceWithTaxLogged` isn't much harder to test in isolation, but the moment something else \
        in the codebase also touches `callCount`, tests can start interfering with each other \
        depending on run order — a problem that simply doesn't exist for a function with nothing \
        to interfere with.
        """),
        .paragraph("""
        Pure functions are also safe to combine. Feed the output of one straight into another and \
        there's no hidden coordination to worry about — no shared state that has to be reset \
        in between, no ordering dependency beyond the data flowing from one call to the next:
        """),
        .code(language: .swift, source: """
        func applyDiscount(_ price: Double, percentOff: Double) -> Double {
            price * (1 - percentOff)
        }

        applyDiscount(priceWithTax(100, taxRate: 0.08), percentOff: 0.1)   // 97.2
        """),
        .paragraph("""
        And because the same input always produces the same output, a pure function is in \
        principle cacheable — memoizable. Look up `priceWithTax(100, taxRate: 0.08)` once, and \
        the answer is good forever; nothing about the world changes what it should have returned.
        """),
        .paragraph("""
        Purity can break in two directions — a function can [[side-effects|quietly do something \
        to the world beyond its return value]], or [[co-effects|quietly let something from the \
        world leak in beyond its parameters]] — and each of those is its own topic still to come.
        """),
    ]
)
