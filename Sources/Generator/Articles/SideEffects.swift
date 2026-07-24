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
        .heading(level: .section, text: "A pattern every codebase has"),
        .paragraph("""
        Formatters are expensive to create, so the standard advice — good advice — is to make \
        one and share it. Here's the shared price formatter, and the function every screen in \
        the app uses to show a price:
        """),
        .code(language: .swift, source: """
        import Foundation

        let priceFormatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.locale = Locale(identifier: "en_US")
            return formatter
        }()

        func priceLabel(_ amount: Double) -> String {
            priceFormatter.string(from: NSNumber(value: amount)) ?? "\\(amount)"
        }

        priceLabel(19.99)   // "$19.99"
        """),
        .paragraph("""
        `priceLabel` has the signature `(Double) -> String`, it's three lines long, it has \
        shipped for years, and it is not the function this article is about.
        """),
        .heading(level: .section, text: "The subtle mutation, somewhere else entirely"),
        .paragraph("""
        In another file, someone builds a CSV export. The spec says whole dollars, and the \
        shared formatter is right there — creating a second one would be wasteful, and there's \
        a property for exactly this:
        """),
        .code(language: .swift, source: """
        func exportRow(_ amount: Double) -> String {
            priceFormatter.maximumFractionDigits = 0   // the CSV spec wants whole dollars
            return priceFormatter.string(from: NSNumber(value: amount)) ?? ""
        }

        exportRow(19.99)   // "$20" — exactly what the spec asked for
        """),
        .paragraph("""
        Look at how little there is to see. One assignment, reading like routine local \
        configuration — set up the formatter, use the formatter, the same idiom as the \
        initializer above it. `exportRow` compiles, its tests pass, its output is exactly right. \
        Its signature says `(Double) -> String`, and both the `Double` and the `String` are \
        beyond reproach. What the signature doesn't say is that the function has a second \
        output: it leaves the shared formatter reconfigured, for everyone, forever.
        """),
        .heading(level: .section, text: "Boom"),
        .code(language: .swift, source: """
        priceLabel(19.99)   // "$19.99"
        exportRow(19.99)    // "$20"    — correct, per the spec
        priceLabel(19.99)   // "$20"    — same call as line one, different answer
        """),
        .paragraph("""
        Every price in the app just lost its cents. Not at export time — from export time on. \
        The bug report reads "prices show rounded amounts, but checkout charges the real \
        total", which for a store is somewhere between embarrassing and a legal problem. And \
        it's a nightmare to chase: `priceLabel` reproduces the bug only if some export ran \
        first, in any screen, any time earlier in the session. Test `priceLabel` in isolation \
        and it's flawless. Read its three lines and they haven't changed in years. The guilty \
        line isn't in the function that misbehaves, isn't in the same file, and looks like \
        setup code.
        """),
        .paragraph("""
        Notice what broke, formally: the same expression, `priceLabel(19.99)`, produced two \
        different values in one program run. Before the export it could be replaced by \
        `"$19.99"`; after, it couldn't. Whether a call can be swapped for its result — the \
        substitution that makes code readable one piece at a time — stopped being a property \
        of `priceLabel` and became a property of everything that ran before it.
        """),
        .heading(level: .section, text: "What \"side effect\" means here"),
        .paragraph("""
        `exportRow` reaches outside its own scope and mutates something that lives elsewhere — \
        one property of a shared object. That mutation is invisible in the type signature: \
        `(Double) -> String` promises a string and delivers a correct one, while the real \
        damage travels through a channel no signature mentions. That's a side effect: a hidden, \
        mutated output riding along with the visible one. The function doesn't lie about what \
        it returns — it lies about what it did.
        """),
        .paragraph("""
        And notice that `priceLabel` was never innocent either: it silently depends on the \
        shared formatter's state — a hidden input. Hidden outputs and hidden inputs are two \
        ends of the same wire: someone writes where no signature admits writing, someone reads \
        where no signature admits reading, and the bug lives in the wire between them. The \
        reading side — the co-effect — gets its own article next.
        """),
        .heading(level: .section, text: "The pure fix: own your configuration"),
        .paragraph("""
        The fix isn't cleverness, it's ownership. A function that needs a differently-configured \
        formatter builds its own, uses it, and lets it go — nothing shared, nothing left behind:
        """),
        .code(language: .swift, source: """
        func exportRow(_ amount: Double) -> String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.locale = Locale(identifier: "en_US")
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: amount)) ?? ""
        }
        """),
        .code(language: .swift, source: """
        priceLabel(19.99)   // "$19.99"
        exportRow(19.99)    // "$20"
        priceLabel(19.99)   // "$19.99" — unbothered, no matter what ran before
        """),
        .paragraph("""
        If creating formatters per call genuinely costs too much, sharing is still fine — under \
        one rule: a shared formatter is configured once, at creation, and never written to \
        again. One frozen formatter per configuration, treated as read-only forever. Shared \
        immutable state can't carry a side effect, because there's nothing left to mutate; it's \
        shared mutable state that turns every function touching it into a suspect.
        """),
        .paragraph("""
        Either way, the principle is the same: the configuration a function depends on becomes \
        something it owns or something that cannot change — never something it quietly edits \
        out from under everyone else. `exportRow`'s output is once again exactly what its \
        signature admits to: one string, and nothing else.
        """),
    ]
)
