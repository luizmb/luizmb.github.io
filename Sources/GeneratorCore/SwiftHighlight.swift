import CoreFP
import SwiftParser
import SwiftSyntax

func highlightSwift(_ source: String) -> HTML {
    mconcat(Parser.parse(source: source).tokens(viewMode: .sourceAccurate).map(renderToken))
}

func renderToken(_ token: TokenSyntax) -> HTML {
    mconcat([
        renderTrivia(token.leadingTrivia),
        token.text.isEmpty ? .identity : span("token-\(classify(token))", .text(token.text)),
        renderTrivia(token.trailingTrivia),
    ])
}

/// Classifies a token by its own kind first, then — for identifiers, whose meaning depends on
/// where they sit in the tree — by inspecting its parent (and, for calls/member access, its
/// grandparent). This mirrors categories Xcode's syntax coloring makes from pure syntax; it
/// cannot mimic Xcode's semantic-only distinctions (stdlib vs user symbol, "character" vs
/// "string" literal), since those require type-checking, not just parsing.
func classify(_ token: TokenSyntax) -> String {
    switch token.tokenKind {
    case .keyword:
        "keyword"
    case .integerLiteral, .floatLiteral:
        "number"
    case .stringQuote, .multilineStringQuote, .stringSegment, .singleQuote, .rawStringPoundDelimiter:
        "string"
    case .regexSlash, .regexLiteralPattern, .regexPoundDelimiter:
        "regex"
    case .poundIf, .poundElse, .poundElseif, .poundEndif, .poundAvailable, .poundUnavailable, .poundSourceLocation:
        "preprocessor"
    case .pound where isMacroPound(token):
        "macro"
    case .atSign where token.parent?.is(AttributeSyntax.self) == true:
        "attribute"
    case .identifier, .dollarIdentifier:
        classifyIdentifier(token)
    default:
        "punctuation"
    }
}

func isMacroPound(_ token: TokenSyntax) -> Bool {
    if let expansion = token.parent?.as(MacroExpansionExprSyntax.self) {
        return expansion.pound == token
    }
    if let expansion = token.parent?.as(MacroExpansionDeclSyntax.self) {
        return expansion.pound == token
    }
    return false
}

func classifyIdentifier(_ token: TokenSyntax) -> String {
    if isAttributeName(token) {
        "attribute"
    } else if isMacroName(token) {
        "macro"
    } else if isTypeDeclarationName(token) {
        "declaration-type"
    } else if isOtherDeclarationName(token) {
        "declaration-other"
    } else if let type = token.parent?.as(IdentifierTypeSyntax.self), type.name == token {
        "type"
    } else if let reference = token.parent?.as(DeclReferenceExprSyntax.self), reference.baseName == token {
        classifyReference(reference)
    } else {
        "punctuation"
    }
}

func isAttributeName(_ token: TokenSyntax) -> Bool {
    guard let type = token.parent?.as(IdentifierTypeSyntax.self), type.name == token else { return false }
    return type.parent?.is(AttributeSyntax.self) == true
}

func isMacroName(_ token: TokenSyntax) -> Bool {
    if let expansion = token.parent?.as(MacroExpansionExprSyntax.self) {
        return expansion.macroName == token
    }
    if let expansion = token.parent?.as(MacroExpansionDeclSyntax.self) {
        return expansion.macroName == token
    }
    return false
}

func isTypeDeclarationName(_ token: TokenSyntax) -> Bool {
    if let decl = token.parent?.as(ClassDeclSyntax.self), decl.name == token { return true }
    if let decl = token.parent?.as(StructDeclSyntax.self), decl.name == token { return true }
    if let decl = token.parent?.as(EnumDeclSyntax.self), decl.name == token { return true }
    if let decl = token.parent?.as(ProtocolDeclSyntax.self), decl.name == token { return true }
    if let decl = token.parent?.as(TypeAliasDeclSyntax.self), decl.name == token { return true }
    return false
}

func isOtherDeclarationName(_ token: TokenSyntax) -> Bool {
    if let decl = token.parent?.as(FunctionDeclSyntax.self), decl.name == token { return true }
    if let pattern = token.parent?.as(IdentifierPatternSyntax.self), pattern.identifier == token { return true }
    if let parameter = token.parent?.as(FunctionParameterSyntax.self) {
        return parameter.firstName == token || parameter.secondName == token
    }
    if let parameter = token.parent?.as(ClosureParameterSyntax.self) {
        return parameter.firstName == token || parameter.secondName == token
    }
    if let parameter = token.parent?.as(ClosureShorthandParameterSyntax.self), parameter.name == token {
        return true
    }
    return false
}

/// A `DeclReferenceExprSyntax` is a *use* of a name (never a declaration). Its role — plain
/// value, function call, or an implicit-member constant like `.red` — depends on its parent.
func classifyReference(_ reference: DeclReferenceExprSyntax) -> String {
    if isCallee(reference) {
        "function-call"
    } else if isImplicitMemberConstant(reference) {
        "constant"
    } else {
        "variable"
    }
}

func isCallee(_ reference: DeclReferenceExprSyntax) -> Bool {
    if let call = reference.parent?.as(FunctionCallExprSyntax.self) {
        return call.calledExpression.as(DeclReferenceExprSyntax.self) == reference
    }
    if let member = reference.parent?.as(MemberAccessExprSyntax.self), member.declName == reference {
        return isCallee(inMemberAccess: member)
    }
    return false
}

func isCallee(inMemberAccess member: MemberAccessExprSyntax) -> Bool {
    guard let call = member.parent?.as(FunctionCallExprSyntax.self) else { return false }
    return call.calledExpression.as(MemberAccessExprSyntax.self) == member
}

func isImplicitMemberConstant(_ reference: DeclReferenceExprSyntax) -> Bool {
    guard let member = reference.parent?.as(MemberAccessExprSyntax.self), member.declName == reference else {
        return false
    }
    return member.base == nil
}

func renderTrivia(_ trivia: Trivia) -> HTML {
    mconcat(trivia.map(renderTriviaPiece))
}

func renderTriviaPiece(_ piece: TriviaPiece) -> HTML {
    switch piece {
    case .lineComment, .blockComment:
        span(isMarkComment(piece) ? "token-mark" : "token-comment", .text(triviaPieceText(piece)))
    case .docLineComment, .docBlockComment:
        span("token-comment-doc", .text(triviaPieceText(piece)))
    default:
        .text(triviaPieceText(piece))
    }
}

func isMarkComment(_ piece: TriviaPiece) -> Bool {
    var body = Substring(triviaPieceText(piece))
    while body.first == "/" || body.first == " " {
        body.removeFirst()
    }
    return body.uppercased().hasPrefix("MARK:")
}

func triviaPieceText(_ piece: TriviaPiece) -> String {
    var buffer = ""
    piece.write(to: &buffer)
    return buffer
}
