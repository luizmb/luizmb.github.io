import GeneratorCore

let functorLawsArticle = Article(
    title: "The Functor Laws: What Makes map Trustworthy",
    slug: "functor-laws",
    emphasis: .text,
    draft: true,
    number: 26,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .functor, .laws],
    blocks: [
        .heading(level: .section, text: "The name, finally"),
        .paragraph("""
        The last five articles built up a pattern and deliberately left it nameless: `Optional`, \
        `Array`, `Result`, and `Publisher` each carry a `map` that transforms the values inside \
        and preserves the container's shape. The pattern is called a Functor. You've been using \
        functors since your first week of Swift — every `.map` on an optional or an array was \
        one — and the reason you could lean on them without ever being burned is not the method \
        name. It's two laws.
        """),
        .heading(level: .section, text: "Two rules, not one convention"),
        .paragraph("""
        What earns a type the Functor name isn't having a method called `map` — it's that the \
        method obeys the two functor laws, whether or not anyone ever points them out. They're \
        not aspirational guidelines. Any `map` that breaks them is a `map` in name only, and code \
        written against it will eventually misbehave in ways no type signature warns you about.
        """),
        .heading(level: .section, text: "Law 1: mapping with identity changes nothing"),
        .paragraph("""
        Take any array and map it with the identity function — the function that just returns \
        whatever it's handed:
        """),
        .code(language: .swift, source: """
        let xs = [1, 2, 3, 4, 5]

        xs.map { $0 } == xs   // true
        """),
        .paragraph("""
        Nothing about this is approximate. `xs.map { $0 }` doesn't produce an array that \
        happens to look the same — it produces an array that is equal to `xs`, element for \
        element, checked with real `==`. Map the identity function over anything and you get \
        the identity function back: the container, untouched.
        """),
        .heading(level: .section, text: "Law 2: two maps fuse into one"),
        .paragraph("""
        Mapping with `f` and then mapping the result with `g` must give the exact same answer \
        as mapping once with the composition of `f` and `g`. Two concrete functions make this \
        checkable, not just believable:
        """),
        .code(language: .swift, source: """
        func addOne(_ x: Int) -> Int { x + 1 }
        func double(_ x: Int) -> Int { x * 2 }

        let twoPasses = xs.map(addOne).map(double)
        let onePass = xs.map { double(addOne($0)) }

        twoPasses == onePass   // true, both are [4, 6, 8, 10, 12]
        """),
        .paragraph("""
        Two separate traversals of the array, and a single traversal that applies both \
        functions per element, land on the identical output. That's the whole law: mapping \
        with `f` then mapping with `g` is the same as mapping once with `f then g` — the \
        same left-to-right composition the earlier articles built with `compose`.
        """),
        .heading(level: .section, text: "Why this is more than trivia"),
        .paragraph("""
        The composition law is a license, not a curiosity. Two consecutive `.map` calls in real \
        code build an intermediate array you never look at — `.map(addOne)` allocates a full \
        array, then `.map(double)` walks it and allocates a second one. The law guarantees \
        `.map(addOne).map(double)` and `.map { double(addOne($0)) }` produce the same result, so \
        fusing the two calls into one is always safe. Not safe today, on this input, if you \
        squint — safe, full stop, for every input, because the law holds unconditionally.
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }

        xs.map(addOne).map(double) == xs.map(compose(addOne, double))   // true
        """),
        .paragraph("""
        This is a real optimization, not a style preference — one pass over the array instead \
        of two, no intermediate allocation. Compilers and library authors lean on it \
        constantly. It's also why refactoring around `map` is boring in the best sense: split \
        one `map` into two for readability, or merge two into one for speed, and the observable \
        result cannot change. If `map` didn't obey this law, every one of those refactors would \
        need re-verifying by hand, every time.
        """),
        .heading(level: .section, text: "Why the laws hold at all"),
        .paragraph("""
        Neither law is an accident of how arrays happen to be implemented. They hold because of \
        what `map` is restricted to doing: apply a pure function to each value, and change \
        nothing else. No hidden read of ambient state, no hidden mutation, no skipped or \
        duplicated elements, no reordering — the shape of the container is fixed before and \
        after, and the only thing that moves is the value inside it, through a function with no \
        effects of its own.
        """),
        .paragraph("""
        That restriction is the same referential transparency this whole series started from — \
        a pure function returns the same output for the same input, nothing more happening \
        behind the scenes. `map` is just that guarantee wearing a different shape: transform \
        the values, leave everything else alone. The laws aren't a separate property bolted on \
        top — they're what referential transparency looks like once you have a container to \
        move values through instead of a single value. That's the thread running under this \
        whole series: fix what a function is allowed to do, and what you can safely assume \
        about it stops being a guess.
        """),
    ]
)
