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
