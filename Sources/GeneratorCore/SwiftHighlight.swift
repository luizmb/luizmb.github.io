import CoreFP
import SwiftParser
import SwiftSyntax

func highlightSwift(_ source: String) -> HTML {
    mconcat(Parser.parse(source: source).tokens(viewMode: .sourceAccurate).map(renderToken))
}

func renderToken(_ token: TokenSyntax) -> HTML {
    mconcat([
        renderTrivia(token.leadingTrivia),
        token.text.isEmpty ? .identity : span("token-\(classify(token.tokenKind))", .text(token.text)),
        renderTrivia(token.trailingTrivia),
    ])
}

func classify(_ kind: TokenKind) -> String {
    switch kind {
    case .keyword:
        "keyword"
    case .identifier, .dollarIdentifier:
        "identifier"
    case .integerLiteral, .floatLiteral:
        "number"
    case .stringQuote, .multilineStringQuote, .stringSegment, .singleQuote,
         .rawStringPoundDelimiter, .regexLiteralPattern, .regexPoundDelimiter, .regexSlash:
        "string"
    default:
        "punctuation"
    }
}

func renderTrivia(_ trivia: Trivia) -> HTML {
    mconcat(trivia.map(renderTriviaPiece))
}

func renderTriviaPiece(_ piece: TriviaPiece) -> HTML {
    switch piece {
    case .lineComment, .blockComment, .docLineComment, .docBlockComment:
        span("token-comment", .text(triviaPieceText(piece)))
    default:
        .text(triviaPieceText(piece))
    }
}

func triviaPieceText(_ piece: TriviaPiece) -> String {
    var buffer = ""
    piece.write(to: &buffer)
    return buffer
}
