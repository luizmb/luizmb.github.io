import GeneratorCore

let whatMapMustNotDoArticle = Article(
    title: "What map Must Not Do",
    slug: "what-map-must-not-do",
    emphasis: .text,
    draft: true,
    number: 27,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .functor, .laws, .purity, .effects],
    blocks: [
        .heading(level: .section, text: "The laws cut both ways"),
        .paragraph("""
        The functor laws promise that `map` is trustworthy — but the promise is a contract, and \
        the closure you hand to `map` signs it too. Array's `map` does its part on every call. \
        Whether the whole thing stays lawful depends on your transform, and there are exactly \
        three ways it goes wrong: it performs a side effect, it throws, or the "map" itself \
        changes the container's shape. Each one is worth seeing break.
        """),
        .heading(level: .section, text: "No side effects in the transform"),
        .paragraph("""
        The composition law says two passes and one fused pass are interchangeable. Watch what \
        happens when the transforms print as they run:
        """),
        .code(language: .swift, source: """
        let xs = [1, 2, 3]

        func loudDouble(_ x: Int) -> Int {
            print("doubling \\(x)")
            return x * 2
        }

        func loudAddOne(_ x: Int) -> Int {
            print("adding one to \\(x)")
            return x + 1
        }
        """),
        .code(language: .swift, source: """
        let twoPasses = xs.map(loudDouble).map(loudAddOne)
        // prints:
        // doubling 1
        // doubling 2
        // doubling 3
        // adding one to 2
        // adding one to 4
        // adding one to 6

        let fused = xs.map { loudAddOne(loudDouble($0)) }
        // prints:
        // doubling 1
        // adding one to 2
        // doubling 2
        // adding one to 4
        // doubling 3
        // adding one to 6

        twoPasses == fused   // true, both are [3, 5, 7]
        """),
        .paragraph("""
        The arrays are equal — the composition law delivered exactly what it promised about the \
        values. But look at the console: the two-pass version prints all three `doubling` lines, \
        then all three `adding one` lines; the fused version interleaves them. Two forms the law \
        declares interchangeable turned out to be observably different programs. The law didn't \
        break — the closures broke their side of the deal by doing something besides returning a \
        value.
        """),
        .paragraph("""
        This is why purity in the transform isn't pedantry. Fusing two maps into one was the \
        real optimization from the previous article, and splitting one into two was the free \
        refactor. Both are only safe because a pure transform leaves nothing behind to reorder. \
        Sneak in a print, a log line, an appended-to array outside the closure — and every \
        fusion or split silently changes what your program does.
        """),
        .heading(level: .section, text: "No throwing"),
        .paragraph("""
        Swift's `Array.map` is declared `rethrows`, so handing it a throwing closure compiles \
        without complaint:
        """),
        .code(language: .swift, source: """
        struct NotANumber: Error { let text: String }

        func parse(_ text: String) throws -> Int {
            guard let number = Int(text) else { throw NotANumber(text: text) }
            return number
        }

        let inputs = ["1", "2", "x", "4"]

        do {
            let numbers = try inputs.map(parse)
            print(numbers)
        } catch let error as NotANumber {
            print("could not parse \\"\\(error.text)\\"")
        }
        // prints: could not parse "x"
        """),
        .paragraph("""
        Note what you get when it throws: nothing. `"1"` and `"2"` were already parsed \
        successfully, and both results are discarded — there is no partial array, no \
        `[1, 2, ...]` to inspect. The shape promise the laws rely on — n elements in, n \
        elements out — is off the table entirely; the call either returns a complete array or \
        no array at all.
        """),
        .paragraph("""
        Fusion stops being safe too, because fusing changes which elements get processed before \
        the throw. A counter makes it concrete:
        """),
        .code(language: .swift, source: """
        var touched = 0
        func counted(_ text: String) -> String {
            touched += 1
            return text
        }

        touched = 0
        _ = try? inputs.map(counted).map(parse)
        touched   // 4 — the first pass finished before parse ever threw

        touched = 0
        _ = try? inputs.map { try parse(counted($0)) }
        touched   // 3 — the throw cut the single pass short at "x"
        """),
        .paragraph("""
        To be fair to Swift: `rethrows` here is a deliberate convenience, and `try xs.map(parse)` \
        is a perfectly reasonable error-propagation idiom — use it. Just be clear about what it \
        is: the functor laws are stated about total, non-throwing transforms, and the moment \
        yours can throw, none of the guarantees from the previous article apply to that call.
        """),
        .heading(level: .section, text: "No shape changes"),
        .paragraph("""
        `filter` drops elements, and that's fine — `filter` never claimed to be `map`. The \
        problem is a function that transforms and changes shape while wearing map's name. Say \
        someone writes a "map" that also keeps only even results:
        """),
        .code(language: .swift, source: """
        func mapKeepingEvens(_ transform: (Int) -> Int, _ xs: [Int]) -> [Int] {
            xs.map(transform).filter { $0 % 2 == 0 }
        }

        mapKeepingEvens({ $0 }, [1, 2, 3, 4, 5])                     // [2, 4]
        mapKeepingEvens({ $0 }, [1, 2, 3, 4, 5]) != [1, 2, 3, 4, 5]  // true
        """),
        .paragraph("""
        That inequality is the identity law catching it red-handed: map the identity function \
        and the container must come back untouched, but this one came back missing three \
        elements. No judgment call, no style debate — one check, failed. The same trap catches \
        anything that duplicates or reorders. The laws aren't etiquette; they're the test that \
        tells you whether the thing you wrote is actually a `map`, whatever its name says.
        """),
        .heading(level: .section, text: "The bookend"),
        .paragraph("""
        This series opened with a pure function: same input, same output, nothing else \
        happening. A lawful `map` is that exact discipline handed a container — pure transform \
        in, shape preserved, nothing else happening. Every unlawful map in this article is just \
        an impure function wearing map's clothes: one smuggled in an effect, one smuggled in an \
        early exit, one quietly changed the shape it promised to preserve.
        """),
        .paragraph("""
        Which means the whole walk — from `priceWithTax` through composition, `const`, and the \
        functor laws — was one idea the entire time: fix what a function is allowed to do, and \
        everything built on top of it becomes something you can rely on instead of something \
        you have to re-check. The laws are just that promise, written down where a container is \
        involved. Keep your side of it, and `map` keeps its.
        """),
    ]
)
