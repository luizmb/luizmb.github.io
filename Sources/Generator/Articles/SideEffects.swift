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
        .paragraph("""
        If your reaction is "that's not a bug, that's the whole point of an ID generator" — \
        you're right, and that's exactly what makes this function dangerous. It looks useful. \
        It is useful. Every codebase has one. The problem isn't what it does; it's what it \
        quietly makes unsafe everywhere around it.
        """),
        .heading(level: .section, text: "The refactor that introduces a real bug"),
        .paragraph("""
        Here's `nextID()` doing its job. An order gets one fresh id, and two documents are \
        printed from it — a shipping label and a receipt, which must obviously agree:
        """),
        .code(language: .swift, source: """
        func makeShippingLabel(_ id: Int) -> String { "Package #\\(id)" }
        func makeReceipt(_ id: Int) -> String { "Receipt for package #\\(id)" }

        let id = nextID()
        makeShippingLabel(id)   // "Package #1"
        makeReceipt(id)         // "Receipt for package #1"
        """),
        .paragraph("""
        Months later, someone tidying up decides `id` is a needless intermediate variable and \
        inlines it — by hand, or with Xcode's own Editor, Refactor, Inline. Substituting a \
        variable's definition for the variable is the most boring refactor there is; it can't \
        change behavior. Except:
        """),
        .code(language: .swift, source: """
        makeShippingLabel(nextID())   // "Package #2"
        makeReceipt(nextID())         // "Receipt for package #3"
        """),
        .paragraph("""
        The label says one number, the receipt says another. No crash, no compiler warning, no \
        failing assertion — just a package whose paperwork silently stopped matching, discovered \
        weeks later by whoever handles the confused customer. That's the real cost of the hidden \
        mutation: not that `nextID()` misbehaves, but that a refactor which is provably safe on \
        pure code became a bug factory, and nothing in any signature marked the danger zone.
        """),
        .heading(level: .section, text: "Why equational reasoning breaks"),
        .paragraph("""
        In pure code you can take any expression, replace it with the value it computes, and \
        the program still means the same thing. `2 + 2` can be swapped for `4` anywhere it \
        appears, forever. That substitution is what makes reasoning about code tractable — you \
        can read a call, know its answer, and stop thinking about it. And it's precisely the \
        move the inline refactor makes: it treats `id` and the expression that produced it, \
        `nextID()`, as interchangeable.
        """),
        .paragraph("""
        For `nextID()`, they aren't. One `nextID()` call is not substitutable for another, \
        because every call advances hidden state — the expression doesn't stand for a value, it \
        stands for "a different value each time you evaluate me". Inline it once, and one \
        evaluation becomes two. The refactor didn't break the rules; the function was never \
        playing by them.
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
        And the label bug from earlier? It's now impossible to write by accident. Run the same \
        inline refactor against the pure version and nothing changes, because the expression \
        really does stand for its value:
        """),
        .code(language: .swift, source: """
        makeShippingLabel(nextID(after: 0).id)   // "Package #1"
        makeReceipt(nextID(after: 0).id)         // "Receipt for package #1" — still agreeing
        """),
        .paragraph("""
        To get two different ids out of the pure version you have to visibly thread the counter \
        forward — `nextID(after: counter1)` — which means diverging paperwork can't happen \
        silently; it would have to be written on purpose, in plain sight.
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
