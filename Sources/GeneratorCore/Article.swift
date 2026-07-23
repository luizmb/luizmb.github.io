public enum Emphasis: Sendable {
    case text
    case video
}

public enum CodeLanguage: Sendable {
    case swift
}

public enum ContentBlock: Sendable {
    case paragraph(String)
    case image(url: String, altText: String)
    case video(url: String, caption: String?)
    case code(language: CodeLanguage, source: String)
}

public struct Article: Sendable {
    public let title: String
    public let slug: String
    public let emphasis: Emphasis
    public let blocks: [ContentBlock]

    public init(title: String, slug: String, emphasis: Emphasis, blocks: [ContentBlock]) {
        self.title = title
        self.slug = slug
        self.emphasis = emphasis
        self.blocks = blocks
    }
}
