import Testing

@testable import GeneratorCore

@Suite("parseInline")
struct InlineMarkupTests {
    @Test("passes plain text through unchanged")
    func plainTextPassesThrough() {
        #expect(parseInline("hello world").rendered == "hello world")
    }

    @Test("wraps a single backtick span in code")
    func singleSpan() {
        #expect(parseInline("call `f(a)` now").rendered == "call <code>f(a)</code> now")
    }

    @Test("wraps multiple backtick spans in the same text")
    func multipleSpans() {
        let html = parseInline("`(A, B) -> C` becomes `A -> (B -> C)`").rendered

        #expect(html == "<code>(A, B) -&gt; C</code> becomes <code>A -&gt; (B -&gt; C)</code>")
    }

    @Test("escapes reserved characters in both plain and code segments")
    func escapesBothSegments() {
        let html = parseInline("a < b and `c < d`").rendered

        #expect(html == "a &lt; b and <code>c &lt; d</code>")
    }
}

@Suite("article links")
struct ArticleLinkTests {
    let links = [
        "currying": LinkTarget(title: "Currying: One Argument at a Time", isPublished: true),
        "map-array": LinkTarget(title: "map on Array", isPublished: false),
    ]

    @Test("renders a published reference as a link with the target's title")
    func publishedReference() {
        let html = parseInline("see [[currying]] for more", links: links).rendered

        #expect(html == "see <a href=\"/articles/currying.html\">Currying: One Argument at a Time</a> for more")
    }

    @Test("renders custom link text after a pipe")
    func customText() {
        let html = parseInline("the [[currying|currying article]] covers it", links: links).rendered

        #expect(html == "the <a href=\"/articles/currying.html\">currying article</a> covers it")
    }

    @Test("degrades an unpublished reference to plain text")
    func unpublishedReference() {
        let html = parseInline("later, [[map-array]] shows this", links: links).rendered

        #expect(html == "later, map on Array shows this")
        #expect(!html.contains("<a "))
    }

    @Test("never parses references inside code spans")
    func codeSpansWin() {
        let html = parseInline("literal `[[currying]]` stays code", links: links).rendered

        #expect(html == "literal <code>[[currying]]</code> stays code")
    }

    @Test("undefinedLinkSlugs finds typos and accepts drafts")
    func validation() {
        let target = Article(title: "Target", slug: "target", emphasis: .text, draft: true, blocks: [])
        let referrer = Article(
            title: "Referrer",
            slug: "referrer",
            emphasis: .text,
            blocks: [
                .paragraph("good link to [[target]] and bad link to [[tagret]]"),
                .heading(level: .section, text: "also [[missing|a missing one]]"),
                .code(language: .swift, source: "let ignored = [[Int]]()"),
            ]
        )

        #expect(undefinedLinkSlugs(in: [target, referrer]) == ["tagret", "missing"])
    }

    @Test("linkTable marks publishability from the filtered list")
    func tableConstruction() {
        let live = Article(title: "Live", slug: "live", emphasis: .text, blocks: [])
        let draft = Article(title: "Draft", slug: "draft", emphasis: .text, draft: true, blocks: [])

        let table = linkTable(all: [live, draft], published: [live])

        #expect(table["live"]?.isPublished == true)
        #expect(table["draft"]?.isPublished == false)
        #expect(table["draft"]?.title == "Draft")
    }
}
