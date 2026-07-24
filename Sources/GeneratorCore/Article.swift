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

/// Rendered as `#raw_value` on the article page; multi-word cases carry their
/// snake_case spelling in the raw value so the rendered hashtag needs no conversion.
public enum Tag: String, Sendable, CaseIterable {
    case basic
    case intermediate
    case advanced
    case algebraicDataTypes = "algebraic_data_types"
    case helpers
    case fun
    case composition
    case tacitStyle = "tacit_style"
    case dataStructures = "data_structures"
    case algebra
    case categoryTheory = "category_theory"
    case math
    case functor
    case applicativeFunctor = "applicative_functor"
    case monad
    case monoid
    case semigroup
    case purity
    case effects
    case functions
    case currying
    case laziness
    case laws
    case swift
}

public struct PublicationDate: Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public var iso: String {
        "\(year)-\(padded(month))-\(padded(day))"
    }
}

func padded(_ value: Int) -> String {
    value < 10 ? "0\(value)" : "\(value)"
}

public struct Article: Sendable {
    public let title: String
    public let slug: String
    public let author: String
    public let emphasis: Emphasis
    public let draft: Bool
    public let number: Int
    public let published: PublicationDate?
    public let tags: [Tag]
    public let blocks: [ContentBlock]

    public init(
        title: String,
        slug: String,
        author: String = "Luiz Barbosa",
        emphasis: Emphasis,
        draft: Bool = false,
        number: Int = 0,
        published: PublicationDate? = nil,
        tags: [Tag] = [],
        blocks: [ContentBlock]
    ) {
        self.title = title
        self.slug = slug
        self.author = author
        self.emphasis = emphasis
        self.draft = draft
        self.number = number
        self.published = published
        self.tags = tags
        self.blocks = blocks
    }
}

/// Filters out draft articles for a publish build; a dev build (`includeDrafts: true`) sees everything.
public func publishableArticles(_ articles: [Article], includeDrafts: Bool) -> [Article] {
    includeDrafts ? articles : articles.filter { !$0.draft }
}
