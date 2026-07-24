import GeneratorCore

let sideEffectsArticle = Article(
    title: "Side Effects: The Hidden Output Problem",
    slug: "side-effects",
    emphasis: .text,
    draft: true,
    number: 2,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity, .effects],
    blocks: [
        .heading(level: .section, text: "A function that lies about its output"),
        .paragraph("""
        `nextID()` has the signature `() -> Int`. Nothing in that signature says the answer \
        depends on how many times you've already called it. But it does:
        """),
        .code(language: .swift, source: """
        var counter = 0

        func nextID() -> Int {
            counter += 1
            return counter
        }
        """),
        .paragraph("""
        Call it twice in a row — same function, same (empty) arguments — and you get two \
        different results:
        """),
        .code(language: .swift, source: """
        print(nextID())   // 1
        print(nextID())   // 2
        """),
        .heading(level: .section, text: "Why equational reasoning breaks"),
        .paragraph("""
        In pure code you can take any expression, replace it with the value it computes, and \
        the program still means the same thing. `2 + 2` can be swapped for `4` anywhere it \
        appears, forever. That substitution is what makes reasoning about code tractable — you \
        can read a call, know its answer, and stop thinking about it.
        """),
        .paragraph("""
        `nextID()` breaks that substitution. The call on the first line above returned `1`. If \
        `nextID()` really stood for the value `1`, replacing every later occurrence of \
        `nextID()` with `1` should change nothing. It changes everything — the second line \
        printed `2`, not `1`. The two occurrences of the exact same expression are not \
        interchangeable, and the calls keep advancing every time the function runs again:
        """),
        .code(language: .swift, source: """
        let a = nextID()   // 3
        let b = nextID()   // 4
        print(a == b)      // false — yet `a` and `b` are the same expression, called twice
        """),
        .heading(level: .section, text: "What \"side effect\" means here"),
        .paragraph("""
        `nextID()` reaches outside its own arguments to mutate something that lives elsewhere \
        — a global variable, in this case. That mutation is invisible in the type signature: \
        `() -> Int` promises nothing about `counter`. Each call leaves the world changed for the \
        next call, which is exactly what makes the output unpredictable from the call site \
        alone. That's a side effect: a hidden, mutated output. The dual problem — a function \
        that looks self-contained but secretly reads hidden ambient input instead of mutating \
        anything — is a co-effect, and it gets its own article.
        """),
        .heading(level: .section, text: "The pure fix: thread the counter through"),
        .paragraph("""
        Instead of reaching out to a shared counter, pass the current counter value in as an \
        argument, and hand back the next counter value alongside the id. Nothing is mutated — \
        the "next state" is just part of what the function returns:
        """),
        .code(language: .swift, source: """
        func nextID(after counter: Int) -> (id: Int, nextCounter: Int) {
            let next = counter + 1
            return (id: next, nextCounter: next)
        }
        """),
        .paragraph("""
        Now the substitution principle holds again. `nextID(after: 0)` always returns \
        `(id: 1, nextCounter: 1)` — not "usually", not "the first time", always — no matter how \
        many times you call it or what happened earlier in the program:
        """),
        .code(language: .swift, source: """
        var counter = 0
        let (id1, counter1) = nextID(after: counter)
        let (id2, counter2) = nextID(after: counter1)

        print(id1, counter1)   // 1 1
        print(id2, counter2)   // 2 2
        """),
        .paragraph("""
        The caller passes `counter1` — the counter `nextID` just handed back — into the next \
        call. State that used to live in a shared global now moves through arguments and return \
        values, one call at a time, in plain sight.
        """),
        .paragraph("""
        Nothing clever happened here. The information that used to travel through a hidden \
        channel — a mutable global variable — now travels through a visible one: an argument \
        going in, a return value coming out. That's the whole fix for effects: a function stops \
        reaching outside itself, and instead takes the "before" as input and produces the \
        "after" as output, leaving the caller to decide what happens to it next.
        """),
    ]
)
