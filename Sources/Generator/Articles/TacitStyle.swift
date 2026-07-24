import GeneratorCore

let tacitStyleArticle = Article(
    title: "Tacit Style: Functions Without Naming Arguments",
    slug: "tacit-style",
    emphasis: .text,
    draft: true,
    number: 18,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .tacitStyle, .composition],
    blocks: [
        .heading(level: .section, text: "The normal way"),
        .paragraph("""
        Here's a small function: uppercase a string, then append an exclamation mark.
        """),
        .code(language: .swift, source: """
        func shout(_ s: String) -> String { s.uppercased() + "!" }

        shout("hello")   // "HELLO!"
        """),
        .paragraph("""
        `s` is named, and the body reads like a recipe: take `s`, uppercase it, append `"!"`. \
        That's the normal way to write a function — you name the input, then describe what \
        happens to it, step by step.
        """),
        .heading(level: .section, text: "Wiring functions together"),
        .paragraph("""
        Once you have `compose`, there's another way to get the same behavior: build it out of \
        smaller functions that already exist, without ever naming the input at all.
        """),
        .code(language: .swift, source: """
        func compose<A, B, C>(_ f: @escaping (A) -> B, _ g: @escaping (B) -> C) -> (A) -> C {
            { a in g(f(a)) }
        }
        """),
        .paragraph("""
        Split `shout` into its two steps, each a function on its own:
        """),
        .code(language: .swift, source: """
        func uppercase(_ s: String) -> String { s.uppercased() }
        func exclaim(_ s: String) -> String { s + "!" }
        """),
        .paragraph("""
        Now wire them together:
        """),
        .code(language: .swift, source: """
        let shoutTacit = compose(uppercase, exclaim)

        shoutTacit("hello")   // "HELLO!"
        """),
        .paragraph("""
        No `{ s in ... }`, no `s` anywhere. `shoutTacit` is built entirely by composing \
        `uppercase` and `exclaim` — the same two steps `shout` performs, just never given a name \
        to operate on. Run both against the same inputs and they agree exactly:
        """),
        .code(language: .swift, source: """
        for input in ["hello", "it works", "functional programming"] {
            assert(shout(input) == shoutTacit(input))
        }
        """),
        .heading(level: .section, text: "What you actually gain"),
        .paragraph("""
        `shout` describes how to get the result: take this variable, call this method on it, \
        concatenate that. `shoutTacit` describes what the result is: `uppercase` then \
        `exclaim`. For a two-step pipeline like this, reading off the steps is arguably clearer \
        than reading a mutation of a named variable — there's no `s` to track through the body, \
        just a sequence of transformations.
        """),
        .paragraph("""
        That's the whole trick: composition lets you build new functions by wiring old ones \
        together, and once the wiring is the entire body, naming the argument adds nothing. The \
        style's name is literal — tacit, understood without being said. The argument is still \
        right there in the types; it just never needs mentioning.
        """),
        .heading(level: .subsection, text: "Where it stops helping"),
        .paragraph("""
        This scales badly past a handful of steps. A five-deep chain of composed functions with \
        unfamiliar names forces you to hold every intermediate type in your head with no variable \
        to anchor to — at that point, naming the argument and writing the pipeline step by step is \
        the more readable choice. Tacit style is a tool for short, well-named pipelines, not a rule \
        to apply everywhere.
        """),
    ]
)
