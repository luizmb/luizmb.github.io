import GeneratorCore

let structsAsFrozenArgumentsArticle = Article(
    title: "Structs as Frozen Arguments",
    slug: "structs-as-frozen-arguments",
    emphasis: .text,
    draft: true,
    number: 7,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .currying, .swift],
    blocks: [
        .heading(level: .section, text: "A tax bracket, two ways"),
        .paragraph("""
        Take a function that computes net pay from a tax rate and a gross salary:
        """),
        .code(language: .swift, source: """
        func calculateNet(rate: Double, gross: Double) -> Double {
            gross * (1 - rate)
        }

        calculateNet(rate: 0.35, gross: 50000)   // 32500.0
        """),
        .paragraph("""
        Now the same computation, as a struct instead of a free function:
        """),
        .code(language: .swift, source: """
        struct TaxBracket {
            let rate: Double

            func netPay(fromGross gross: Double) -> Double {
                gross * (1 - rate)
            }
        }

        let bracketB = TaxBracket(rate: 0.35)
        bracketB.netPay(fromGross: 50000)        // 32500.0
        """),
        .paragraph("""
        Both give the same answer. But look at what `bracketB` actually is: the moment it's \
        constructed, `rate` is fixed at `0.35` and stays that way — `rate` is a `let`, there's no \
        setter, no mutation, nothing that could change it later. From that point on, \
        `bracketB.netPay(fromGross:)` only ever needs the one remaining argument, because the \
        first one is already baked into the instance.
        """),
        .heading(level: .section, text: "The same shape as curry"),
        .paragraph("""
        That should sound familiar. Currying `calculateNet` and applying it to `0.35` produces \
        exactly the same thing: a function of one remaining argument, with the rate already \
        trapped.
        """),
        .code(language: .swift, source: """
        let curriedNet = curry(calculateNet)
        let netForBracketB = curriedNet(0.35)

        netForBracketB(50000)                    // 32500.0
        """),
        .paragraph("""
        `bracketB.netPay(fromGross:)` and `netForBracketB` are interchangeable for every gross \
        salary you hand them. One is a method on a value with a stored property; the other is a \
        closure that captured a value. The mechanism looks different — a field lookup versus a \
        captured variable — but the effect on the caller is identical: an argument that used to be \
        required is now already supplied, permanently, and only one call is left to make.
        """),
        .heading(level: .section, text: "Why it's still referentially transparent"),
        .paragraph("""
        `bracketB.netPay(fromGross: 50000)` always returns `32500.0`, no matter how many times you \
        call it, no matter what else is going on in the program. There's nothing to make it return \
        anything else: `rate` can't change after construction, `netPay` reads no global state and \
        performs no I/O, and its result depends on nothing but its two inputs — `bracketB` itself \
        and the `gross` argument. Same struct instance, same argument, same output, every time. \
        That's the whole definition of referential transparency, and it holds here exactly as it \
        holds for a plain function or a curried closure.
        """),
        .paragraph("""
        Constructing a different instance is just supplying a different first argument, not \
        mutating anything: `TaxBracket(rate: 0.42)` is a separate, independent value from \
        `bracketB`, in the same way `curriedNet(0.42)` is a separate closure from \
        `netForBracketB`. Nothing about either one can reach back and change the other.
        """),
        .heading(level: .subsection, text: "Not strict currying, same algebra"),
        .paragraph("""
        Calling this currying would be sloppy in the type-theory sense — `TaxBracket` isn't \
        literally a function of type `(Double) -> (Double) -> Double`, it's a value with a stored \
        property and a method. There's no `(Double) -> ...` type anywhere in its signature. But \
        algebraically, the two constructions carry the same information and the same behavior: an \
        argument decided once, ahead of time, and a remainder that still needs to be supplied \
        later. Whether that frozen argument lives in a closure's capture list or a struct's stored \
        property is an implementation detail, not a difference in what's being expressed.
        """),
        .paragraph("""
        In everyday Swift, the struct version is usually the more natural of the two. Reaching for \
        `curry` and building up nested closures by hand only to store the result somewhere makes \
        sense when functions are already the currency you're passing around. Most of the time, \
        though, a named struct with a `let` property and a method says the same thing more \
        plainly — and gives it a name (`TaxBracket`) instead of leaving it anonymous.
        """),
    ]
)
