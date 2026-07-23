import Testing

@testable import GeneratorCore

@Suite("highlightSwift")
struct SwiftHighlightTests {
    @Test("classifies a keyword")
    func classifiesKeyword() {
        #expect(highlightSwift("let x = 1").rendered.contains("<span class=\"token-keyword\">let</span>"))
    }

    @Test("classifies an identifier")
    func classifiesIdentifier() {
        #expect(highlightSwift("let x = 1").rendered.contains("<span class=\"token-identifier\">x</span>"))
    }

    @Test("classifies an integer literal")
    func classifiesIntegerLiteral() {
        #expect(highlightSwift("let x = 1").rendered.contains("<span class=\"token-number\">1</span>"))
    }

    @Test("classifies a string literal's quotes and content")
    func classifiesStringLiteral() {
        let html = highlightSwift(#"let s = "hi""#).rendered

        #expect(html.contains("<span class=\"token-string\">\"</span>"))
        #expect(html.contains("<span class=\"token-string\">hi</span>"))
    }

    @Test("classifies a line comment and preserves its text")
    func classifiesLineComment() {
        let html = highlightSwift("let x = 1 // one").rendered

        #expect(html.contains("<span class=\"token-comment\">// one</span>"))
    }

    @Test("escapes reserved characters inside tokens and comments")
    func escapesReservedCharacters() {
        let html = highlightSwift("let x = a < b // a < b").rendered

        #expect(!html.contains("<b>"))
        #expect(html.contains("&lt;"))
    }

    @Test("preserves whitespace between tokens")
    func preservesWhitespace() {
        let html = highlightSwift("let   x = 1").rendered

        #expect(html.contains("token-keyword\">let</span>   <span"))
    }
}
