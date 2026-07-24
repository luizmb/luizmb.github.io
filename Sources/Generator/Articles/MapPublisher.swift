import GeneratorCore

let mapPublisherArticle = Article(
    title: "map on Publisher: Values That Haven't Arrived Yet",
    slug: "map-publisher",
    emphasis: .text,
    draft: true,
    number: 24,
    published: PublicationDate(year: 2026, month: 7, day: 24),
    tags: [.intermediate, .functor, .dataStructures, .swift],
    blocks: [
        .heading(level: .section, text: "A container of values that don't exist yet"),
        .paragraph("""
        The last three stops on this tour — `Optional`, `Array`, `Result` — all held values that \
        already exist. The container might hold nothing, or several things, or a failure instead, \
        but whatever it holds is sitting there right now. A Combine `Publisher` breaks that \
        assumption: it's a container of values that haven't arrived yet, delivered one at a time, \
        over time. And it has the exact same `map`.
        """),
        .code(language: .swift, source: """
        import Combine

        var received: [Int] = []

        let cancellable = [1, 2, 3].publisher
            .map { $0 * 2 }
            .sink { received.append($0) }

        received    // [2, 4, 6]
        """),
        .paragraph("""
        Three values go in, three come out. Each one is transformed as it flows through — none \
        dropped, none reordered, none invented. `map` didn't wait for the whole sequence and \
        rebuild it; it sat in the pipeline and doubled each value on its way past.
        """),
        .paragraph("""
        The one-shot case works the same way. `Just` is a publisher that emits a single value and \
        finishes — the closest thing Combine has to a box with one thing in it:
        """),
        .code(language: .swift, source: """
        let cancellable = Just(5)
            .map { $0 + 1 }
            .sink { print($0) }    // prints 6
        """),
        .heading(level: .section, text: "What shape means here"),
        .paragraph("""
        For `Optional`, the shape `map` preserved was presence or absence. For `Array`, length and \
        order. For `Result`, success or failure. For a publisher, shape is the number, order, and \
        timing of its emissions — and how it completes. `map` touches none of it. It transforms \
        the values passing through and leaves everything else alone, including the completion \
        event at the end:
        """),
        .code(language: .swift, source: """
        var events: [String] = []

        let cancellable = [1, 2, 3].publisher
            .map { $0 * 2 }
            .sink(
                receiveCompletion: { _ in events.append("finished") },
                receiveValue: { events.append("value \\($0)") }
            )

        events    // ["value 2", "value 4", "value 6", "finished"]
        """),
        .paragraph("""
        Same three values, same order, and the completion arrives exactly where it would have \
        without the `map`. The error side is untouched too: a publisher carries a `Failure` type \
        alongside its `Output`, and `map` only ever transforms `Output` — just like `map` on \
        `Result` left the failure case alone.
        """),
        .heading(level: .section, text: "You already write this one daily"),
        .paragraph("""
        If you've used Combine at all, this `map` is not news — it's the `.map(\\.data)` after \
        `dataTaskPublisher`, the notification pipeline that plucks one field out of `userInfo`. \
        Every one of those is the same move: keep the stream's shape, swap what flows through it. \
        Here's that move on a stream of readings, picking out one field per event:
        """),
        .code(language: .swift, source: """
        struct SensorReading {
            let sensorID: String
            let celsius: Double
        }

        let readings = [
            SensorReading(sensorID: "kitchen", celsius: 21.5),
            SensorReading(sensorID: "cellar", celsius: 12.0),
        ]

        var temperatures: [Double] = []

        let cancellable = readings.publisher
            .map(\\.celsius)
            .sink { temperatures.append($0) }

        temperatures    // [21.5, 12.0]
        """),
        .paragraph("""
        Two readings in, two temperatures out, in the same order. The pipeline downstream of the \
        `map` deals in `Double` and never learns that a `SensorReading` existed — which is the \
        whole point. Transform early, and everything after gets a simpler type.
        """),
        .heading(level: .section, text: "Four containers, one idea"),
        .paragraph("""
        That's the end of the tour. A maybe-value, a list of values, a success-or-failure, a \
        stream of values still to come — four containers with nothing obvious in common, not even \
        agreement on whether their contents exist yet. And one identical operation on all four: \
        `map` transforms what's inside and preserves the container's shape, whatever shape means \
        for that container. The next article puts the four side by side and pins down exactly \
        what they share.
        """),
    ]
)
