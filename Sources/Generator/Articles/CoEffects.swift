import GeneratorCore

let coEffectsArticle = Article(
    title: "Co-Effects: The Hidden Input Problem",
    slug: "co-effects",
    emphasis: .text,
    draft: true,
    number: 3,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity, .effects, .swift],
    blocks: [
        .heading(level: .section, text: "A function that looks pure"),
        .paragraph("""
        The server sends prices as strings; the app turns them into numbers:
        """),
        .code(language: .swift, source: """
        import Foundation

        func parsePrice(_ text: String) -> Double? {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.number(from: text)?.doubleValue
        }

        parsePrice("19.99")   // 19.99
        """),
        .paragraph("""
        Hold this function to the previous article's standard and it passes with honors. A fresh \
        formatter every call — nothing shared, nothing mutated, nothing left behind for anyone \
        else to trip on. `String` in, `Double?` out, and nothing in the name hints at clocks or \
        counters or anything ambient. It parses `"19.99"` on your Mac, in every test, in every \
        demo, every time. It looks as pure as arithmetic.
        """),
        .heading(level: .section, text: "The input nobody wrote"),
        .paragraph("""
        It isn't. `NumberFormatter()` doesn't come out of its initializer neutral — it comes \
        out preloaded with `Locale.current`, the device's region setting. Nobody typed that \
        dependency; it was baked in at the factory. Which means `parsePrice` takes two inputs: \
        the string in its parameter list, and the region of the phone it happens to be running \
        on. Pin the locale explicitly — standing in for customers' devices, the way a test \
        would — and the second input becomes visible:
        """),
        .code(language: .swift, source: """
        func parsePrice(_ text: String, locale: Locale) -> Double? {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.locale = locale
            return formatter.number(from: text)?.doubleValue
        }

        parsePrice("19.99", locale: Locale(identifier: "en_US"))   // 19.99
        parsePrice("19.99", locale: Locale(identifier: "de_DE"))   // nil
        parsePrice("19.99", locale: Locale(identifier: "fr_FR"))   // nil
        """),
        .paragraph("""
        In German and French regions the decimal separator is a comma, so `"19.99"` isn't a \
        number there — it's a rejection. Same function, same string, same server response: on a \
        Berlin customer's phone, the price comes back `nil`.
        """),
        .heading(level: .section, text: "Boom"),
        .paragraph("""
        So the cart renders without prices — or refuses to render at all — for every customer \
        whose phone is set to most of Europe. Meanwhile the entire development team, the CI \
        fleet, and every demo device runs a US region, where the function is flawless. This bug \
        cannot be reproduced on the machines that look for it — not because it's rare, but \
        because the failing input isn't in the code, the logs, or the payload. It's in the \
        customer's Settings app. The one-star reviews say "cart is broken"; the debugger says \
        everything is fine, and both are right.
        """),
        .paragraph("""
        That's what makes a hidden input sneakier than a hidden output. The previous article's \
        bug at least left evidence — state, somewhere, had changed, and you could find it. Here \
        nothing changed anywhere. There's no mutation to spot, no trace to diff, no order of \
        operations to reconstruct. The function is even deterministic on any single device — \
        it just quietly answers a question you didn't ask: not "what number is this string?" \
        but "what number is this string, around here?"
        """),
        .heading(level: .section, text: "It's a whole family"),
        .paragraph("""
        `Locale.current` has siblings, and they all behave this way: `Date()` hands your code \
        the clock, `TimeZone.current` and `Calendar.current` decide when a day starts, \
        `UserDefaults` smuggles in whatever was stored last week, and the locale-aware string \
        operations — `localizedUppercase`, `localizedCapitalized`, locale-sensitive comparison \
        — all read the region setting on their way through. None of them appear in any \
        parameter list. Every one of them is an input your function receives without you \
        writing it down.
        """),
        .heading(level: .section, text: "Declare the dependency"),
        .paragraph("""
        The explicit-locale version above was already the fix: the hidden input promoted to a \
        parameter, the signature finally telling the whole truth. Call sites now choose — \
        `Locale.current` for parsing what the user typed, a pinned locale in tests — and either \
        way, the choice is written down where a code review can see it.
        """),
        .code(language: .swift, source: """
        parsePrice("19,99", locale: Locale(identifier: "de_DE"))   // 19.99 — German user, German input
        """),
        .paragraph("""
        And for this particular bug there's an even sharper fix: server data isn't user input, \
        and parsing it shouldn't involve anyone's region at all. Swift's own `Double.init` is \
        locale-independent by design — machine format in, machine format out, on every device \
        on Earth:
        """),
        .code(language: .swift, source: """
        Double("19.99")   // 19.99 — in Berlin, Paris, and Cupertino alike
        """),
        .paragraph("""
        Two honest options, one principle: a function's answer should depend on its parameter \
        list, and nothing else. Either the locale matters — then it's a parameter — or it \
        doesn't — then it has no business influencing the result. What's not on the menu is the \
        original version, where it mattered and was invisible.
        """),
        .paragraph("""
        This move — take what you'd silently reach for, and accept it as an argument instead — \
        is the seed of a much bigger pattern called dependency injection. Where that leads is a \
        topic of its own; the point here is just the first step: an honest signature.
        """),
    ]
)
