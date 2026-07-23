public enum Emphasis: Sendable {
    case text
    case video
}

public enum CodeLanguage: Sendable {
    case swift
}

public enum HeadingLevel: Sendable {
    case section
    case subsection
}

public enum ContentBlock: Sendable {
    case heading(level: HeadingLevel, text: String)
    case paragraph(String)
    case image(url: String, altText: String)
    case video(url: String, caption: String?)
    case code(language: CodeLanguage, source: String)
    case equation(HTML)
}

public struct Article: Sendable {
    public let title: String
    public let slug: String
    public let emphasis: Emphasis
    public let draft: Bool
    public let blocks: [ContentBlock]

    public init(title: String, slug: String, emphasis: Emphasis, draft: Bool = false, blocks: [ContentBlock]) {
        self.title = title
        self.slug = slug
        self.emphasis = emphasis
        self.draft = draft
        self.blocks = blocks
    }
}

/// Filters out draft articles for a publish build; a dev build (`includeDrafts: true`) sees everything.
public func publishableArticles(_ articles: [Article], includeDrafts: Bool) -> [Article] {
    includeDrafts ? articles : articles.filter { !$0.draft }
}
