import GeneratorCore

let coEffectsArticle = Article(
    title: "Co-Effects: The Hidden Input Problem",
    slug: "co-effects",
    emphasis: .text,
    draft: true,
    number: 3,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.basic, .purity, .effects],
    blocks: [
        .heading(level: .section, text: "A function that reads the clock"),
        .paragraph("""
        Here's a function that looks perfectly ordinary:
        """),
        .code(language: .swift, source: """
        import Foundation

        func isBusinessHours() -> Bool {
            let hour = Calendar.current.component(.hour, from: Date())
            return hour >= 9 && hour < 17
        }
        """),
        .paragraph("""
        Call `isBusinessHours()` right now and you get an answer — `true` or `false`. Call the \
        exact same expression again six hours from now, with the exact same code, the exact same \
        arguments (there are none), and you can get the opposite answer. Nothing about the call \
        site changed. What changed is something the function reached for on its own: the system \
        clock.
        """),
        .heading(level: .section, text: "Same call, different answer"),
        .paragraph("""
        We can't literally wait six hours to prove the point, but the mechanism is easy to fake \
        with a stand-in for the clock — an ambient variable the function reads instead of taking \
        as a parameter:
        """),
        .code(language: .swift, source: """
        var currentHour = 3   // pretend it's 3am

        func isBusinessHoursSimulated() -> Bool {
            currentHour >= 9 && currentHour < 17
        }

        isBusinessHoursSimulated()   // false

        currentHour = 14      // pretend time passes, nothing else changes

        isBusinessHoursSimulated()   // true
        """),
        .paragraph("""
        Same function, same call `isBusinessHoursSimulated()`, two different results. The only \
        thing that moved was `currentHour` — a piece of state living outside the function's \
        parameter list. That's exactly what `Date()` is doing inside `isBusinessHours()`: reading \
        from an ambient source the signature never mentions.
        """),
        .heading(level: .section, text: "The mirror image of a side effect"),
        .paragraph("""
        A side effect is a hidden output — a function that mutates something nobody sees in its \
        return type. This is the dual problem: a hidden input, a function that reads something \
        nobody sees in its parameter list. Where a side effect writes, this reads. Both break the \
        same promise — same input, same output — just from opposite ends.
        """),
        .paragraph("""
        Arguably the hidden input is the sneakier of the two. A side effect leaves a trace: mutated \
        state, a written file, a network call — look for it and you'll find it. A hidden input \
        leaves nothing to find. There's no mutation to spot, no log line, no diff in any object's \
        state. The only symptom is: this gave a different answer than it did five minutes ago, and \
        the code you're staring at hasn't changed at all. The cause isn't in the function body — \
        it's in whatever ambient thing the function silently depends on.
        """),
        .heading(level: .section, text: "Declare the dependency in the signature"),
        .paragraph("""
        The fix mirrors the fix for side effects: stop reaching out, start taking it in. Instead of \
        asking the clock for the time, accept the time as an argument.
        """),
        .code(language: .swift, source: """
        func isBusinessHours(now hour: Int) -> Bool {
            hour >= 9 && hour < 17
        }

        isBusinessHours(now: 3)    // false
        isBusinessHours(now: 14)   // true
        """),
        .paragraph("""
        This version still produces different answers for different hours — that's not what made \
        the earlier version impure. What made it impure was that the hour came from somewhere the \
        signature didn't mention. Here, `now` is right there in the parameter list. Anyone reading \
        the signature knows everything this function depends on. Call it twice with the same `hour` \
        and you get the same `Bool`, forever, no matter when you run it.
        """),
        .paragraph("""
        `now` didn't stop being a dependency — it stopped being hidden. That one move, pass what \
        you'd otherwise reach for, is the seed of a much bigger pattern called dependency \
        injection. Where that goes is a topic on its own; the point here is just the first step: an \
        honest signature.
        """),
    ]
)
