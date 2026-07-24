import CoreFP
import GeneratorCore

let initialAndTerminalObjectsArticle = Article(
    title: "Initial and Terminal Objects",
    slug: "initial-terminal-objects",
    emphasis: .text,
    draft: true,
    number: 29,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.advanced, .categoryTheory, .math, .algebraicDataTypes],
    blocks: [
        .heading(level: .section, text: "Characterizing without counting"),
        .paragraph("""
        The practical arc characterized `Never` and `Void` by counting: zero values and one \
        value, the 0 and 1 of the type algebra. Category theory cannot make that move. A \
        category knows its objects and its morphisms and nothing else — objects are opaque, \
        so "how many values does it have" is not a question the theory can ask. Whatever is \
        special about these two types has to be restated in terms of arrows alone. This \
        article does that, and lands on the same two types.
        """),
        .paragraph("""
        The definitions. An object is initial when there is exactly one morphism from it to \
        every object in the category. An object is terminal when there is exactly one \
        morphism to it from every object. Each definition packs two claims: such a morphism \
        exists, and it is the only one. Convention writes the initial object as 0 and the \
        terminal object as 1 — the same digits counting assigned to `Never` and `Void`, but \
        this time the arrows have to earn them on their own.
        """),
        .equation(mrow(mconcat([mn("0"), mo("→"), mi("A")]))),
        .equation(mrow(mconcat([mi("A"), mo("→"), mn("1")]))),
        .heading(level: .section, text: "Never is initial"),
        .paragraph("""
        The claim to check: for any type `A`, there is exactly one function `Never -> A`. \
        Swift can write the existence half literally:
        """),
        .code(language: .swift, source: """
        func absurd<A>(_ never: Never) -> A {
            switch never {}
        }
        """),
        .paragraph("""
        The empty switch compiles. Exhaustiveness demands one branch per case, and `Never` \
        is an enum with no cases, so zero branches satisfy the demand — exhaustiveness over \
        nothing is trivially met. The compiler even annotates the switch with a warning that \
        it "will never be executed", which is precisely the point: no value of type `Never` \
        exists, so `absurd` can never actually run. It type-checks anyway, as the vacuous \
        promise "if you hand me the impossible, I'll hand you anything" — a promise that \
        can never be called in.
        """),
        .code(language: .swift, source: """
        let toInt: (Never) -> Int = absurd
        let toBool: (Never) -> Bool = absurd
        let toAnything: (Never) -> [String: Double] = absurd
        """),
        .paragraph("""
        That is existence: one arrow from `Never` to every object, all of them the same \
        generic function instantiated at a different target. Uniqueness is just as vacuous: \
        any two functions `Never -> A` agree on every input, because there are no inputs to \
        disagree on. Behavior is all a category can see, and by behavior there is exactly \
        one function `Never -> A` for every `A`. That is the initial-object definition, met \
        word for word.
        """),
        .heading(level: .section, text: "Void is terminal"),
        .paragraph("""
        The mirror claim: for any type `A`, there is exactly one function `A -> Void`. \
        Existence is one line:
        """),
        .code(language: .swift, source: """
        func discard<A>(_ a: A) -> Void { () }
        """),
        .paragraph("""
        Uniqueness this time is not vacuous — it is forced from the output side. A function \
        `A -> Void` must return a `Void`, and `()` is the only `Void` there is. Write a \
        second implementation as differently as possible and it cannot help agreeing with \
        the first on every input:
        """),
        .code(language: .swift, source: """
        func alsoDiscard(_ n: Int) -> Void {
            let _ = n.description + " characters of busywork"
        }

        (0..<100).allSatisfy { discard($0) == alsoDiscard($0) }   // true
        """),
        .paragraph("""
        `alsoDiscard` does pointless work along the way, but no caller can tell: both \
        functions return `()` on every input, and equal outputs on all inputs is the only \
        notion of "same function" the theory has. Up to behavior there is one function \
        `A -> Void` — terminal, exactly. Note where each uniqueness came from: `Never` \
        leaves no inputs to disagree on, `Void` leaves no outputs to disagree with.
        """),
        .heading(level: .section, text: "Unique up to isomorphism"),
        .paragraph("""
        The counting argument pinned `Never` down exactly: zero values, one type. The \
        arrow argument pins it down up to isomorphism, which is the categorical fingerprint: \
        any two initial objects are interchangeable relabelings of each other. Swift makes \
        this concrete, because `Never` is not the only initial object around — any empty \
        enum qualifies, by the same vacuous argument:
        """),
        .code(language: .swift, source: """
        enum Impossible {}

        func vanish<A>(_ value: Impossible) -> A {
            switch value {}
        }
        """),
        .paragraph("""
        A full proof is beyond this article's scope, but the sketch is short. Take two \
        initial objects. Each has exactly one arrow to the other — initiality hands them \
        over for free. Composing the two gives an arrow from the first object back to \
        itself; but an initial object has exactly one arrow to every object, including \
        itself, and the identity is already such an arrow. So the round trip is the \
        identity, and by the same argument so is the round trip on the other side — the \
        two arrows form an isomorphism. Here the pair is `absurd` instantiated at \
        `Impossible` and `vanish` instantiated at `Never`:
        """),
        .code(language: .swift, source: """
        let forward: (Never) -> Impossible = absurd
        let backward: (Impossible) -> Never = vanish
        """),
        .paragraph("""
        The definition never once mentioned values, yet it identifies the type as sharply \
        as counting did — up to renaming, which is the only sameness category theory ever \
        promises, and the only sameness it ever needs. The dual argument runs identically \
        for terminal objects: `Void`, a single-case enum, a struct with no stored \
        properties — all terminal, all relabelings of one another.
        """),
        .heading(level: .section, text: "Duality"),
        .paragraph("""
        Read the two definitions again: exactly one morphism from the object, exactly one \
        morphism to it. They are the same sentence with every arrow reversed. That is not \
        a coincidence of this pair — it is duality, a pattern category theory is saturated \
        with. Every concept has a mirror concept obtained by flipping all the arrows, and \
        the mirror conventionally wears a "co-" prefix: the same prefix behind co-effects, \
        met long ago in the practical arc, and behind many names still to come. Whenever \
        "co-" shows up, it is announcing exactly this — the same definition, arrows \
        reversed.
        """),
        .paragraph("""
        The next article gives `map` the same treatment these two types just received: \
        functors, viewed categorically, as structure-preserving mappings between whole \
        categories.
        """),
    ]
)
